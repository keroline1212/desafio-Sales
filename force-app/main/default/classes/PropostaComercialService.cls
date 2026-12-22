public class PropostaComercialService {
 
    public static void SalvarProposta(Id oppId) {
        Opportunity opp = [SELECT Id, Name FROM Opportunity WHERE Id = :oppId LIMIT 1];
 
        PageReference propostaPage = Page.PropostaComercialPDF;
        propostaPage.getParameters().put('id', oppId);
        propostaPage.getParameters().put('salvar', 'false');
        Blob pdfBlob = propostaPage.getContentAsPDF();
 
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Proposta Comercial - ' + opp.Name;
        cv.PathOnClient = 'Proposta Comercial - ' + opp.Name + '.pdf';
        cv.VersionData = pdfBlob;
        insert cv;
 
        ContentVersion cvRec = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];
 
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = cvRec.ContentDocumentId;
        cdl.LinkedEntityId = oppId;
        cdl.ShareType = 'V';
        cdl.Visibility = 'AllUsers';
        insert cdl;
    }
}