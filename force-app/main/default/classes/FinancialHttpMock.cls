
public class FinancialHttpMock implements HttpCalloutMock {

    private Integer statusCode;
    private String responseBody;
    private Boolean lancarExcecao;

    public FinancialHttpMock() {
        this.statusCode = 201;
        this.responseBody = '{"id":101}';
        this.lancarExcecao = false;
    }

    public FinancialHttpMock(Integer statusCode, String responseBody) {
        this.statusCode = statusCode;
        this.responseBody = responseBody;
        this.lancarExcecao = false;
    }

    public FinancialHttpMock(Boolean lancarExcecao) {
        this.lancarExcecao = lancarExcecao;
    }

    public HttpResponse respond(HttpRequest request) {

        if (lancarExcecao) {
            throw new CalloutException(
                'Falha simulada na comunicação com a API.'
            );
        }

        HttpResponse response = new HttpResponse();

        response.setStatusCode(statusCode);
        response.setBody(responseBody);

        return response;
    }
}
