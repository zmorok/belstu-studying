@IsTest
private class AccountProcessorTest {
    @IsTest
    static void countsContactsForEachAccount() {
        Account withContacts = new Account(Name = 'Contact Count A');
        Account withoutContacts = new Account(Name = 'Contact Count B');
        insert new List<Account>{withContacts, withoutContacts};
        insert new List<Contact>{
            new Contact(LastName = 'First', AccountId = withContacts.Id),
            new Contact(LastName = 'Second', AccountId = withContacts.Id)
        };
        List<Id> accountIds = new List<Id>{withContacts.Id, withoutContacts.Id};

        Test.startTest();
          AccountProcessor.countContacts(accountIds);
        Test.stopTest();

        Map<Id, Account> updated = new Map<Id, Account>([
            SELECT Id, Number_Of_Contacts__c
            FROM Account WHERE Id IN :accountIds
        ]);
        Assert.areEqual(Decimal.valueOf('2'), updated.get(withContacts.Id).Number_Of_Contacts__c);
        Assert.areEqual(Decimal.valueOf('0'), updated.get(withoutContacts.Id).Number_Of_Contacts__c);
    }
}