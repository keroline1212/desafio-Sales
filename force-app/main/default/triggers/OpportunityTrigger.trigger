trigger OpportunityTrigger on Opportunity (after update) {

    List<Opportunity> listOpp = new List<Opportunity>();

    for (Opportunity opp : Trigger.new) {

        if (
            Trigger.oldMap.get(opp.Id).StageName != 'Closed Won' &&
            opp.StageName == 'Closed Won' &&
            opp.Integration_Status__c != 'Success'
        ) {
            listOpp.add(opp);
        }
    }

    if (!listOpp.isEmpty()) {
        IntegrationService.processOpportunities(listOpp);
    }
}
