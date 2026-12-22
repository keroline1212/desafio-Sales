
@isTest
private class FinancialIntegrationQueueableTest {

    // Cria uma conta para os testes
    private static Account criarConta(String nome) {
        Account conta = new Account(
            Name = nome
        );

        insert conta;

        return conta;
    }

    // Cria uma oportunidade
    private static Opportunity criarOportunidade(
        Account conta,
        String nome,
        Decimal valor
    ) {
        Opportunity opp = new Opportunity(
            Name = nome,
            AccountId = conta != null ? conta.Id : null,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount = valor
        );

        insert opp;

        return opp;
    }

    // Consulta os campos necessários para o Queueable
    private static Opportunity consultarOportunidade(Id oppId) {
        return [
            SELECT Id, Name, AccountId, Account.Name, Amount,
                   Integration_Status__c, External_Id__c,
                   Integration_Date__c, Integration_Error__c
            FROM Opportunity
            WHERE Id = :oppId
        ];
    }

    // 1. TESTE DE SUCESSO HTTP 201
    @isTest
    static void testIntegracaoSucesso() {

        Account conta = criarConta('Empresa Teste');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Teste',
            15000
        );

        Test.setMock(
            HttpCalloutMock.class,
            new FinancialHttpMock()
        );

        Test.startTest();

        System.enqueueJob(
            new FinancialIntegrationQueueable(
                new List<Opportunity>{
                    consultarOportunidade(opp.Id)
                }
            )
        );

        Test.stopTest();

        Opportunity oppAtualizada = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Success',
            oppAtualizada.Integration_Status__c
        );

        System.assertEquals(
            '101',
            oppAtualizada.External_Id__c
        );

        System.assertNotEquals(
            null,
            oppAtualizada.Integration_Date__c
        );

        Integration_Log__c logIntegracao = [
            SELECT Id, Opportunity__c, Status__c,
                   HTTP_Status_Code__c, Response_Body__c,
                   Request_Body__c
            FROM Integration_Log__c
            WHERE Opportunity__c = :opp.Id
            LIMIT 1
        ];

        System.assertEquals(opp.Id, logIntegracao.Opportunity__c);
        System.assertEquals('Success', logIntegracao.Status__c);
        System.assertEquals(201, logIntegracao.HTTP_Status_Code__c);
        System.assertNotEquals(null, logIntegracao.Response_Body__c);
        System.assertNotEquals(null, logIntegracao.Request_Body__c);
    }

    // 2. TESTE DE ERRO HTTP 400
    @isTest
    static void testIntegracaoErro400() {

        testarErroHttp(400);
    }

    // 3. TESTE DE ERRO HTTP 500
    @isTest
    static void testIntegracaoErro500() {

        testarErroHttp(500);
    }

    // Método reutilizado pelos testes HTTP 400 e 500
    private static void testarErroHttp(Integer codigo) {

        Account conta = criarConta('Empresa Erro HTTP');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Erro HTTP',
            15000
        );

        Test.setMock(
            HttpCalloutMock.class,
            new FinancialHttpMock(
                codigo,
                '{"error":"Erro simulado"}'
            )
        );

        Test.startTest();

        System.enqueueJob(
            new FinancialIntegrationQueueable(
                new List<Opportunity>{
                    consultarOportunidade(opp.Id)
                }
            )
        );

        Test.stopTest();

        Opportunity resultado = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Error',
            resultado.Integration_Status__c
        );

        System.assert(
            resultado.Integration_Error__c.contains(
                String.valueOf(codigo)
            )
        );

        Integration_Log__c log = [
            SELECT Status__c, HTTP_Status_Code__c,
                   Response_Body__c, Error_Message__c
            FROM Integration_Log__c
            WHERE Opportunity__c = :opp.Id
            LIMIT 1
        ];

        System.assertEquals('Error', log.Status__c);
        System.assertEquals(codigo, log.HTTP_Status_Code__c);
        System.assertNotEquals(null, log.Response_Body__c);
    }

    // 4. TESTE DE EXCEÇÃO NO CALLOUT
    @isTest
    static void testIntegracaoExcecao() {

        Account conta = criarConta('Empresa Excecao');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Excecao',
            15000
        );

        Test.setMock(
            HttpCalloutMock.class,
            new FinancialHttpMock(true)
        );

        Test.startTest();

        System.enqueueJob(
            new FinancialIntegrationQueueable(
                new List<Opportunity>{
                    consultarOportunidade(opp.Id)
                }
            )
        );

        Test.stopTest();

        Opportunity resultado = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Error',
            resultado.Integration_Status__c
        );

        System.assertNotEquals(
            null,
            resultado.Integration_Error__c
        );

        Integration_Log__c log = [
            SELECT Status__c, HTTP_Status_Code__c,
                   Response_Body__c, Error_Message__c
            FROM Integration_Log__c
            WHERE Opportunity__c = :opp.Id
            LIMIT 1
        ];

        System.assertEquals('Error', log.Status__c);
        System.assertEquals(null, log.HTTP_Status_Code__c);
        System.assertNotEquals(null, log.Error_Message__c);
    }

    // 5. TESTE DE OPORTUNIDADE JÁ INTEGRADA
    @isTest
    static void testOportunidadeJaIntegrada() {

        Account conta = criarConta('Empresa Integrada');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Integrada',
            15000
        );

        // Marca a oportunidade como já integrada
        update new Opportunity(
            Id = opp.Id,
            Integration_Status__c = 'Success'
        );

        Test.startTest();

        IntegrationService.processOpportunities(
            new List<Opportunity>{
                new Opportunity(
                    Id = opp.Id,
                    Integration_Status__c = 'Success'
                )
            }
        );

        Test.stopTest();

        Opportunity resultado = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Success',
            resultado.Integration_Status__c
        );

        Integer quantidadeLogs = [
            SELECT COUNT()
            FROM Integration_Log__c
            WHERE Opportunity__c = :opp.Id
        ];

        System.assertEquals(0, quantidadeLogs);
    }

    // 6. TESTE SEM CONTA
    @isTest
    static void testOportunidadeSemConta() {

        Account conta = criarConta('Empresa Sem Conta');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Sem Conta',
            15000
        );

        Test.startTest();

        IntegrationService.processOpportunities(
            new List<Opportunity>{
                new Opportunity(
                    Id = opp.Id,
                    AccountId = null,
                    Amount = 15000
                )
            }
        );

        Test.stopTest();

        Opportunity resultado = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Error',
            resultado.Integration_Status__c
        );

        System.assert(
            resultado.Integration_Error__c.contains('Conta')
        );
    }

    // 7. TESTE SEM VALOR
    @isTest
    static void testOportunidadeSemValor() {

        Account conta = criarConta('Empresa Sem Valor');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Sem Valor',
            15000
        );

        Test.startTest();

        IntegrationService.processOpportunities(
            new List<Opportunity>{
                new Opportunity(
                    Id = opp.Id,
                    AccountId = conta.Id,
                    Amount = null
                )
            }
        );

        Test.stopTest();

        Opportunity resultado = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Error',
            resultado.Integration_Status__c
        );

        System.assert(
            resultado.Integration_Error__c.contains('Valor')
        );
    }

    // 8. TESTE DE INTEGRAÇÃO PELO TRIGGER
    @isTest
    static void testIntegracaoPeloTrigger() {

        Account conta = criarConta('Empresa Trigger Teste');

        Opportunity opp = criarOportunidade(
            conta,
            'Oportunidade Trigger Teste',
            20000
        );

        Test.setMock(
            HttpCalloutMock.class,
            new FinancialHttpMock()
        );

        Test.startTest();

        opp.StageName = 'Closed Won';
        update opp;

        Test.stopTest();

        Opportunity resultado = consultarOportunidade(opp.Id);

        System.assertEquals(
            'Success',
            resultado.Integration_Status__c
        );

        System.assertEquals(
            '101',
            resultado.External_Id__c
        );

        List<Integration_Log__c> logs = [
            SELECT Id, Status__c
            FROM Integration_Log__c
            WHERE Opportunity__c = :opp.Id
        ];

        System.assertEquals(1, logs.size());
        System.assertEquals('Success', logs[0].Status__c);
    }

    // 9. TESTE DE PROCESSAMENTO EM MASSA
    @isTest
    static void testLoteDe200Oportunidades() {

        Account conta = criarConta('Empresa Lote');

        List<Opportunity> oportunidades = new List<Opportunity>();

        for (Integer i = 0; i < 200; i++) {

            oportunidades.add(new Opportunity(
                Name = 'Oportunidade Lote ' + i,
                AccountId = conta.Id,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30),
                Amount = 15000
            ));
        }

        insert oportunidades;

        Test.setMock(
            HttpCalloutMock.class,
            new FinancialHttpMock()
        );

        Test.startTest();

        for (Opportunity opp : oportunidades) {
            opp.StageName = 'Closed Won';
        }

        update oportunidades;

        Test.stopTest();

        Set<Id> idsOportunidades = new Map<Id, Opportunity>(
            oportunidades
        ).keySet();

        Integer totalSucesso = [
            SELECT COUNT()
            FROM Opportunity
            WHERE Id IN :idsOportunidades
            AND Integration_Status__c = 'Success'
        ];

        Integer totalErro = [
            SELECT COUNT()
            FROM Opportunity
            WHERE Id IN :idsOportunidades
            AND Integration_Status__c = 'Error'
        ];

        System.assertEquals(
            0,
            totalErro,
            'Não deveria haver oportunidades com erro.'
        );

        System.assert(
            totalSucesso >= 100,
            'O primeiro lote de 100 oportunidades deveria ser processado.'
        );

        System.assert(
            totalSucesso <= 200,
            'O total processado não pode ultrapassar 200.'
        );
    }
}
