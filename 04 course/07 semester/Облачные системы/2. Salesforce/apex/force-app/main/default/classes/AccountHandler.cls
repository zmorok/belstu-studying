public with sharing class AccountHandler {
    public AccountHandler() {

    }

    public static Account insertNewAccount(String name) {
      if (String.isBlank(name)) {
        return null;
      }

      Account acc = new Account(Name=name);

      insert as user acc;

      return acc;
    }
}