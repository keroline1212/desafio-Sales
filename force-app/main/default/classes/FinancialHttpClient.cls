public with sharing class FinancialHttpClient {

    public static HttpResponse send(String requestBody) {

        HttpRequest request = new HttpRequest();

        request.setEndpoint('callout:Financial_API/posts');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setBody(requestBody);

        Http http = new Http();

        HttpResponse response = http.send(request);

        return response;
        
    }
}