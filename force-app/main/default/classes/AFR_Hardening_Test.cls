@IsTest
private class AFR_Hardening_Test {
    private class PerplexityMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            System.assert(req.getEndpoint().contains('callout:Perplexity_API'));
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"choices":[{"message":{"content":"research answer"}}],"citations":["https://example.com"]}');
            return res;
        }
    }
    @IsTest static void startsReportsWithBulkAccountLookup() {
        Account a = new Account(Name='Acme');
        insert a;
        List<String> results = Agentforce_Account_Research_Flow_Starter.startFlow(new List<Id>{ a.Id });
        System.assertEquals(1, results.size());
        System.assert(results[0].contains('Acme'));
    }
    @IsTest static void callsPerplexityWithValidatedInputs() {
        Test.setMock(HttpCalloutMock.class, new PerplexityMock());
        Agentforce_Account_Research_w_Perplexity.PerplexityWebSearchInput input = new Agentforce_Account_Research_w_Perplexity.PerplexityWebSearchInput();
        input.searchQuery = 'research Salesforce';
        input.systemContent = 'You are a helpful research assistant.';
        input.model = 'sonar';
        input.searchContextSize = 'low';
        List<Agentforce_Account_Research_w_Perplexity.PerplexityWebSearchOutput> outputs = Agentforce_Account_Research_w_Perplexity.callPerplexityWebSearch(new List<Agentforce_Account_Research_w_Perplexity.PerplexityWebSearchInput>{ input });
        System.assertEquals('research answer', outputs[0].responseText);
        System.assert(outputs[0].fullJsonResponse.contains('hasCitations'));
    }
}
