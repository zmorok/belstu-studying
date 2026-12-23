public with sharing class DailyLeadProcessor implements Schedulable {
    public void execute(SchedulableContext context) {
        List<Lead> leads = [
            SELECT Id, LeadSource FROM Lead
            WHERE LeadSource = null
            ORDER BY CreatedDate, Id
            LIMIT 200
        ];
        for (Lead lead : leads) {
            lead.LeadSource = 'Dreamforce';
        }
        update leads;
    }
}