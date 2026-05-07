/**
 * Launches the Agentforce_Account_Research_Report_Creator_Flow
 * for a specified Account and returns a confirmation message.
 */
public with sharing class Agentforce_Account_Research_Flow_Starter {

    @InvocableMethod(
        label       = 'Start Account Research Report'
        description = 'Enqueues the Agentforce_Account_Research_Report_Creator_Flow for the given Account Id and returns a confirmation message.'
    )
    public static List<String> startFlow(List<Id> accountIds) {

        List<String> results = new List<String>();

        for (Id accountId : accountIds) {

            // 1. Hand off to the async Queueable job
            System.enqueueJob(new Start_Agentforce_Account_Research_Flow(accountId));

            // 2. Get the Account name for user-friendly feedback
            String accountName = [
                SELECT Name
                FROM   Account
                WHERE  Id = :accountId
                LIMIT  1
            ].Name;

            // 3. Success toast sent back to Agentforce
            results.add(
                'You have successfully started an account research report on '
                + accountName
                + '. I will send you a notification when I am done with the report. 🔔'
            );
        }

        return results;
    }
}