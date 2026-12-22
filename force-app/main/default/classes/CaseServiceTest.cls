@isTest 
public with sharing class CaseServiceTest {
    
    @isTest
    public static void testCreateTask() {
        
        Contact contatoTeste = new Contact();

        contatoTeste.LastName = 'Contato de teste';

        insert contatoTeste;

        Case casoTeste = new Case(); 

        casoTeste.Subject = 'Teste de atendimento';
        casoTeste.Status = 'New';
        casoTeste.Origin = 'Phone';
        casoTeste.ContactId = contatoTeste.Id;
        casoTeste.OwnerId = UserInfo.getUserId();

        insert casoTeste;

        casoTeste.Status = 'Closed';

        Test.startTest();

        update casoTeste;

        Test.stopTest();

        List<Task> tarefas = new List<Task>( [
            SELECT Id, Subject, WhatId, WhoId, Status, Priority, ActivityDate, OwnerId
            FROM Task
            WHERE WhatId = :casoTeste.Id
        ]);

        System.assertEquals(1, tarefas.size());

        System.assertEquals(casoTeste.OwnerId, tarefas[0].OwnerId);

        // Atualiza o Case novamente, mantendo o Status Closed
        casoTeste.Subject = 'Atendimento atualizado';
        
        update casoTeste;

        // Consulta novamente as Tasks relacionadas ao Case
        List<Task> tarefasDepois = [
            SELECT Id, Subject, WhatId
            FROM Task
            WHERE WhatId = :casoTeste.Id
        ];

        // Confirma que continua existindo apenas uma Task
        System.assertEquals(1, tarefasDepois.size());

        System.assertEquals('Encerramento de atendimento.', tarefas[0].Subject);
        System.assertEquals('Not Started', tarefas[0].Status);
        System.assertEquals('Normal', tarefas[0].Priority);
        System.assertEquals(casoTeste.Id, tarefas[0].WhatId);
        System.assertEquals(Date.today().addDays(2), tarefas[0].ActivityDate);
        System.assertEquals(contatoTeste.Id, tarefas[0].WhoId);

        
    }

    @isTest
    public static void testMultipleCases() {

        List<Case> casosTeste = new List<Case>();

        Contact contatoTeste = new Contact();

        contatoTeste.LastName = 'Contato de teste';

        insert contatoTeste;

        Case caso1 = new Case();

        caso1.Subject = 'Teste 1 de atendimento';
        caso1.Status = 'New';
        caso1.Origin = 'Phone';
        caso1.ContactId = contatoTeste.Id;

        Case caso2 = new Case();

        caso2.Subject = 'Teste 2 de atendimento';
        caso2.Status = 'New';
        caso2.Origin = 'Phone';
        caso2.ContactId = contatoTeste.Id;

        Case caso3 = new Case();

        caso3.Subject = 'Teste 3 de atendimento';
        caso3.Status = 'New';
        caso3.Origin = 'Phone';
        caso3.ContactId = contatoTeste.Id;

        caso1.OwnerId = UserInfo.getUserId();
        caso2.OwnerId = UserInfo.getUserId();
        caso3.OwnerId = UserInfo.getUserId();

        casosTeste.add(caso1);
        casosTeste.add(caso2);
        casosTeste.add(caso3);

        insert casosTeste;

        for (Case caso : casosTeste) {

            caso.Status = 'Closed';   
        }

        Test.startTest();

        update casosTeste;

        Test.stopTest();

        List<Task> tarefas = [
            SELECT Id, Subject, WhatId, WhoId, OwnerId
            FROM Task
            WHERE WhatId IN :casosTeste
        ];

        System.assertEquals(3, tarefas.size());

        for (Task tarefa : tarefas) {

                 if (tarefa.WhatId == caso1.Id) {

                    System.assertEquals(caso1.OwnerId, tarefa.OwnerId);
                 
                } else if (tarefa.WhatId == caso2.Id) {
                    
                    System.assertEquals(caso2.OwnerId, tarefa.OwnerId);


                } else if (tarefa.WhatId == caso3.Id) {

                    System.assertEquals(caso3.OwnerId, tarefa.OwnerId);
                   
                }
            }

        }
    

    @isTest
    public static void testCaseWithoutContact() {

        Case caso = new Case();

        caso.Subject = 'teste';
        caso.Status = 'New';
        caso.Origin = 'Phone';

        insert caso;

        caso.Status = 'Closed';

        Test.startTest();

        update caso;

        Test.stopTest();

        List<Task> taskConsultar = [
            SELECT Id, Subject, WhatId, WhoId
            FROM Task
            WHERE WhatId = :caso.Id
        ];

        System.assertEquals( 1, taskConsultar.size());
        System.assertEquals( null, taskConsultar[0].WhoId);
    }

} 
