# Merlion University: Business Ontology + Cortex Sense demo (Singapore higher ed)

An 8-minute executive demo for Singapore higher education leadership: an AI/BI dashboard shows a
first-year retention gap, the Business Ontology shows who governs what "retention" and "unmet need" mean,
and CoWork agents answer the board's questions with those governed definitions. "Merlion University" is
fictional and all data is synthetic. Fee and Tuition Grant amounts are illustrative only. Present with
[RUNBOOK.md](RUNBOOK.md).

> Business Ontology and Cortex Sense are preview features and must be enabled on your account.

## Deploy (one command, safe to re-run)

You need: [Snowflake CLI](https://docs.snowflake.com/en/developer-guide/snowflake-cli/index) (`snow`),
`python3`, and a connection whose role can create databases, warehouses, application packages and
ontology domains (ACCOUNTADMIN works).

```bash
git clone https://github.com/sfc-gh-isuryawinata/sg-higher-ed-ontology-sense.git
cd sg-higher-ed-ontology-sense
bash deploy.sh <your_connection>               # about 3 minutes
bash deploy.sh <your_connection> --with-sense  # optional: also the Cortex Sense workspace (demo beat 4)
bash deploy.sh <your_connection> --status      # what's deployed
```

| Step | Creates | Re-run behaviour |
|---|---|---|
| 1 | `DEMO_SG_HIGHER_ED` database (RAW, ANALYTICS, SENSE schemas), `DEMO_SG_HIGHER_ED_WH` | created only if missing |
| 2 | Synthetic data and analytics views | skipped when loaded; `--reload-data` rebuilds the identical data |
| 3 | Semantic view `ANALYTICS.SV_MERLION_UNIVERSITY` | replaced |
| 4 | Business Ontology: `Merlion University` + 4 subdomains, 29 nodes, 31 relationships, 43 representations, from `ontology/*.json` | only missing items are written, then the graph is read back and checked |
| 5 | Agents `MERLION_BASELINE_AGENT` (semantic view only) and `MERLION_STUDENT_SUCCESS_AGENT` (+ ontology search), attached to CoWork | replaced; attached only if not already |
| 6 | AI/BI dashboard `Merlion_Student_Success.dash` in your Snowsight **My Workspace** > `merlion-university/` | overwritten |
| 7 | `--with-sense` only: Cortex Sense workspace `SENSE.MERLION_UNIVERSITY`, managed by the Merlion University domain, plus `MERLION_SENSE_AGENT` (attached to CoWork) | build queued only when the scope changes (uses warehouse credits; minutes to hours) |

Nothing is manual. The data is reproducible: every deploy gives the same rows, so the numbers in
[RUNBOOK.md](RUNBOOK.md) always hold. Only Merlion University objects and domains are touched, so this
can share an account with other ontology demos.

`--with-sense` also needs PyYAML (`pip install pyyaml`) and the `SNOWFLAKE.CORTEX_SENSE_BUILDER` database
role. The link between the Sense workspace and the ontology domain is permanent for the life of the
workspace; teardown removes both.

## Check it works

```bash
bash deploy.sh <your_connection> --status   # expect 5 domains, 29 nodes, 31 edges, 43 links, 0 drafts
```

Open the AI/BI dashboard: **Projects > Workspaces > My Workspace > `merlion-university/Merlion_Student_Success.dash`**.
It has a Student Success tab and an Admissions and Aid tab, all read from the semantic view.

In **CoWork**, ask both "Merlion: Semantic View only" and "Merlion University Insights":
*"For the AY2025/26 intake, how did unmet need relate to first-year retention in Computing, and how are
Retention Rate, Unmet Need and Enrolled Student defined?"* Both should give about 60% with unmet need vs
88% without, matching the dashboard. Only the second should quote the governed definitions. The agents
appear in CoWork because deploy attaches them to the account's CoWork object (CoWork admin > Agents).

Present with [RUNBOOK.md](RUNBOOK.md).

## Tear down

```bash
bash deploy.sh <your_connection> --teardown
```

Removes, in order: the agents from CoWork, the dashboard file from My Workspace, the Cortex Sense
workspace, the Merlion University ontology domains (links, edges, nodes, then domains), the database
and the warehouse. It asks for confirmation first. Other demos' ontology
domains and CoWork agents are left alone.

## Changing the ontology

The ontology is code in `ontology/*.json`, one file per domain. `deploy` only adds what's missing; it
never edits existing nodes. To change a definition, either:
- edit the JSON, then `python3 scripts/ontology.py destroy -c <conn>` and redeploy, or
- edit in Snowsight, then `python3 scripts/export_ontology.py -c <conn>` to write it back to the repo.

## What's in the repo

| Path | Purpose |
|---|---|
| `deploy.sh` | Deploy, status and teardown |
| `sql/` | Setup, data, analytics views, semantic view, agents, teardown |
| `ontology/*.json` | The Business Ontology as code |
| `ontology/merlion_glossary.md` | Human-readable glossary the ontology was built from |
| `cortex_sense/scope.yaml` | Cortex Sense workspace sources |
| `scripts/` | `demo.py` (steps), `ontology.py` and `sense.py` (reconcilers), `export_ontology.py`, `sfexec.py` |
| `dashboard/` | AI/BI dashboard (`.dash`) uploaded to My Workspace |
| `design.md` | Data model and planted insights |
| `RUNBOOK.md` | Timed demo beats, expected answers, Q&A |
