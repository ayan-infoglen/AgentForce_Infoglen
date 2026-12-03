@IsTest
private class WarrantyEligibilityServiceTest {
    @TestSetup
    static void makeData() {
        Date today = Date.today();
        insert new List<Warranty__c>{
            new Warranty__c(Serial_Number__c = 'TEST-ACTIVE', Product_Name__c = 'FrostMax 500 Refrigerator',
                Purchase_Date__c = today.addDays(-100), Expiry_Date__c = today.addDays(265), Status__c = 'Active'),
            new Warranty__c(Serial_Number__c = 'TEST-EXPIRED', Product_Name__c = 'ChefPro Microwave M30',
                Purchase_Date__c = today.addDays(-800), Expiry_Date__c = today.addDays(-70), Status__c = 'Active'),
            new Warranty__c(Serial_Number__c = 'TEST-CLAIMED', Product_Name__c = 'DishMate Dishwasher D12',
                Purchase_Date__c = today.addDays(-200), Expiry_Date__c = today.addDays(530), Status__c = 'Claimed'),
            new Warranty__c(Serial_Number__c = 'TEST-MARKED-EXPIRED', Product_Name__c = 'HeatWave Oven H60',
                Purchase_Date__c = today.addDays(-50), Expiry_Date__c = today.addDays(680), Status__c = 'Expired')
        };
    }

    private static WarrantyEligibilityService.Result check(String serial) {
        WarrantyEligibilityService.Request req = new WarrantyEligibilityService.Request();
        req.serialNumber = serial;
        return WarrantyEligibilityService.checkEligibility(new List<WarrantyEligibilityService.Request>{ req })[0];
    }

    @IsTest
    static void activeWarrantyIsEligible() {
        Test.startTest();
        WarrantyEligibilityService.Result res = check('TEST-ACTIVE');
        Test.stopTest();
        Assert.isTrue(res.isEligible, 'Active warranty should be eligible');
        Assert.areEqual('Active', res.status);
        Assert.areEqual('FrostMax 500 Refrigerator', res.productName);
        Assert.areEqual(Date.today().addDays(265), res.expiryDate);
        Assert.isTrue(res.message.contains('under warranty'), res.message);
    }

    @IsTest
    static void serialMatchIgnoresCaseAndSpaces() {
        WarrantyEligibilityService.Result res = check('  test-active ');
        Assert.isTrue(res.isEligible, 'Lower-case serial with spaces should still match');
    }

    @IsTest
    static void pastExpiryDateIsNotEligible() {
        WarrantyEligibilityService.Result res = check('TEST-EXPIRED');
        Assert.isFalse(res.isEligible);
        Assert.areEqual('Expired', res.status);
        Assert.isTrue(res.message.contains('not active'), res.message);
    }

    @IsTest
    static void expiredStatusIsNotEligibleEvenWithFutureDate() {
        WarrantyEligibilityService.Result res = check('TEST-MARKED-EXPIRED');
        Assert.isFalse(res.isEligible);
        Assert.areEqual('Expired', res.status);
    }

    @IsTest
    static void claimedWarrantyIsNotEligible() {
        WarrantyEligibilityService.Result res = check('TEST-CLAIMED');
        Assert.isFalse(res.isEligible);
        Assert.areEqual('Claimed', res.status);
        Assert.isTrue(res.message.contains('already open'), res.message);
    }

    @IsTest
    static void unknownSerialIsNotFound() {
        WarrantyEligibilityService.Result res = check('NO-SUCH-SERIAL');
        Assert.isFalse(res.isEligible);
        Assert.areEqual('Not Found', res.status);
        Assert.isNull(res.expiryDate);
    }

    @IsTest
    static void blankSerialAsksForSerial() {
        WarrantyEligibilityService.Result res = check('   ');
        Assert.isFalse(res.isEligible);
        Assert.areEqual('Not Found', res.status);
        Assert.isTrue(res.message.contains('provide the serial number'), res.message);
    }

    @IsTest
    static void nullDateIsTreatedAsExpired() {
        Warranty__c w = new Warranty__c(Product_Name__c = 'Test Product', Status__c = 'Active');
        WarrantyEligibilityService.Result res = WarrantyEligibilityService.evaluate('X', w);
        Assert.isFalse(res.isEligible);
        Assert.areEqual('Expired', res.status);
    }

    @IsTest
    static void bulkRequestsKeepOrder() {
        List<WarrantyEligibilityService.Request> reqs = new List<WarrantyEligibilityService.Request>();
        for (String serial : new List<String>{ 'TEST-ACTIVE', 'TEST-EXPIRED', null, 'TEST-CLAIMED' }) {
            WarrantyEligibilityService.Request req = new WarrantyEligibilityService.Request();
            req.serialNumber = serial;
            reqs.add(req);
        }
        reqs.add(null);

        Test.startTest();
        List<WarrantyEligibilityService.Result> results = WarrantyEligibilityService.checkEligibility(reqs);
        Integer queriesUsed = Limits.getQueries(); // read before stopTest(), which resets the counters
        Test.stopTest();

        Assert.areEqual(5, results.size());
        Assert.areEqual('Active', results[0].status);
        Assert.areEqual('Expired', results[1].status);
        Assert.areEqual('Not Found', results[2].status);
        Assert.areEqual('Claimed', results[3].status);
        Assert.areEqual('Not Found', results[4].status);
        Assert.areEqual(1, queriesUsed, 'All requests must share one SOQL query');
    }
}
