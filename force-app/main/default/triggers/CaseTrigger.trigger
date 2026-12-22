trigger CaseTrigger on Case (after update) {

    List<Case> listCs = new List<Case>();

    for (Case caso : Trigger.new) {
        
        if (Trigger.oldMap.get(caso.Id).Status != 'Closed' && caso.Status == 'Closed') {
            listCs.add(caso);
        } 
    }

    if (!listCs.isEmpty()) {
        CaseService.processCases(listCs);
    }
}