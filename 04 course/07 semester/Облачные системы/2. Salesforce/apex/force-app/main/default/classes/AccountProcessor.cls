public with sharing class AccountProcessor {
    @future
    public static void countContacts(List<Id> accountIds) {
        Map<Id, Account> accounts = new Map<Id, Account>([
            SELECT Id FROM Account WHERE Id IN :accountIds
        ]);

        for (Account account : accounts.values()) {
            account.Number_Of_Contacts__c = 0;
        }

        for (AggregateResult result : [
            SELECT AccountId, COUNT(Id) total
            FROM Contact
            WHERE AccountId IN :accountIds
            GROUP BY AccountId
        ]) {
            Id accountId = (Id) result.get('AccountId');
            if (accounts.containsKey(accountId)) {
                accounts.get(accountId).Number_Of_Contacts__c = (Integer) result.get('total');
            }
        }

        update accounts.values();
    }
}