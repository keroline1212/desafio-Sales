public with sharing class PropostaComercialPDFController {
    
    public Opportunity oportunidade { get; private set; }
    public List<OpportunityLineItem> itens {get; private set; }
    
    public PropostaComercialPDFController() {
        buscarOportunidade();
        buscarItens();
    }
    
    public void buscarOportunidade() {
        String id = ApexPages.currentPage().getParameters().get('id');
        
        oportunidade = [
            SELECT Name
            , CloseDate
            , Amount
            , Owner.Name
            , Owner.Email
            , Owner.Phone
            , CNPJ__C
            , Forma_de_Pagamento__c
            , Prazo_de_Entrega__c
            , Observacoes__c
            , Account.Name
            , Account.Phone
            , Account.BillingStreet
            , Account.BillingCity
            , Account.BillingState
            , Account.BillingPostalCode
            , Account.BillingCountry,
               (SELECT  IsPrimary
               , Contact.Name
                FROM OpportunityContactRoles)
            FROM Opportunity
            WHERE Id = :id
            LIMIT 1
        ];
        
    }
    
    public void buscarItens() {
        String id = ApexPages.currentPage().getParameters().get('id');
        
        itens = [
            SELECT Product2.Name
            , Description
            , Quantity
            , TotalPrice
            , UnitPrice
            FROM OpportunityLineItem
            WHERE OpportunityId = :id
        ];
        
    }
    
    public PageReference validarProdutos() {
        Id oportunidadeId = ApexPages.currentPage()
            .getParameters().get('id');
        PageReference destino;
        if (itens.isEmpty()) {
            destino = Page.SemProdutosNaOportunidade;
        } else {
            PropostaComercialService.SalvarProposta(oportunidadeId);
            destino = Page.PropostaComercialPDF;
        }
        destino.getParameters().put('id', oportunidadeId);
        destino.setRedirect(true);
        System.debug('teste ');
        return destino;
    }
    
    
    
}