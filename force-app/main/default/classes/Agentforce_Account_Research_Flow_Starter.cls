/**
 * Launches the Agentforce_Account_Research_Report_Creator_Flow for Account records.
 */
public with sharing class Agentforce_Account_Research_Flow_Starter {
    @InvocableMethod(
        label = 'Start Account Research Report'
        description = 'Enqueues the Agentforce_Account_Research_Report_Creator_Flow for each supplied Account Id and returns confirmation messages.'
    )
    public static List<String> startFlow(List<Id> accountIds) {
        if (accountIds == null || accountIds.isEmpty()) {
            return new List<String>();
        }
        Set<Id> uniqueIds = new Set<Id>();
        for (Id accountId : accountIds) {
            if (accountId != null) uniqueIds.add(accountId);
        }
        Map<Id, Account> accountsById = new Map<Id, Account>([
            SELECT Id, Name
            FROM Account
            WHERE Id IN :uniqueIds
        ]);
        List<String> results = new List<String>();
        for (Id accountId : accountIds) {
            if (accountId == null || !accountsById.containsKey(accountId)) {
                results.add('No account research report was started because the account was not found.');
                continue;
            }
            System.enqueueJob(new Start_Agentforce_Account_Research_Flow(accountId));
            results.add('You have successfully started an account research report on ' + accountsById.get(accountId).Name + '. I will send you a notification when the report is ready.');
        }
        return results;
    }
}
