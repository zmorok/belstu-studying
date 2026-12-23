@IsTest
private class TestVerifyDate {
    private static final Date START_DATE = Date.newInstance(2024, 2, 10);
    private static final Date MONTH_END = Date.newInstance(2024, 2, 29);

    @IsTest
    static void returnsMonthEndForEarlierDate() {
        Date candidate = START_DATE.addDays(-1);

        Assert.areEqual(MONTH_END, VerifyDate.CheckDates(START_DATE, candidate));
    }

    @IsTest
    static void acceptsStartDate() {
        Assert.areEqual(START_DATE, VerifyDate.CheckDates(START_DATE, START_DATE));
    }

    @IsTest
    static void acceptsDateAtDay29() {
        Date candidate = START_DATE.addDays(29);

        Assert.areEqual(candidate, VerifyDate.CheckDates(START_DATE, candidate));
    }

    @IsTest
    static void returnsMonthEndAtDay30() {
        Date candidate = START_DATE.addDays(30);

        Assert.areEqual(MONTH_END, VerifyDate.CheckDates(START_DATE, candidate));
    }
}