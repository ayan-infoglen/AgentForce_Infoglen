// D11: create 6 NovaHome sample Cases linked to the sample customers (skips if they already exist).
// Run: sf apex run --file scripts/apex/d11-sample-cases.apex --target-org novahome
if ([SELECT COUNT() FROM Case WHERE Subject LIKE '[NovaHome]%'] > 0) {
    System.debug('RESULT sample cases already exist, nothing to do');
    return;
}
Map<String, Contact> byEmail = new Map<String, Contact>();
for (Contact c : [SELECT Id, AccountId, Email FROM Contact WHERE Email LIKE '%@novahome.test']) {
    byEmail.put(c.Email, c);
}
List<List<String>> rows = new List<List<String>>{
    // email, subject, description, status, priority, origin
    new List<String>{ 'priya.sharma@novahome.test', '[NovaHome] FrostMax 500 fridge not cooling',
        'Customer says her FrostMax 500 Refrigerator (serial NH-SN-20037) stopped cooling two days ago. The freezer still works. She already tried switching it off for 10 minutes and checked the door seal. Food is spoiling, she wants a technician visit this week.',
        'New', 'High', 'Phone' },
    new List<String>{ 'neha.iyer@novahome.test', '[NovaHome] Order NH-ORD-10007 delayed',
        'Customer ordered a SilentAir Air Purifier P2. The delivery was due 3 days ago and tracking shows Delayed. She is moving house next week and needs it delivered before Friday or wants to cancel.',
        'Working', 'Medium', 'Web' },
    new List<String>{ 'rahul.verma@novahome.test', '[NovaHome] Oven door glass cracked on arrival',
        'HeatWave Oven H60 delivered today with cracked inner door glass. Customer sent two photos by email. Within the 48-hour damaged-on-arrival window. Asks for a replacement, not a refund.',
        'New', 'High', 'Email' },
    new List<String>{ 'arjun.mehta@novahome.test', '[NovaHome] Washing machine noisy during spin',
        'AquaPure Washing Machine W7 bought about 7 months ago makes a loud banging noise during the spin cycle. Customer checked the machine is level. Agent asked for a short video; customer will send it tomorrow.',
        'Working', 'Low', 'Phone' },
    new List<String>{ 'emily.carter@novahome.test', '[NovaHome] How to register warranty',
        'Customer bought a ChefPro Microwave M30 last week and cannot find where to register the warranty online. She has the invoice. General question, no fault reported.',
        'Closed', 'Low', 'Web' },
    new List<String>{ 'imran.qureshi@novahome.test', '[NovaHome] Warranty claim already raised for fridge',
        'Customer has an open warranty claim for his FrostMax 300 Refrigerator and has not heard back in 10 days. He is unhappy and asks for an update and the name of the technician.',
        'Escalated', 'High', 'Phone' }
};
List<Case> cases = new List<Case>();
for (List<String> r : rows) {
    Contact c = byEmail.get(r[0]);
    cases.add(new Case(ContactId = c?.Id, AccountId = c?.AccountId, Subject = r[1], Description = r[2],
        Status = r[3], Priority = r[4], Origin = r[5]));
}
insert cases;
System.debug('RESULT created ' + cases.size() + ' cases');
