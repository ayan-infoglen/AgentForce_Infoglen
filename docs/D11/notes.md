# D11: Prompt Builder

**Learn (~45 min):** Trailhead *Prompt Builder Basics* → <https://trailhead.salesforce.com/content/learn/modules/prompt-builder-basics>

## Key ideas
| Template type | What it does | Where it shows up |
|---|---|---|
| **Sales Email** | Drafts an email grounded on a record | Email composer |
| **Field Generation** | Fills one field from other data on the record | ✨ button next to the field on a Lightning record page |
| **Record Summary** | Summarises a record | Agents / Copilot |
| **Flex** | Any inputs you define (records, text…) | Agent actions, Flow, Apex |

**Grounding:** merge fields like `{!$Input:Case.Description}` put real record data into the prompt, so the LLM answers from facts instead of guessing. Grounding can also come from a Flow, Apex, related lists or (later) Data 360 retrievers. Any template can also be used as an **agent action**.
**Einstein Trust Layer:** the resolved prompt goes through masking, toxicity checks and zero data retention before and after the LLM.

## What was built in the org
| Piece | Details |
|---|---|
| Field **Case.AI Summary** (`AI_Summary__c`, Long Text) | Target of the template. Editable via *NovaHome Admin*, read-only via *NovaHome Agent Access* |
| Prompt template **Case Summary** (`genAiPromptTemplates/Case_Summary…`) | Type **Field Generation**, object Case → field AI Summary, model GPT-4.1 (Salesforce default). Grounded on Subject, Description, Status, Priority, Origin, Contact name. Rules: ≤3 sentences, problem → status → next step, no invented facts, no email/phone |
| 6 sample Cases (`scripts/apex/d11-sample-cases.apex`) | Fridge not cooling (Priya), delayed order (Neha), cracked oven glass (Rahul), noisy washer (Arjun), warranty registration question (Emily), escalated warranty claim (Imran) |

### Test from Apex (before using the UI)
Case 00001026, *FrostMax 500 fridge not cooling*:
> The customer reports that her FrostMax 500 Refrigerator is not cooling, although the freezer is still working. The case is new and marked high priority; she has already switched it off for 10 minutes and checked the door seal. You should arrange a technician visit for this week as requested.

### Deploy lessons (Prompt Builder metadata)
- A Field Generation template's input must be named **`RelatedEntity`** (merge fields still use `{!$Input:Case.…}`).
- Don't invent the version ID: deploy once, Salesforce generates `versionIdentifier`; then set **`activeVersionIdentifier`** to it, or calls fail with *"No active template version"*.

## Your part (browser, ~20 min)
1. Open any NovaHome Case (App Launcher → **Cases** → e.g. *00001026 FrostMax 500 fridge not cooling*).
2. ⚙️ → **Edit Page** (Lightning App Builder).
   - If the Details section is one big "Record Detail" block, select it and click **Upgrade Now** (Dynamic Forms) → Finish.
3. From the **Fields** tab drag **AI Summary** onto the page (e.g. under Description).
4. Click the AI Summary field on the canvas → in the right panel find **Prompt Template** (Einstein) → choose **Case Summary**.
5. **Save** → **Activate** → *Assign as Org Default* → Desktop → Save. Back to the record.
6. On 3 Cases: click **Edit** on AI Summary → the ✨ (sparkle) button → **Use** → **Save**.
7. Screenshot each generated summary → `summary-1.png`, `summary-2.png`, `summary-3.png`.
8. Optional: Setup → **Prompt Builder** → open *Case Summary* → **Preview** with a case to see the **resolved prompt** (the prompt with the real case data merged in).

## Done when
- [x] Field Generation template *Case Summary* grounded on Case fields (deployed, active, tested)
- [ ] AI Summary on the Case record page with the template assigned
- [ ] 3 generated summaries (screenshots)
- [ ] Committed + pushed, D11 marked **Done** in the Google Sheet
