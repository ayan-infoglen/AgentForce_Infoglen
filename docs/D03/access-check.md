# D03: restricted-user access check (from the org)

![Logged in as Test User: NovaHome app, Warranties tab, no New/Edit buttons](restricted-after.png)

*Logged in as Test User: the Warranties tab is visible, and there are no New/Import/Edit buttons (read-only).*

Checked with Salesforce's `UserRecordAccess` for **Test User** (profile *Minimum Access - Salesforce*),
with permission sets *NovaHome Agent Access* + *NovaHome Test User UI*:

| Check | Result |
|---|---|
| Read a Warranty record | **true** |
| Edit a Warranty record | **false** (read-only, as designed) |
| Object permissions of NovaHome Agent Access | Read on Warranty__c, Shipment__c, Loyalty_Member__c, Contact, Account; no Create/Edit/Delete |
| Org-wide sharing | Warranty / Shipment / Loyalty Member = Public Read Only |
| Validation rule | Saving a warranty with expiry before purchase → *"Expiry Date must be after Purchase Date."* |

Query used:
```sql
SELECT RecordId, HasReadAccess, HasEditAccess
FROM UserRecordAccess
WHERE UserId = '<Test User Id>' AND RecordId = '<a Warranty Id>'
```

## Lessons
- **Data access ≠ UI access.** The permission set gave the data, but the Minimum Access profile has no *Lightning Experience User* permission, so the user landed in Classic.
- **"Login As" needs Setup → Login Access Policies → "Administrators Can Log in as Any User"**, otherwise Salesforce shows *Insufficient Privileges* on the login link itself ([login-as-error.png](login-as-error.png)).
