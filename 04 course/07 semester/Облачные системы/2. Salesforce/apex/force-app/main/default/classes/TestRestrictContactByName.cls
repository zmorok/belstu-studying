@isTest
private class TestRestrictContactByName {

    @IsTest
    static void blocksInsertWithInvalidLastName() {
        Contact contactRecord = new Contact(LastName = 'INVALIDNAME');

        Database.SaveResult result = Database.insert(contactRecord, false);

        assertBlocked(result);
    }

    @IsTest
    static void blocksUpdateToInvalidLastName() {
        Contact contactRecord = new Contact(LastName = 'Petrov');
        insert contactRecord;

        contactRecord.LastName = 'INVALIDNAME';
        Database.SaveResult result = Database.update(contactRecord, false);

        assertBlocked(result);
    }

    @IsTest
    static void allowsInsertAndUpdateWithValidLastName() {
        Contact contactRecord = new Contact(LastName = 'Petrov');
        Database.SaveResult insertResult = Database.insert(contactRecord, false);
        Assert.isTrue(insertResult.isSuccess(), 'Valid contact should be inserted.');

        contactRecord.LastName = 'Ivanov';
        Database.SaveResult updateResult = Database.update(contactRecord, false);
        Assert.isTrue(updateResult.isSuccess(), 'Valid contact should be updated.');
    }

    private static void assertBlocked(Database.SaveResult result) {
        Assert.isFalse(result.isSuccess(), 'The trigger should block the operation.');
        Assert.areEqual(
            'The Last Name "INVALIDNAME" is not allowed for DML',
            result.getErrors()[0].getMessage()
        );
    }
}