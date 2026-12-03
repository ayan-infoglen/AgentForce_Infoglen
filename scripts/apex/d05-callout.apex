// D05: call the JSONPlaceholder mock API through the Named Credential and print one record.
// Run: sf apex run --file scripts/apex/d05-callout.apex --target-org novahome
HttpRequest req = new HttpRequest();
req.setEndpoint('callout:JSONPlaceholder/users/1');   // no URL or secrets in code: the Named Credential holds them
req.setMethod('GET');
HttpResponse res = new Http().send(req);

System.debug('STATUS: ' + res.getStatusCode());
Map<String, Object> user = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
System.debug('NAME: ' + user.get('name'));
System.debug('EMAIL: ' + user.get('email'));
System.debug('CITY: ' + ((Map<String, Object>) user.get('address')).get('city'));
