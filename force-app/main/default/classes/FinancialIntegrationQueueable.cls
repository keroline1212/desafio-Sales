
public with sharing class FinancialIntegrationQueueable implements Queueable, Database.AllowsCallouts {

    private static final Integer BATCH_SIZE = 100;

    private List<Opportunity> opportunities;

    public FinancialIntegrationQueueable(List<Opportunity> opportunities) {
        this.opportunities = opportunities;
    }

    public void execute(QueueableContext context) {

        List<Opportunity> oppAtualizar = new List<Opportunity>();
        List<Integration_Log__c> logsInserir = new List<Integration_Log__c>();

        List<Opportunity> loteAtual = new List<Opportunity>();
        List<Opportunity> restantes = new List<Opportunity>();

        for (Integer i = 0; i < opportunities.size(); i++) {

            if (i < BATCH_SIZE) {
                loteAtual.add(opportunities[i]);
            } else {
                restantes.add(opportunities[i]);
            }
        }

        for (Opportunity opp : loteAtual) {

            String title = 'Cobranca oportunidade ' + opp.Name;
            String body = 'Cliente: ' + opp.Account.Name + ' | Valor: ' + opp.Amount;
            Integer userId = 1;

            Map<String, Object> requestData = new Map<String, Object>();

            requestData.put('title', title);
            requestData.put('body', body);
            requestData.put('userId', userId);

            String requestBody = JSON.serialize(requestData);

            Integer statusCode;
            String responseBody;
            String errorMessage;
            String integrationStatus;

            try {

                HttpResponse response = FinancialHttpClient.send(requestBody);

                statusCode = response.getStatusCode();
                responseBody = response.getBody();

                if (statusCode == 201) {

                    Map<String, Object> responseData =
                        (Map<String, Object>) JSON.deserializeUntyped(responseBody);

                    Object externalId = responseData.get('id');

                    if (externalId != null) {

                        integrationStatus = 'Success';

                        opp.External_Id__c = String.valueOf(externalId);
                        opp.Integration_Error__c = null;

                    } else {

                        integrationStatus = 'Error';
                        errorMessage = 'Resposta HTTP 201 sem o campo ID.';
                        opp.Integration_Error__c = errorMessage;
                    }

                } else {

                    integrationStatus = 'Error';
                    errorMessage = 'Erro na integração. HTTP: ' + statusCode;

                    opp.Integration_Error__c = errorMessage;
                }

            } catch (Exception e) {

                integrationStatus = 'Error';
                errorMessage = e.getMessage();

                opp.Integration_Error__c = errorMessage;
            }

            opp.Integration_Status__c = integrationStatus;
            opp.Integration_Date__c = System.now();

            oppAtualizar.add(opp);

            Integration_Log__c log = new Integration_Log__c();

            log.Opportunity__c = opp.Id;
            log.Request_Body__c = requestBody;
            log.Response_Body__c = responseBody;
            log.HTTP_Status_Code__c = statusCode;
            log.Status__c = integrationStatus;
            log.Error_Message__c = errorMessage;
            log.Integration_Date__c = System.now();

            logsInserir.add(log);
        }

        if (!logsInserir.isEmpty()) {
            insert logsInserir;
        }

        if (!oppAtualizar.isEmpty()) {
            update oppAtualizar;
        }

        if (!restantes.isEmpty() && !Test.isRunningTest()) {
            System.enqueueJob(new FinancialIntegrationQueueable(restantes));
        }
    }
}
