@IsTest
private class AddPrimaryContactTest {
    @IsTest
    static void addsOneContactToEachCaliforniaAccount() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 50; i++) {
            accounts.add(new Account(Name = 'Queue CA ' + i, BillingState = 'CA'));
            accounts.add(new Account(Name = 'Queue NY ' + i, BillingState = 'NY'));
        }
        insert accounts;

        Set<Id> allIds = new Map<Id, Account>(accounts).keySet();
        Set<Id> expectedIds = new Set<Id>();
        for (Account account : accounts) {
            if (account.BillingState == 'CA') {
                expectedIds.add(account.Id);
            }
        }

        Test.startTest();
        System.enqueueJob(new AddPrimaryContact(new Contact(LastName = 'Primary'), 'CA'));
        Test.stopTest();

        List<Contact> contacts = [SELECT AccountId FROM Contact WHERE AccountId IN :allIds];
        Set<Id> actualIds = new Set<Id>();
        for (Contact contact : contacts) {
            actualIds.add(contact.AccountId);
        }
        Assert.areEqual(50, contacts.size());
        Assert.areEqual(expectedIds, actualIds);
    }
}