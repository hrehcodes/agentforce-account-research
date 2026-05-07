/**
 * Queueable job that launches the autolaunched
 * Agentforce_Account_Research_Report_Creator_Flow.
 */
public class Start_Agentforce_Account_Research_Flow
        implements Queueable, Database.AllowsCallouts {

    private Id accountId;

    // Constructor
    public Start_Agentforce_Account_Research_Flow(Id accountId) {
        this.accountId = accountId;
    }

    // Execute method
    public void execute(QueueableContext context) {

        // Input variable map for the Flow
        Map<String, Object> params = new Map<String, Object>{
            'accountId' => accountId
        };

        // Instantiate and start the NEW autolaunched Flow
        Flow.Interview.Agentforce_Account_Research_Report_Creator_Flow flow =
            new Flow.Interview.Agentforce_Account_Research_Report_Creator_Flow(params);

        flow.start();
    }
}