# D07: Agentforce architecture

**Learn (~45 min):** Trailhead *Agentforce Builder Basics* → <https://trailhead.salesforce.com/content/learn/modules/agent-builder-basics>

## Key ideas
| Building block | What it is | In NovaHome FAQ Agent |
|---|---|---|
| **Agent** | The whole assistant: role, instructions, running user, channels | *NovaHome FAQ Agent* |
| **Agent Router** (`start_agent`) | First step of every turn: picks a subagent by matching the question to subagent **descriptions** | Routes to Warranty / Store Hours / … |
| **Subagent** (formerly *topic*) | A job the agent can do: description + instructions + the actions it may use | `store_hours` |
| **Action** | Something the agent can *do*: a Flow, Apex, prompt template, API… The LLM reads the action's **description and input/output descriptions** to decide when and how to call it | `get_store_hours` → Flow `Get_Store_Hours` |
| **Instructions** | Natural-language rules for the subagent (when to call the action, what to say) | "Always call get_store_hours… never guess" |
| **Variables** | Values the agent remembers in a session (e.g. a verified customer id) | `VerifiedCustomerId` (unused yet; D40) |
| **Channels** | Where customers talk to it: Enhanced Chat, Slack, Agent API, voice | Preview only for now (D49) |
| **Atlas reasoning engine** | The loop: understand → plan (pick subagent + actions) → act → observe the result → answer | Visible in the Preview **trace** |

## What was built
| File | Purpose |
|---|---|
| `force-app/main/default/flows/Get_Store_Hours.flow-meta.xml` | Autolaunched Flow: input `city` → formula `cityUpper` → **Decision** (India store / US-UK store / other) → output `hours` |
| `…/aiAuthoringBundles/NovaHome_FAQ_Agent_1/…agent` | `store_hours` subagent now has the action `get_store_hours` (target `flow://Get_Store_Hours`, `with city=...` means the LLM fills the city from the conversation); hours were removed from the instructions, so answers must come from the Flow |

Flow tested from Apex before connecting it to the agent:
```
city = "mumbai " → Monday to Saturday 10am to 9pm, Sunday 11am to 7pm (local time). Closed on 25 December and 1 January.
city = "Paris"   → NO_STORE: NovaHome has no store in this city yet. Customers can order online with home delivery.
```

## Test in Preview (your part)
Reload Agent Builder (F5) first. Press **↻**, then ask:
1. `What time does your Mumbai store open on Sunday?` → trace: **Store Hours** subagent → **get_store_hours** action (input city = Mumbai) → "11am".
2. `Is there a NovaHome store in Paris?` → action returns NO_STORE → agent suggests ordering online.
3. `When does the store open?` (no city) → agent should ask which city, without calling the action.

Screenshot the trace of #1 showing the subagent **and** the action → `trace.png`.

## Result
![Trace: Store Hours subagent → get_store_hours action (city=Mumbai) → 11am–7pm, GROUNDED](trace.png)

Trace: **Store Hours** subagent → **get_store_hours** action with `city="Mumbai"` → "opens at 11am on Sunday and closes at 7pm" → output check **GROUNDED**.

## Done when
- [x] Flow `Get_Store_Hours` deployed and tested
- [x] Store Hours subagent has the Flow action
- [x] Trace screenshot showing subagent + action → `trace.png`
- [x] Committed + pushed · mark D07 **Done** in the Google Sheet
