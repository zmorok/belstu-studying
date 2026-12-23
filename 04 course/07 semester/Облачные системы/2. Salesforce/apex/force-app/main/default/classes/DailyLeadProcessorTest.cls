@IsTest
private class DailyLeadProcessorTest {
    @IsTest
    static void updates200LeadsWhenScheduled() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 200; i++) {
            leads.add(new Lead(LastName = 'Scheduled Lead ' + i, Company = 'Scheduler Test'));
        }
        insert leads;
        Set<Id> leadIds = new Map<Id, Lead>(leads).keySet();

        Test.startTest();
        System.schedule('DailyLeadProcessor Test', '0 0 8 * * ?', new DailyLeadProcessor());
        Test.stopTest();

        Assert.areEqual(200, [
            SELECT COUNT() FROM Lead
            WHERE Id IN :leadIds AND LeadSource = 'Dreamforce'
        ]);
    }
}