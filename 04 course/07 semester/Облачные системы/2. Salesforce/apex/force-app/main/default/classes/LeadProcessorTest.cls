@isTest
private class LeadProcessorTest {
    
    @IsTest
    static void updatesAll200Leads() {
        List<Lead> leads = new List<Lead>();
        for (Integer i = 0; i < 200; i++) {
            leads.add(new Lead(LastName = 'Batch Lead ' + i, Company = 'Batch Test'));
        }
        insert leads;
        Set<Id> leadIds = new Map<Id, Lead>(leads).keySet();

        Test.startTest();
        Database.executeBatch(new LeadProcessor(), 200);
        Test.stopTest();

        Assert.areEqual(200, [
            SELECT COUNT() FROM Lead
            WHERE Id IN :leadIds AND LeadSource = 'Dreamforce'
        ]);
    }
}