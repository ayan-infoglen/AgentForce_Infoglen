/**
 * D09: agent action that checks whether a NovaHome appliance is under active warranty.
 * The labels and descriptions below are read by the LLM to decide when and how to call this action,
 * so they are written for the agent, not only for developers.
 */
public with sharing class WarrantyEligibilityService {
    public class Request {
        @InvocableVariable(
            label='Serial Number'
            description='Serial number of the NovaHome appliance, printed on the product label and the invoice, for example NH-SN-20037.'
            required=true
        )
        public String serialNumber;
    }

    public class Result {
        @InvocableVariable(label='Is Eligible' description='True if the warranty is active today and no claim is already open.')
        public Boolean isEligible;

        @InvocableVariable(label='Status' description='Warranty status: Active, Expired, Claimed or Not Found.')
        public String status;

        @InvocableVariable(label='Product Name' description='Appliance covered by the warranty.')
        public String productName;

        @InvocableVariable(label='Expiry Date' description='Last day the warranty is valid. Empty if no warranty was found.')
        public Date expiryDate;

        @InvocableVariable(label='Message' description='One-sentence explanation the agent can give to the customer.')
        public String message;
    }

    @InvocableMethod(
        label='Check Warranty Eligibility'
        description='Checks whether a NovaHome appliance is under active warranty using its serial number. Returns eligibility, status, product, expiry date and a short message for the customer.'
        category='NovaHome'
    )
    public static List<Result> checkEligibility(List<Request> requests) {
        Set<String> serials = new Set<String>();
        for (Request req : requests) {
            if (req != null && String.isNotBlank(req.serialNumber)) {
                serials.add(req.serialNumber.trim().toUpperCase());
            }
        }

        // One query for all requests (bulk-safe). WITH USER_MODE enforces the running user's
        // object, field and sharing access, which for an agent means the agent user's permissions.
        Map<String, Warranty__c> warrantiesBySerial = new Map<String, Warranty__c>();
        if (!serials.isEmpty()) {
            for (Warranty__c w : [
                SELECT Serial_Number__c, Product_Name__c, Expiry_Date__c, Status__c
                FROM Warranty__c
                WHERE Serial_Number__c IN :serials
                WITH USER_MODE
            ]) {
                warrantiesBySerial.put(w.Serial_Number__c.toUpperCase(), w);
            }
        }

        List<Result> results = new List<Result>();
        for (Request req : requests) {
            String serial = (req == null || String.isBlank(req.serialNumber)) ? null : req.serialNumber.trim().toUpperCase();
            results.add(evaluate(serial, serial == null ? null : warrantiesBySerial.get(serial)));
        }
        return results;
    }

    @TestVisible
    private static Result evaluate(String serial, Warranty__c warranty) {
        Result res = new Result();
        res.isEligible = false;

        if (serial == null) {
            res.status = 'Not Found';
            res.message = 'Please provide the serial number from the product label or invoice.';
            return res;
        }
        if (warranty == null) {
            res.status = 'Not Found';
            res.message = 'No NovaHome warranty was found for serial number ' + serial + '. Please check the number on the product label.';
            return res;
        }

        res.productName = warranty.Product_Name__c;
        res.expiryDate = warranty.Expiry_Date__c;

        if (warranty.Status__c == 'Claimed') {
            res.status = 'Claimed';
            res.message = 'A warranty claim is already open for this ' + warranty.Product_Name__c + '. A support agent will follow up on it.';
        } else if (warranty.Expiry_Date__c == null || warranty.Expiry_Date__c < Date.today() || warranty.Status__c == 'Expired') {
            res.status = 'Expired';
            res.message = 'The warranty for this ' + warranty.Product_Name__c + ' is not active'
                + (warranty.Expiry_Date__c == null ? '.' : ' (it ended on ' + warranty.Expiry_Date__c.format() + ').')
                + ' Paid repair is available.';
        } else {
            res.isEligible = true;
            res.status = 'Active';
            res.message = 'The ' + warranty.Product_Name__c + ' is under warranty until ' + warranty.Expiry_Date__c.format() + '.';
        }
        return res;
    }
}
