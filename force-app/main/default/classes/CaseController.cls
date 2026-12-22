public with sharing class CaseController {

    @AuraEnabled(cacheable=true)
    public static List<Case> buscarAtendimentos() {

        List<Case> listaCase = [
            SELECT Id, CaseNumber, Subject, Status, Priority, Origin
            FROM Case
            LIMIT 50
        ];

        return listaCase;
    }
}