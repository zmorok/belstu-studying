public with sharing class ContactSearch {
    public ContactSearch() {

    }

    public static List<Contact> searchForContacts(String p_lastName, String p_postalCode) {
      List<Contact> contacts = [SELECT Id, FirstName, LastName
                                FROM Contact 
                                WHERE LastName =: p_lastName AND MailingPostalCode =: p_postalCode];
      return contacts;
    }
}