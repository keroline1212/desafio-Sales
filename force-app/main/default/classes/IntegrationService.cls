
public with sharing class IntegrationService {

    public static void processOpportunities(List<Opportunity> opportunities) {

        List<Opportunity> oppElegiveis = new List<Opportunity>();
        List<Opportunity> oppAtualizar = new List<Opportunity>();

        Set<Id> oppIds = new Set<Id>();

        for (Opportunity opp : opportunities) {

            if (opp.Integration_Status__c == 'Success' ||
                opp.Integration_Status__c == 'Processing') {
                continue;
            }

            if (opp.AccountId == null || opp.Amount == null) {

                List<String> dadosFaltantes = new List<String>();

                if (opp.AccountId == null) {
                    dadosFaltantes.add('Conta');
                }

                if (opp.Amount == null) {
                    dadosFaltantes.add('Valor');
                }

                Opportunity oppErro = new Opportunity(
                    Id = opp.Id,
                    Integration_Status__c = 'Error',
                    Integration_Date__c = System.now(),
                    Integration_Error__c =
                        'Dados obrigatórios ausentes: ' +
                        String.join(dadosFaltantes, ' e ') + '.'
                );

                oppAtualizar.add(oppErro);

            } else {

                Opportunity oppProcessando = new Opportunity(
                    Id = opp.Id,
                    Integration_Status__c = 'Processing',
                    Integration_Error__c = null
                );

                oppAtualizar.add(oppProcessando);
                oppElegiveis.add(opp);
                oppIds.add(opp.Id);
            }
        }

        if (!oppAtualizar.isEmpty()) {
            update oppAtualizar;
        }

        if (!oppElegiveis.isEmpty()) {

            List<Opportunity> oppConsulta = [
                SELECT Id, Name, AccountId, Account.Name, Amount
                FROM Opportunity
                WHERE Id IN :oppIds
            ];

            System.enqueueJob(
                new FinancialIntegrationQueueable(oppConsulta)
            );
        }
    }
}
