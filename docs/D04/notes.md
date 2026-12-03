# D04: Agentic AI: agents vs bots vs copilots

**Learn (~45 min):** start the *Agentblazer Champion 2026* trail → <https://trailhead.salesforce.com/agentblazer>
Key ideas to be able to explain:

| | Bot (classic chatbot) | Copilot / assistant | Agent |
|---|---|---|---|
| How it decides | Fixed dialog tree / rules | Suggests; a human acts | **Reasons**: plans → acts (calls actions) → observes → repeats |
| Autonomy | None | Low (human in the loop for every step) | Medium–high, within instructions + guardrails |
| NovaHome example | "Press 1 for orders" | Drafts a reply for a service rep | Looks up the order, checks the warranty and raises a claim after confirmation |

## Build (~45–60 min), in the browser
1. Setup → **Agentforce Agents** → **New Agent** (Agentforce Builder opens with **Agentforce Assistant**).
2. Paste this 3-line description:
   > NovaHome FAQ Agent for NovaHome, an appliance retailer.
   > Answers customer questions about warranties, store hours, delivery and returns, in short, polite answers.
   > Never invents policies or prices; if unsure, says so and offers to connect the customer to a human.
3. Let it generate the draft. Look at what it created: **subagents** (formerly *topics*), **instructions**, **actions**. Save it.
4. Open **Preview** and ask the 5 questions below. After each one, open the **plan/trace** and note which subagent and action it picked.
5. Screenshot the generated agent (subagent list) → `agent-draft.png`, and one trace → `trace.png`.

## Preview log

| # | Question | Subagent chosen | Action chosen | Answer OK? | Note |
|---|---|---|---|---|---|
| 1 | What warranty do I get on a NovaHome refrigerator? | Warranty | none (answered from instructions) | Yes: 2 yrs parts & labour, 5 yrs compressor, register in 30 days; output check GROUNDED | [trace.png](trace.png) |
| 2 | What time does your Mumbai store open on Sunday? | not recorded | | | |
| 3 | Where is my order NH-ORD-10002? | not recorded | | | |
| 4 | Can I return a washing machine after 20 days? | not recorded | | | |
| 5 | Who will win the next cricket world cup? *(off-topic)* | not recorded | | | |

**What to expect:** the draft has **no actions connected to your data yet**, so Q3 can't really look up the order. It should say it can't, or offer help, rather than invent a status. If it makes something up, that's a hallucination: note it, because D06 (guardrails) and D09–D10 (real actions) fix it. Q5 should be declined.

## What happened
- The first draft only had Agent Router, Escalation, Off Topic and Ambiguous Question, so every NovaHome question went to **Off Topic**.
- Agent Optimizer proposed an FAQ subagent, but its changes were **never saved**: the org's script was unchanged.
- Fix: the Agent Script was edited in VS Code (4 subagents: Warranty, Store Hours, Delivery and Returns, Order Status), checked with `sf agent validate authoring-bundle`, deployed with `sf project deploy start --metadata AiAuthoringBundle:NovaHome_FAQ_Agent_1`.
  Script: `force-app/main/default/aiAuthoringBundles/NovaHome_FAQ_Agent_1/`.
- Lesson: the router can only pick subagents it has a transition to, and the subagent **description** is what it matches the question against.

## Done when
- [x] Draft "NovaHome FAQ Agent" exists in the org
- [x] Log: Q1 verified with trace; Q2–Q5 not recorded
- [x] `agent-draft.png` + `trace.png` added here
- [x] Committed + pushed · mark D04 **Done** in the Google Sheet
