public with sharing class CaseService {

    public static void processCases(List<Case> casesList) {

        List<Task> tarefa = new List<Task>();

        for (Case caso : casesList) {

            Task novaTarefa = new Task();

            novaTarefa.Subject = 'Encerramento de atendimento.';
            novaTarefa.WhatId = caso.Id;
            novaTarefa.Status = 'Not Started';
            novaTarefa.Priority = 'Normal';
            novaTarefa.ActivityDate = Date.today().addDays(2);
            
            if (caso.ContactId != null) {
                novaTarefa.WhoId = caso.ContactId;
            }

             tarefa.add(novaTarefa);

        }

        if (!tarefa.isEmpty()){
            insert tarefa;
        }

            
    }
}