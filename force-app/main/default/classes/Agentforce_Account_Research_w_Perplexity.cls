public class Agentforce_Account_Research_w_Perplexity {

    /* ---------- INPUT ---------- */
    public class PerplexityWebSearchInput {
        @InvocableVariable(label='User Prompt' required=true)
        public String searchQuery;

        @InvocableVariable(
            label='System Prompt'
            description='System message content for the AI assistant'
            required=true
        )
        public String systemContent;

        @InvocableVariable(
            label='Model'
            description='Options: sonar, sonar-pro, sonar-reasoning, sonar-reasoning-pro, sonar-deep-research'
            required=true
        )
        public String model;

        @InvocableVariable(
            label='Search Context Size'
            description='low, medium, or high'
            required=true
        )
        public String searchContextSize;
    }

    /* ---------- OUTPUT ---------- */
    public class PerplexityWebSearchOutput {
        @InvocableVariable(label='Response Text')
        public String responseText;

        @InvocableVariable(label='Full JSON Response')
        public String fullJsonResponse;
    }

    /* ---------- MAIN ACTION ---------- */
    @InvocableMethod(
        label='Call Perplexity Web Search'
        description='Calls the Perplexity API with your system + user messages and returns the full response.'
    )
    public static List<PerplexityWebSearchOutput> callPerplexityWebSearch(List<PerplexityWebSearchInput> inputList) {
        if (inputList == null || inputList.isEmpty()) {
            throw new IllegalArgumentException('No input provided.');
        }

        PerplexityWebSearchInput input = inputList[0];

        /* ----------- Named Credential endpoint ----------- */
        String endpoint = 'callout:Perplexity_API/chat/completions';

        /* ----------- Request body construction ----------- */
        List<Object> messages = new List<Object>{
            new Map<String, Object>{ 'role' => 'system', 'content' => input.systemContent },
            new Map<String, Object>{ 'role' => 'user',   'content' => input.searchQuery }
        };

        Map<String, Object> requestBody = new Map<String, Object>{
            'model'              => input.model,
            'messages'           => messages,
            'web_search_options' => new Map<String, Object>{ 'search_context_size' => input.searchContextSize }
        };

        /* ----------- HTTP setup ----------- */
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');      // Authorization header supplied by Named Credential
        req.setBody(JSON.serialize(requestBody));
        req.setTimeout(120000);

        Http          http   = new Http();
        HttpResponse  res    = http.send(req);

        PerplexityWebSearchOutput out = new PerplexityWebSearchOutput();
        out.fullJsonResponse = res.getBody();

        if (res.getStatusCode() == 200) {
            Map<String, Object> resp = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> choices = (List<Object>) resp.get('choices');
            if (!choices.isEmpty()) {
                Map<String, Object> message = (Map<String, Object>) ((Map<String,Object>)choices[0]).get('message');
                out.responseText = (String) message.get('content');
            }
        } else {
            out.responseText = 'Error: ' + res.getStatusCode() + ' ' + res.getStatus();
        }

        return new List<PerplexityWebSearchOutput>{ out };
    }
}