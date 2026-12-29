# Merlion University: one version of the truth, ready for AI - Executive Runbook

**Audience:** university leadership: President, Provost, CFO, Vice-President (Students), CIO / Chief Data Officer
**Duration:** 8 minutes  **Account:** sfseapac (AWS ap-southeast-1, Singapore)  **Database:** `DEMO_SG_HIGHER_ED`

Merlion University is fictional and every number is synthetic. Fee and Tuition Grant amounts are
illustrative and are not MOE or institutional figures. Say this in the first minute.

## The story in one line
*"Your board asks why first-year students are leaving and what it would cost to keep them. Today that takes
weeks and three versions of the answer. Here it takes one question, and the answer uses the university's
own definitions."*

## Why this lands with executives
| Executive | What they care about | What they see |
|---|---|---|
| President / Provost | Student outcomes, rankings, MOE and board reporting | The retention gap by faculty, and one agreed definition of "retention" |
| CFO | Where aid money moves outcomes | The cost to close the aid gap for one cohort, in SGD |
| VP (Students) | Who is at risk, early enough to act | Students with unmet need, by faculty and citizenship status (SC/PR/IS) |
| CIO / CDO | Trust, governance, PDPA, cost of change | Definitions governed in the data platform, data that never leaves Snowflake, in the Singapore region |

## What makes this different (the points to land)
1. **One meaning, governed once.** The Business Ontology records what *Retention Rate*, *Unmet Need* and
   *Enrolled Student* mean, approved by a data steward. Every dashboard, agent and analyst uses that meaning.
2. **AI that uses your definitions, not its own.** The same question to an agent without the ontology gets
   the right numbers but makes up the definitions. With the ontology it quotes the university's.
3. **Governed where the data lives.** Numbers come from the semantic view in Snowflake. No extracts, no copies
   in a BI tool, the same access controls on every surface. The data stays in AWS Singapore.
4. **Business people ask, in plain English.** Leaders ask CoWork directly, in SGD and AY terms, and get the
   same numbers as the dashboard.

## Set-up and pre-flight (15 min before)
- [ ] Deployed with `bash deploy.sh <connection>` (add `--with-sense` if you show the optional beat). See [README.md](README.md).
- [ ] `bash deploy.sh <connection> --status` shows 29 nodes, 31 edges, 43 links, 0 drafts
- [ ] Warehouse `DEMO_SG_HIGHER_ED_WH` resumed; role ACCOUNTADMIN (or the demo role)
- [ ] Tabs open, in this order:
  1. AI/BI dashboard: Projects > Workspaces > My Workspace > `merlion-university/Merlion_Student_Success.dash`
  2. Business Ontology: the Merlion University domain graph
  3. CoWork with "Merlion: Semantic View only" in one tab and "Merlion University Insights" in another
- [ ] Ask the two CoWork questions once in each agent to warm caches; check they match the answers below

## Beats
| # | Time | Act | Show and say | Expected | Fallback |
|---|---|---|---|---|---|
| 1 | 0:00-0:45 | The board question | No screen, or a title slide. *"Three offices, three numbers for retention. Finance and Student Affairs each have their own idea of financial need. Which one goes to the board?"* State: fictional university, synthetic data, running in Singapore. | Nods from the room | Talk track only |
| 2 | 0:45-2:15 | **See it** | AI/BI dashboard, **Student Success** tab. Read the four KPIs aloud. Point at **Retention by faculty**: Computing students with unmet need are far below everyone else. *"This is live on governed data, with no extract behind it."* | 2,008 enrolled; retention 86.7% (down 2.2 pts); 74.0% with unmet need; Computing 59.8% with unmet need vs 87.6% without | Beat 2 query below, in a worksheet |
| 3 | 2:15-3:30 | **Trust it** | Business Ontology graph. *"Who decided what 'retention' and 'unmet need' mean? Here."* Click **First-Year Retention Rate** (vs Persistence), **Unmet Need** (loans don't count), **Enrolled Student** (shared by Admissions and Student Success), **Citizenship Status** (SC/PR/IS). *"Approved by a steward, linked to the data the dashboard reads."* | Definitions, synonyms (TG, poly, AU), links to the semantic view | Open `ontology/merlion_glossary.md` |
| 4 | 3:30-5:30 | **The risk of AI without meaning** | CoWork, ask **both** agents Q1. *"Same numbers. Now look at the definitions."* The semantic-view-only agent paraphrases Unmet Need and leaves out Expected Family Contribution; the ontology-grounded agent quotes the governed definition, domain by domain. *"One of these goes in a board paper. Only one is the university's."* | Both: 59.8% vs 87.6%. Only "Merlion University Insights" quotes `Merlion University.Financial Aid and Billing.Unmet Need` | Show the expected answers table below |
| 5 | 5:30-7:00 | **Act on it** | "Merlion University Insights", ask Q2 (the CFO question). *"In one question: what it would cost, who is affected, and the definitions it used."* | About SGD 611,100 to close the gap for 102 students; 41 of them did not return; international students are 56% of the cost | Show the expected answers table below |
| 6 | 7:00-8:00 | Close | Back to the dashboard. *"Same numbers, same definitions, whether you read a dashboard or ask an agent. Defined once, governed in Snowflake, used everywhere, including by the AI."* Offer the next step: a workshop on the university's own top 10 terms. | | |

**Optional, for a CIO-heavy room (+1 min, needs `--with-sense`):** Cortex Sense workspace `MERLION_UNIVERSITY`.
Show its sources (tables, semantic view, query history) and its link to the Merlion University domain.
*"Cortex Sense gives every agent and Cortex Code the right tables and the governed meaning before it writes SQL."*

### Questions to ask
- **Q1:** *For the AY2025/26 intake, how did unmet need relate to first-year retention in Computing, and how are
  Retention Rate, Unmet Need and Enrolled Student defined?*
- **Q2 (CFO):** *What would it cost in SGD to close the first-year Unmet Need gap for the AY2025/26 Computing
  intake, and how many of those students did we lose after first year?*
- **If time allows:** *Which admission route has the lowest yield into Engineering?* (Polytechnic Diploma, about 36%
  vs 58-65% for other routes: a recruitment conversation for the Provost.)

Beat 2 fallback query: `SELECT * FROM SEMANTIC_VIEW(DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY DIMENSIONS first_year.faculty_name, first_year.has_first_year_unmet_need METRICS first_year.first_year_retention_rate WHERE first_year.intake_cohort = 'AY2025/26');`

## Expected answers (identical on every deploy)
| Question | Answer |
|---|---|
| AY2025/26 intake: enrolled, retention (vs AY2024/25) | 2,008; 86.7% (down 2.2 pts) |
| AY2025/26 intake: did not return / of whom had unmet need | 268 / 173 |
| Retention, Computing AY2025/26, with vs without Unmet Need | 59.8% (102 students) vs 87.6% (234) |
| Cost to close first-year Unmet Need, Computing AY2025/26 | SGD 611,100 (SC 152,500; PR 116,550; IS 342,050); 41 of the 102 did not return |
| Retention, all other faculties/cohorts, with vs without Unmet Need | 79.2% vs 94.3% |
| Yield, Polytechnic Diploma into Engineering | 35.8% (vs 60.9% for poly into other faculties) |
| Students / applications | 7,829 matriculated / 24,000 applications |

## Executive Q&A
- *Is this our data, or MOE's?* No. A fictional university with synthetic data and illustrative fees. The next
  step is the same build on your data.
- *Does closing the aid gap keep the students?* The data shows a link, not proof. The agent says so too. It tells
  you where to pilot an intervention and how to measure it.
- *Who owns the definitions?* Your data stewards. Every change is a draft until a steward approves it.
- *PDPA and student privacy?* Data stays in Snowflake under one set of access controls; nothing is extracted to
  a BI tool. Masking and row access by faculty apply to every surface, including the agent.
- *Where does the data live?* This demo runs in AWS ap-southeast-1 (Singapore).
- *How long would this take for us?* Start with the 10 to 20 terms that reach the board. The ontology is built
  from your existing semantic views, documents and query history, and grows from there.
- *Is it available today?* Business Ontology and Cortex Sense are in preview. Confirm availability for the
  account and region before committing dates.

## Presenter notes
- Keep the room on the business question. Show the ontology graph for a minute at most; executives need to
  see that definitions are governed, not how the graph is built.
- If an agent answer is slow, talk through the dashboard while it runs.
- The baseline agent's wording varies from run to run, but it doesn't have the governed definitions, so it
  paraphrases them. Point at the Unmet Need line: whether Expected Family Contribution is included changes
  who qualifies for aid.

## Teardown
`bash deploy.sh <connection> --teardown` removes the CoWork agents, the dashboard file, the Sense workspace,
the Merlion University ontology domains, the database and the warehouse.
