# Merlion University: Business Ontology + Cortex Sense - Runbook

**Audience:** Singapore higher education leaders (Provost office, Registrar, Student Affairs, Financial Aid, IR/analytics)
**Duration:** 7-9 minutes  **Account:** sfseapac (AWS ap-southeast-1, Singapore)  **Database:** `DEMO_SG_HIGHER_ED`

Merlion University is fictional and every number is synthetic. Fee and Tuition Grant amounts are
illustrative and are not MOE or institutional figures. Say this in the first minute.

## Story
Every faculty, the Registrar and the Financial Aid office each have their own "retention rate",
"enrolled student" and "financial need". When leadership asks a question, the AI (or the analyst)
guesses which one to use. Business Ontology records one agreed meaning for each term across
three domains. Cortex Sense makes every agent and query use it. **Aha:** the same plain-English
question in Cowork, asked of two agents: the semantic-view-only agent gets the numbers but makes up
the definitions; the ontology-grounded agent quotes the governed ones. The real driver: Computing's
AY2025/26 intake retained only ~60% of students with Unmet Need, vs ~88% without.

## One-time setup (before the first run)
`bash deploy.sh <connection>` (add `--with-sense` for beat 4). See [README.md](README.md).

## Pre-flight (15 min before)
- [ ] `bash deploy.sh <connection> --status` shows 29 nodes, 31 edges, 43 links, 0 drafts
- [ ] Role ACCOUNTADMIN (or the demo role), warehouse `DEMO_SG_HIGHER_ED_WH` resumed
- [ ] Snowsight tabs open: the AI/BI dashboard (Projects > Workspaces > My Workspace >
      `merlion-university/Merlion_Student_Success.dash`), Business Ontology (Merlion University domain),
      the Cortex Sense workspace, CoWork, and optionally the Native App
- [ ] In CoWork, both "Merlion: Semantic View only" and "Merlion University Insights" are listed; ask each
      question once to warm caches and check the answers below still hold

## Beats
| # | Time | Show | Type / click | Expected result | Fallback |
|---|---|---|---|---|---|
| 1 | 0:00-0:45 | Framing | "Three offices, three meanings of retention. Fictional uni, synthetic data, Singapore region." | Audience recognises the problem (MOE-style reporting, faculty dashboards that disagree) | Talk track only |
| 2 | 0:45-2:15 | AI/BI dashboard, Student Success tab | Point at the KPIs, then **Retention by faculty**: Computing's bar with Unmet Need is far lower. Hover the Computing trend line. Switch to **Admissions and Aid**: the Polytechnic Diploma x Engineering cell in the yield heatmap | AY2025/26 retention 86.7%; with Unmet Need 74.0%; Computing with Unmet Need ~60% vs ~88%; poly into Engineering ~36% yield | Run the beat 2 query below in a worksheet |
| 3 | 2:15-4:00 | Business Ontology: Merlion University domain | "The dashboard says *retention* and *unmet need*. Who decided what those mean?" Open the graph. Click **Enrolled Student** (shared by Admissions and Student Success), **Citizenship Status** (SC/PR/IS), **Unmet Need** ("loans excluded"), **First-Year Retention Rate** vs **Persistence Rate** | Definitions, synonyms (TG, poly, AU), representations to the same semantic view the dashboard reads, relationships | Open `ontology/merlion_glossary.md` |
| 4 | 4:00-4:45 | Cortex Sense workspace `MERLION_UNIVERSITY` | Show its sources (tables, semantic view, query history), the link to the Merlion University domain, and the steward approval step | "One governed context every agent and CoCo reads before it writes SQL" | Not deployed with `--with-sense`: describe it; skip to beat 5 |
| 5 | 4:45-7:30 | CoWork: "Merlion: Semantic View only", then "Merlion University Insights" | Ask both: *For the AY2025/26 intake, how did unmet need relate to first-year retention in Computing, and how are Retention Rate, Unmet Need and Enrolled Student defined?* | Same numbers as the dashboard (~60% vs ~88%). The baseline paraphrases the definitions (drops Expected Family Contribution from Unmet Need); the grounded agent quotes the domain-qualified governed definitions | Follow-up: *Which admission route has the lowest yield into Engineering?* -> Polytechnic Diploma ~36% vs ~58-65% for other routes |
| 6 | 7:30-8:15 | Back to the AI/BI dashboard (optional: Native App "Merlion University Insights") | "Same numbers, same definitions, whether you read a dashboard, an app or ask an agent." Optionally ask CoCo in the dashboard to add a tile, e.g. *add retention by residence* | Dashboard and CoWork agree | Skip |
| 7 | 8:15-9:00 | Close | "Define once in the ontology, govern with Cortex Sense, reuse in dashboards, CoWork, apps and CoCo." | | |

Beat 2 fallback query: `SELECT * FROM SEMANTIC_VIEW(DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY DIMENSIONS first_year.faculty_name, first_year.has_first_year_unmet_need METRICS first_year.first_year_retention_rate WHERE first_year.intake_cohort = 'AY2025/26');`

## Expected answers (identical on every deploy)
| Question | Answer |
|---|---|
| Retention, Computing AY2025/26, with vs without Unmet Need | 59.8% (102 students) vs 87.6% (234) |
| Retention, all other faculties/cohorts, with vs without Unmet Need | 79.2% vs 94.3% |
| Yield, Polytechnic Diploma into Engineering | 35.8% (vs 60.9% for poly into other faculties) |
| Students / applications | 7,829 matriculated / 24,000 applications |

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
`bash deploy.sh <connection> --teardown` removes the Sense workspace, the Merlion University ontology
domains, the Native App, the database and the warehouse.
