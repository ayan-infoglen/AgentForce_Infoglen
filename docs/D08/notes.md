# D08: The new Agentforce Builder

**Learn (~45 min):**
- Trailhead *Explore the New Agentforce Builder* → <https://trailhead.salesforce.com/content/learn/modules/new-agentforce-builder-quick-look>
- Migration guide → <https://www.salesforce.com/agentforce/agent-builder/migration/>

## Key ideas
| Feature | What it is |
|---|---|
| **Agentforce Assistant / Optimizer** | AI helper inside the Builder that drafts or changes the agent from plain English. Its changes count only once **saved** (we saw this on D04) |
| **Canvas view** | Visual editor: subagents, instructions and actions as cards and forms |
| **Script view** | The same agent as **Agent Script** text, the `.agent` file in this repo. Canvas and Script are two views of one definition |
| **Save** | Saves the draft of the current version |
| **Commit Version** | Locks the version (read-only) so it can be activated and compared; further edits need **New Version** |
| **Preview + trace / event logs** | Test conversations and see the router's choice, actions, and output evaluation (GROUNDED…) |

## Steps (in the browser)
1. **Reload** Agent Builder (F5) so it has the latest version (with the Store Hours flow action).
2. **Commit v1:** click **Commit Version** (top right) → confirm. Version 1 is now locked.
3. Click **New Version** → Version 2 opens as a draft copy of v1.
4. Switch to **Script view** (the view toggle in the builder toolbar).
5. Find `subagent warranty:` → in its `instructions`, after the line
   `If the customer wants to raise a claim or the answer is not in this policy, say so and offer to connect them to a human agent.`
   add a new line with the same indentation:
   ```
   Answer in at most 2 short sentences, then remind the customer to register their product within 30 days if they have not already.
   ```
6. Switch back to **Canvas view** → open **Warranty** → check the new sentence is in its instructions.
7. **Save**, then **Commit Version** (v2).
8. Compare in **Preview**: use the **Version** dropdown (top left, next to the agent name) to switch between v1 and v2. Ask both the same question:
   `What warranty do I get on a NovaHome refrigerator?`
   - v1 → longer answer (several sentences).
   - v2 → at most 2 sentences + registration reminder.
9. Screenshots: v1 answer → `v1.png`, v2 answer → `v2.png`.

## Difference
**v1 vs v2:** v2 adds one Warranty instruction (*"Answer in at most 2 short sentences, then remind the customer to register…"*); the same question got a 5-sentence answer in v1 and a 3-sentence answer ending with the registration reminder in v2. The model followed the intent but not the exact "2 sentences" limit, so instructions guide an LLM but aren't hard rules (hard rules = Agent Script logic, D40).

| v1 | v2 |
|---|---|
| ![v1](v1.png) | ![v2](v2.png) |

In the repo: `aiAuthoringBundles/NovaHome_FAQ_Agent_1` (committed as `NovaHome_FAQ_Agent.v1`) and `aiAuthoringBundles/NovaHome_FAQ_Agent_2` (v2). Committing also **activated** the agent (the Builder now shows *Deactivate*).
**From now on, changes go into a new version** (New Version → v3); committed versions are read-only.

## Done when
- [x] Two committed versions
- [x] One-line difference written above
- [x] `v1.png`, `v2.png` added here
- [x] Committed + pushed · mark D08 **Done** in the Google Sheet
