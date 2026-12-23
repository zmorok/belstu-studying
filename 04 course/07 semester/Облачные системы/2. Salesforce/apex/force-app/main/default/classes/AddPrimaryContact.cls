public with sharing class AddPrimaryContact implements Queueable {
    private Contact template;
    private String state;

    public AddPrimaryContact(Contact template, String state) {
        this.template = template;
        this.state = state;
    }

    public void execute(QueueableContext context) {
        List<Contact> contactsToInsert = new List<Contact>();
        for (Account account : [
            SELECT Id FROM Account WHERE BillingState = :state LIMIT 200
        ]) {
            Contact newContact = template.clone(false, false, false, false);
            newContact.AccountId = account.Id;
            contactsToInsert.add(newContact);
        }
        insert contactsToInsert;
    }
}