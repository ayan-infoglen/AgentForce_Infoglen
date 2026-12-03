# D09: BUILD: Flow & Apex as agent actions (weekend)

**Learn (~1 h):**
- Trailhead *Flow Basics* → <https://trailhead.salesforce.com/content/learn/modules/flow-basics>
- Trailhead *Apex Basics & Database* → <https://trailhead.salesforce.com/content/learn/modules/apex_database>

## Key ideas
| Idea | Why it matters for agents |
|---|---|
| **Autolaunched Flow** with input/output variables | Becomes an agent action; the inputs are what the LLM fills from the conversation, the outputs are what it reads back |
| **`@InvocableMethod` / `@InvocableVariable`** | Makes Apex callable from Flow and from agents. The **label and description are read by the LLM**, so write them for the agent ("serial number printed on the product label…") |
| **Bulk-safe Apex** | Invocable methods get a *list* of requests: one SOQL query for all of them, never a query inside a loop |
| **`WITH USER_MODE`** | The query respects the running user's object, field and sharing access. For an agent that's the **agent user**, so the permission set decides what the agent can see |
| **Test classes** | Salesforce needs ≥75% coverage to deploy Apex to production; the program asks ≥85%. Tests should assert behaviour, not just run lines |

## What was built
| Component | What it does |
|---|---|
| Flow **Get Order Status** (`flows/Get_Order_Status.flow-meta.xml`) | Inputs `orderNumber` + `email` → Get Contact by email → Get Shipment with that order number **for that contact** → outputs `found`, `status`, `eta`, `carrier`, `trackingNumber`, `message` |
| Apex **WarrantyEligibilityService** (`classes/WarrantyEligibilityService.cls`) | Invocable *Check Warranty Eligibility*: serial number → `isEligible`, `status` (Active / Expired / Claimed / Not Found), `productName`, `expiryDate`, `message` |
| Apex **WarrantyEligibilityServiceTest** | 9 tests: active, case/space-insensitive serial, past expiry, status Expired, claimed, unknown serial, blank serial, missing date, bulk (5 requests, 1 query) |

**Security design:** the order lookup needs *both* the order number and the customer's email. The same "not found" message is returned whether the email or the order number is wrong, so the agent can't be used to find out whose order a number belongs to.

## Results
- Deploy with tests: **Succeeded**, 9/9 tests pass
- **Coverage: WarrantyEligibilityService 100%** (target ≥85%): see [apex-test-results.txt](apex-test-results.txt)
- Actions on real sample data: see [action-test-output.txt](action-test-output.txt)
  - `NH-ORD-10002` + `priya.sharma@novahome.test` → **Shipped, FedEx, ETA 2026-12-05**
  - same order + another customer's email → **not found**
  - `NH-SN-20037` → **eligible**, FrostMax 500 Refrigerator, under warranty until 29 Oct 2027

Flow Builder **Debug** with `NH-ORD-10002` + `priya.sharma@novahome.test`: Customer found? → Yes → Get Shipment → Order found? → *Shipment_Exists*:

![Flow debug run](flow-debug.png)

## Lesson
`Limits.getQueries()` must be read **before** `Test.stopTest()`: `stopTest()` resets the governor-limit counters, so a check after it always sees 0 (the first deploy failed on exactly this).

## Optional: see it yourself (10 min)
1. Setup → **Flows** → *Get Order Status* → open it in Flow Builder and look at the two Get Records + two Decisions. Click **Debug**, enter `NH-ORD-10002` and `priya.sharma@novahome.test`.
2. Setup → **Apex Test Execution** → run *WarrantyEligibilityServiceTest*, or Setup → **Apex Classes** → *WarrantyEligibilityService* to see 100% coverage. Screenshot → `coverage.png` (optional).

## Done when
- [x] Flow *Get Order Status* deployed and tested
- [x] Apex *WarrantyEligibilityService* deployed with ≥85% coverage (100%)
- [x] Committed + pushed · mark D09 **Done** in the Google Sheet
