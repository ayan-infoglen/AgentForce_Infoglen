# D03: NovaHome data model, security & sample data

## What's in the repo

| Piece | Where | What it teaches |
|---|---|---|
| `Warranty__c` (auto-number `W-0001`) | `force-app/main/default/objects/Warranty__c/` | Lookup to Contact, unique external ID (`Serial_Number__c`), restricted picklist, validation rule `Expiry_After_Purchase` |
| `Loyalty_Member__c` (`LM-0001`) | `objects/Loyalty_Member__c/` | External ID `Loyalty_ID__c` (reused later for identity resolution in Data 360), validation rule `Points_Not_Negative` |
| `Shipment__c` (`SH-0001`) | `objects/Shipment__c/` | `Order_Number__c` + Contact email = what the D09 "Get Order Status" flow looks up; validation rule `ETA_After_Ship_Date` |
| Tabs | `tabs/` | Lets users open the objects from the App Launcher |
| **NovaHome Agent Access** | `permissionsets/NovaHome_Agent_Access…` | **Read-only** object + field access (FLS). Agents act as their running user, so this is what the agent will be allowed to see |
| **NovaHome Admin** | `permissionsets/NovaHome_Admin…` | Full access for you. New fields deployed by CLI are hidden even from admins until a permission set grants field access |
| **NovaHome Test User UI** | `permissionsets/NovaHome_Test_User_UI…` | *Lightning Experience User* + the NovaHome app, for human test users only. The **Minimum Access** profile has no Lightning permission, so without this the test user lands in Salesforce Classic. Kept separate so the agent's permission set stays minimal |
| **NovaHome** Lightning app | `applications/NovaHome.app-meta.xml` | One app with Contacts, Warranties, Shipments, Loyalty Members. A Lightning user needs at least one app they're allowed to open |
| 50 sample records | `data/d03/` | 10 Contacts (`@novahome.test`), 15 Warranties, 10 Loyalty Members, 15 Shipments, linked with `@ContactRefN` references |

Sharing (org-wide default) on all three objects is **Public Read Only**, so the restricted-user test is about *object/field permissions*, not sharing.

## Run these steps (PowerShell, in this folder)

```powershell
# 1. Deploy the metadata
sf project deploy start --manifest manifest/novahome.xml --target-org novahome

# 2. Give yourself full access (needed before loading data)
sf org assign permset --name NovaHome_Admin --target-org novahome

# 3. Load the 50 sample records
sf data import tree --plan data/d03/novahome-plan.json --target-org novahome

# 4. Check them
sf data query --file scripts/soql/novahome-check.soql --target-org novahome
```

If step 3 fails halfway, delete the records it created (App Launcher → each object → select all → Delete, or Contacts with `@novahome.test` emails) and run it again, because Serial Number and Loyalty ID must be unique.

## Restricted-user test (in the browser)
1. Setup → Users → **New User**: license **Salesforce**, profile **Minimum Access - Salesforce**, any email you can read.
   (Developer Edition has only a couple of spare Salesforce licences; if none are left, use **Salesforce Platform** + **Minimum Access - Salesforce**.)
2. Setup → **Login Access Policies** → tick *Administrators Can Log in as Any User* → Save.
3. Setup → Users → the new user → **Login**. App Launcher → search "Warranties" → **nothing found**. Screenshot → `restricted-before.png`. Log out.
4. Assign **NovaHome Agent Access** + **NovaHome Test User UI** to that user (user → Permission Set Assignments → Edit Assignments).
5. Log in as them again → **NovaHome** app → **Warranties** → records visible, but **no New/Edit buttons** (read-only). Screenshot → `restricted-after.png`.

Lesson learned: *Agent Access* alone did give the data (checked: Test User has read, not edit, on Warranty records). It looked "missing" because the Minimum Access profile has no **Lightning Experience User** permission, so the user was in Classic. Data access and UI access are separate permissions.

## Checklist
- [x] Metadata deployed (29/29 components)
- [x] NovaHome Admin assigned to me
- [x] 50 records imported and checked: 10 Contacts, 15 Warranties (11 Active, 2 Expired, 2 Claimed), 10 Loyalty Members, 15 Shipments
- [x] Validation rule tried: expiry before purchase → "Expiry Date must be after Purchase Date." (record blocked)
- [x] Restricted-user test: verified in the org, see [access-check.md](access-check.md)
- [x] Committed + pushed · mark D03 **Done** in the Google Sheet
