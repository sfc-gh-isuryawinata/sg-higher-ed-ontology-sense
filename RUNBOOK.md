# Merlion University: Business Ontology + Cortex Sense - Runbook

**Audience:** Singapore higher education leaders (Provost office, Registrar, Student Affairs, Financial Aid, IR/analytics)
**Duration:** 7-9 minutes  **Account:** sfseapac (AWS ap-southeast-1, Singapore)  **Database:** `DEMO_SG_HIGHER_ED`

Merlion University is fictional and every number is synthetic. Fee and Tuition Grant amounts are
illustrative and are not MOE or institutional figures. Say this in the first minute.

## Story
Every faculty, the Registrar and the Financial Aid office each have their own "retention rate",
"enrolled student" and "financial need". When leadership asks a question, the AI (or the analyst)
guesses which one to use. Business Ontology records one agreed meaning for each term across
three domains. Cortex Sense makes every agent and query use it. **Aha:** a plain-English
question in Cowork returns the governed answer, cites the definition, and finds the real driver:
Computing's AY2025/26 intake retained only ~66% of students with Unmet Need, vs ~90% without.

## One-time setup (before the first run)
1. Run in order: `01_setup.sql`, `02_data.sql`, `03_analytics.sql`, `04_semantic_view.sql`,
   `05_agent.sql`, `06_native_app.sql` (from this folder, `snow sql -c <conn> -f <file>`).
2. **Generate the ontology in Snowsight** (AI and ML > Business Ontology > Generate):
   - Domain: `Merlion University`. Optional subdomains: `Admissions and Enrolment`,
     `Student Success`, `Financial Aid and Billing`, `Graduate Outcomes`.
   - Sources: semantic view `DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY` and the file
     `ontology/merlion_glossary.md`.
   - The generation run uses warehouse credits and produces drafts. Review and publish them.
     Check that these exist: Enrolled Student (shared), Citizenship Status (SC/PR/IS), First-Year
     Retention Rate, First-Year Persistence Rate, Yield Rate, Unmet Need (loans excluded),
     Tuition Grant (synonym TG), Graduate Employment Rate, plus the relationships at the end of
     the glossary.
   - Generation creates the Cortex Sense workspace linked to the Domain.
3. **Ground the agent**: in Snowsight (AI and ML > Agents > `MERLION_STUDENT_SUCCESS_AGENT` > Edit),
   add the Business Ontology tool (domain `Merlion University`) and the Cortex Sense workspace
   from step 2. Save.
4. Open the app once: Data Products > Apps > `MERLION_INSIGHTS_APP` (pick warehouse
   `DEMO_SG_HIGHER_ED_WH` if asked).

## Pre-flight (15 min before)
- [ ] Role ACCOUNTADMIN (or the demo role), warehouse `DEMO_SG_HIGHER_ED_WH` resumed
- [ ] Snowsight tabs open: Business Ontology (Merlion University domain), the Cortex Sense workspace,
      a Workspace with the beat 2 query, Cowork with the Merlion agent selected, the Native App
- [ ] Ask each Cowork question once to warm caches; note the answers below still hold

## Beats
| # | Time | Show | Type / click | Expected result | Fallback |
|---|---|---|---|---|---|
| 1 | 0:00-1:00 | Framing slide or Snowsight home | "Three offices, three meanings of retention. Fictional uni, synthetic data, Singapore region." | Audience recognises the problem (MOE-style reporting, faculty dashboards that disagree) | Talk track only |
| 2 | 1:00-2:00 | Snowsight Workspace: the data | `SELECT faculty_name, has_first_year_unmet_need, first_year_retention_rate FROM SEMANTIC_VIEW(DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY DIMENSIONS first_year.faculty_name, first_year.has_first_year_unmet_need METRICS first_year.first_year_retention_rate WHERE first_year.intake_cohort = 'AY2025/26');` | 12 rows; Computing with Unmet Need ~0.66 | Show `design.md` planted-insight table |
| 3 | 2:00-4:00 | Business Ontology: Merlion University domain | Open the graph. Click **Enrolled Student**, show it used by Admissions and Student Success. Click **Citizenship Status** (SC/PR/IS). Click **Unmet Need**: "loans excluded". Click **First-Year Retention Rate** vs **Persistence Rate** | Definitions, synonyms (TG, poly, AU), representations to tables, relationships | Open `ontology/merlion_glossary.md` |
| 4 | 4:00-5:00 | Cortex Sense workspace | Show sources (semantic view + glossary), the link to the Domain, and the steward approval step | "One governed context every agent and CoCo reads before it writes SQL" | Describe; skip to beat 5 |
| 5 | 5:00-7:00 | Cowork, agent "Merlion University Insights" | Ask: *For the AY2025/26 intake, how did unmet need relate to first-year retention in Computing, and how is Retention Rate defined?* | ~90% without Unmet Need vs ~66% with; one-line governed definition of Retention Rate and Unmet Need | Follow-up: *Which admission route has the lowest yield into Engineering?* -> Polytechnic Diploma ~36% vs ~57-62% for other routes |
| 6 | 7:00-8:30 | Native App: Merlion University Insights | Student Success tab, cohort AY2025/26: retention by faculty (Computing gap). Admissions and Aid tab: poly yield into Engineering, Unmet Need by income band | Same numbers as Cowork; same definitions in captions | Run beat 2 query and show the chart in Workspace |
| 7 | 8:30-9:00 | Close | "Define once in the ontology, govern with Cortex Sense, reuse in Cowork, apps and CoCo." | | |

## Expected answers (validated)
| Question | Answer |
|---|---|
| Retention, Computing AY2025/26, with vs without Unmet Need | 65.7% (105 students) vs 89.8% (205) |
| Retention, all other faculties/cohorts, with vs without Unmet Need | 82.7% vs 94.7% |
| Yield, Polytechnic Diploma into Engineering | 36.2% (vs 58.7% for poly into other faculties) |
| Students / applications | 7,685 matriculated / 24,000 applications |

## Q&A Prep
- *Is this our data / MOE data?* No. Fictional university, synthetic data, illustrative fees.
- *PDPA and student privacy?* Matric numbers are synthetic. The app shows only aggregates. Masking
  policies and row access by faculty can be added to the same objects.
- *Data residency?* The demo runs in AWS ap-southeast-1 (Singapore).
- *Who owns definitions?* Stewards approve every ontology draft. Nothing is published automatically.
- *How does this reach other tools?* The same semantic view and ontology serve Cowork, Cortex Code,
  apps and BI.
- *Availability?* Business Ontology and Cortex Sense are in preview. Check availability for the
  customer's account and region before promising timelines.

## Teardown
Run `99_teardown.sql` after the engagement. Delete the Business Ontology domain and Cortex Sense
workspace in Snowsight as well.
