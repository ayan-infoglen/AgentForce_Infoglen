# NovaHome: Agentforce + Data 360 Expert Program

My hands-on work for the 60-day Agentforce + Data 360 program (20-Nov-2026 → 18-Jan-2027).
Every task builds **NovaHome**, a fictional appliance retailer, in my own Developer Edition org.

- **Step-by-step guide for every day:** [docs/PROGRAM-GUIDE.md](docs/PROGRAM-GUIDE.md)
- **Evidence per day:** `docs/D01/`, `docs/D02/`, …
- **Salesforce metadata:** `force-app/main/default/`
- **Sample data:** `data/`

## Progress

| Day | Topic | Status |
|---|---|---|
| D01 | Free Agentforce + Data 360 org | Done |
| D02 | Dev tools, org tour, first grounded prompt | Done |
| D03 | NovaHome data model, security & sample data | Done |
| D04 | Agents vs bots vs copilots | Done |
| D05 | Integration basics (Named Credential + callout) | Done |
| D06 | Responsible AI: red-team + guardrails | Done |
| D07 | Agentforce architecture: Store Hours flow action | Done |
| D08 | The new Agentforce Builder: versions | Done |
| D09 | BUILD: Flow & Apex as agent actions | Done |
| D10 | BUILD: NovaHome Service Agent v1 | Done |
| D11 | Prompt Builder: Case Summary template | In progress |

## Working with this project

```bash
sf org login web --alias novahome --set-default        # connect my Developer Edition org
sf project retrieve start --manifest manifest/package.xml --target-org novahome
sf project deploy start --source-dir force-app --target-org novahome
```
