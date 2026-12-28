# Merlion University: Business Ontology + Cortex Sense demo (Singapore higher ed)

A 7-9 minute Snowsight demo for Singapore higher education. "Merlion University" is fictional
and all data is synthetic. Fee and Tuition Grant amounts are illustrative only.

## Setup (about 20 minutes, once)

You need: [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/index) (`snow`), a connection to an
account with Business Ontology and Cortex Sense enabled, and a role that can create databases,
warehouses and application packages (ACCOUNTADMIN works).

### Step 1. Build the data, agent and app (5 min, terminal)

```bash
git clone https://github.com/sfc-gh-isuryawinata/sg-higher-ed-ontology-sense.git
cd sg-higher-ed-ontology-sense
for f in 01_setup 02_data 03_analytics 04_semantic_view 05_agent 06_native_app; do
  snow sql -c <your_connection> -f $f.sql || break
done
```

Run it from the repo folder: `06_native_app.sql` uploads the app files using relative paths.
Everything is created in `DEMO_SG_HIGHER_ED`, plus `DEMO_SG_HIGHER_ED_WH`, `MERLION_INSIGHTS_PKG`
and `MERLION_INSIGHTS_APP`.

### Step 2. Generate the Business Ontology (10 min, Snowsight)

1. Go to **AI & ML > Business Ontology > Generate Ontology** (not "Import from Semantic Views",
   which skips the glossary). Use an unrestricted chat so it can write drafts directly.
2. Attach `ontology/merlion_glossary.md` and paste:
   > Generate a Business Ontology in a new Domain called "Merlion University" from the semantic
   > view DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY and the attached glossary. Follow the
   > glossary's domain layout (four subdomains, shared terms on the parent). Keep the Cortex Sense
   > workspace in DEMO_SG_HIGHER_ED.SENSE.
3. On the summary card, check it shows a **new** Domain (not an existing one from another demo),
   then reply `generate`. The run uses warehouse credits and creates the linked Cortex Sense
   workspace.
4. If the chat asks follow-up questions, the glossary already answers them (definitions for every
   term, Enrolled Student's link to `enrolled_students`, subdomain placement).
5. When it finishes, review the drafts and **publish** them. Check that these are present:
   Enrolled Student, Citizenship Status (SC/PR/IS), First-Year Retention Rate,
   First-Year Persistence Rate, Yield Rate, Unmet Need, Tuition Grant.

### Step 3. Connect the agent to the ontology (2 min, Snowsight)

**AI & ML > Agents > MERLION_STUDENT_SUCCESS_AGENT > Edit > Tools**: add the Business Ontology
(domain `Merlion University`) and the Cortex Sense workspace from Step 2. Save.

### Step 4. Check it works (3 min)

- [ ] **Cowork**: pick "Merlion University Insights" and ask *"For the AY2025/26 intake, how did unmet
      need relate to first-year retention in Computing, and how is Retention Rate defined?"*
      Expect about 66% with unmet need vs 90% without, and the glossary's definitions.
- [ ] **App**: open **Data Products > Apps > MERLION_INSIGHTS_APP** and check both tabs load.

Then follow [RUNBOOK.md](RUNBOOK.md) to present.

## What's in the repo

| File | Purpose |
|---|---|
| `01_setup.sql` to `06_native_app.sql` | Build scripts (Step 1) |
| `ontology/merlion_glossary.md` | Governed definitions for the ontology (Step 2) |
| `app/` | Native App Streamlit dashboard |
| `design.md` | Data model and planted insights |
| `RUNBOOK.md` | Timed demo beats, expected answers, Q&A |
| `99_teardown.sql` | Cleanup |

## Teardown

```bash
snow sql -c <your_connection> -f 99_teardown.sql
```

Then delete the `Merlion University` domain and its Cortex Sense workspace in Snowsight.
