public with sharing class ContactAndLeadSearch {
    public ContactAndLeadSearch() {

    }

    public static List<List<sObject>> searchContactsAndLeads(String p) {
      List<List<sObject>> searchList = [FIND :p IN ALL FIELDS
                                        RETURNING Contact(FirstName, LastName),
                                                  Lead(FirstName, LastName)];
      return searchList;                                            
    }
}