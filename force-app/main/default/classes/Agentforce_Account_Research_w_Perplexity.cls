public with sharing class Agentforce_Account_Research_w_Perplexity {
    private static final Set<String> ALLOWED_MODELS = new Set<String>{ 'sonar', 'sonar-pro', 'sonar-reasoning', 'sonar-reasoning-pro', 'sonar-deep-research' };
    private static final Set<String> ALLOWED_CONTEXT = new Set<String>{ 'low', 'medium', 'high' };

    public class PerplexityWebSearchInput {
        @InvocableVariable(label='User Prompt' required=true) public String searchQuery;
        @InvocableVariable(label='System Prompt' description='System message content for the AI assistant' required=true) public String systemContent;
        @InvocableVariable(label='Model' description='Options: sonar, sonar-pro, sonar-reasoning, sonar-reasoning-pro, sonar-deep-research' required=true) public String model;
        @InvocableVariable(label='Search Context Size' description='low, medium, or high' required=true) public String searchContextSize;
    }
    public class PerplexityWebSearchOutput {
        @InvocableVariable(label='Response Text') public String responseText;
        @InvocableVariable(label='Response Metadata') public String fullJsonResponse;
    }

    @InvocableMethod(label='Call Perplexity Web Search' description='Calls Perplexity through the Perplexity_API named credential and returns sanitized response metadata.')
    public static List<PerplexityWebSearchOutput> callPerplexityWebSearch(List<PerplexityWebSearchInput> inputList) {
        if (inputList == null || inputList.isEmpty()) {
            throw new IllegalArgumentException('No input provided.');
        }
        List<PerplexityWebSearchOutput> outputs = new List<PerplexityWebSearchOutput>();
        for (PerplexityWebSearchInput input : inputList) {
            outputs.add(callOne(input));
        }
        return outputs;
    }

    private static PerplexityWebSearchOutput callOne(PerplexityWebSearchInput input) {
        PerplexityWebSearchOutput out = new PerplexityWebSearchOutput();
        try {
            validate(input);
            List<Object> messages = new List<Object>{
                new Map<String, Object>{ 'role' => 'system', 'content' => input.systemContent },
                new Map<String, Object>{ 'role' => 'user', 'content' => input.searchQuery }
            };
            Map<String, Object> requestBody = new Map<String, Object>{
                'model' => input.model.trim(),
                'messages' => messages,
                'web_search_options' => new Map<String, Object>{ 'search_context_size' => input.searchContextSize.trim().toLowerCase() }
            };
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:Perplexity_API/chat/completions');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            req.setTimeout(120000);
            HttpResponse res = new Http().send(req);
            Integer statusCode = res.getStatusCode();
            if (statusCode == 200) {
                Map<String, Object> resp = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                out.responseText = extractAnswer(resp);
                out.fullJsonResponse = JSON.serialize(new Map<String, Object>{ 'statusCode' => statusCode, 'hasCitations' => resp.containsKey('citations') });
            } else {
                out.responseText = sanitizeProviderError(statusCode, res.getStatus());
                out.fullJsonResponse = JSON.serialize(new Map<String, Object>{ 'statusCode' => statusCode, 'status' => res.getStatus() });
            }
        } catch (Exception ex) {
            out.responseText = 'Error: Perplexity web search failed. ' + ex.getMessage();
            out.fullJsonResponse = '{}';
        }
        return out;
    }

    private static void validate(PerplexityWebSearchInput input) {
        if (input == null || String.isBlank(input.searchQuery)) throw new IllegalArgumentException('User Prompt is required.');
        if (String.isBlank(input.systemContent)) throw new IllegalArgumentException('System Prompt is required.');
        if (String.isBlank(input.model) || !ALLOWED_MODELS.contains(input.model.trim())) throw new IllegalArgumentException('Unsupported Perplexity model.');
        if (String.isBlank(input.searchContextSize) || !ALLOWED_CONTEXT.contains(input.searchContextSize.trim().toLowerCase())) throw new IllegalArgumentException('Search Context Size must be low, medium, or high.');
    }
    private static String extractAnswer(Map<String, Object> resp) {
        List<Object> choices = (List<Object>) resp.get('choices');
        if (choices == null || choices.isEmpty()) return 'No Perplexity answer was returned.';
        Map<String, Object> message = (Map<String, Object>) ((Map<String, Object>) choices[0]).get('message');
        return message == null ? 'No Perplexity answer was returned.' : (String) message.get('content');
    }
    private static String sanitizeProviderError(Integer statusCode, String status) {
        if (statusCode == 401 || statusCode == 403) return 'Error: Perplexity authentication failed. Verify the named credential principal is configured.';
        if (statusCode == 429) return 'Error: Perplexity rate limit exceeded. Please try again later.';
        if (statusCode >= 500) return 'Error: Perplexity is temporarily unavailable. Please try again later.';
        return 'Error: Perplexity request failed with HTTP ' + statusCode + (String.isBlank(status) ? '.' : ' ' + status + '.');
    }
}
