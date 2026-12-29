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
  1. AI/BI dashboard: Projects > Workspaces > My Workspace > `merlion-university/Merlion_Student_Success.dash`,
     with the filters on their defaults (**Intake cohort** AY2025/26, **Faculty** Computing)
  2. Business Ontology: the Merlion University domain graph
  3. CoWork with "Merlion: Semantic View only" in one tab and "Merlion University Insights" in another
- [ ] Ask the two CoWork questions once in each agent to warm caches; check they match the answers below

## The dashboard story (tell it in beat 2)
Merlion University grew its intake to 2,008 students this year, 4% more than last year. First-year retention
still fell 2.2 points, to 86.7%. The leak is not spread evenly. A third of the intake has unmet need: their fees,
after grants and bursaries, are more than their families are expected to pay. Only 74% of them come back for
second year.

Look by faculty and one bar stands out. In Computing, just 59.8% of students with unmet need returned,
against 87.6% of their classmates without it. That is not a long-term pattern. Switch the cohort filter and
Computing was at 78.4% a year earlier, so this intake fell almost 19 points in one year. Switch the faculty
filter to Engineering and the same group holds at 79.5%. Something changed in Computing this year, and it hits
the students who are short of money.

The **Admissions and Aid** tab shows why money is the right place to look. Unmet need sits in the two lower
income bands: 66% of students in the $1,500 - $2,999 band and 45% below $1,500, against none at $5,000 and
above. International students pay the highest average net fee, about SGD 16,500 against SGD 6,500 for
citizens. The board's question, *"why are
first-years leaving?"*, now has a sharper version: *"what would it cost to close the gap for these 102 Computing
students?"* That is the question we hand to the agent in beat 5.

## Beats
Target 8 minutes. The core path below runs 7:45; use the optional beats to stretch to 9.

| # | Time | Act | Show and say | Expected | Fallback |
|---|---|---|---|---|---|
| 1 | 0:00-0:45 | The board question | No screen, or a title slide. *"Three offices, three numbers for retention. Finance and Student Affairs each have their own idea of financial need. Which one goes to the board?"* State: fictional university, synthetic data, running in Singapore. | Nods from the room | Talk track only |
| 2 | 0:45-2:30 | **See it** | AI/BI dashboard, **Student Success** tab, filters on defaults. Read the four KPIs aloud (0:30). Point at **First-Year Retention Rate by faculty**: Computing students with unmet need are far below everyone else (0:30). Make **two filter changes and no more** (0:45): **Intake cohort** to AY2024/25 (*"a year ago Computing was in line with everyone else"*), back to AY2025/26; then **Faculty** to Engineering (*"same students, different faculty: no collapse"*), back to Computing. *"This is live on governed data, with no extract behind it."* | 2,008 enrolled (+4.1%); retention 86.7% (2.2 pts down); 74.0% retained with unmet need; 33.1% with unmet need; Computing 59.8% with unmet need vs 87.6% without; AY2024/25 Computing 78.4%; Engineering AY2025/26 79.5% | If the filters are slow, skip them and tell the AY2024/25 and Engineering numbers from the story. Beat 2 query below, in a worksheet |
| 3 | 2:30-3:30 | **Trust it** | Business Ontology graph. *"Who decided what 'retention' and 'unmet need' mean? Here."* Click **First-Year Retention Rate** (vs Persistence), **Unmet Need** (loans don't count), **Enrolled Student** (shared by Admissions and Student Success), **Citizenship Status** (SC/PR/IS). *"Approved by a steward, linked to the data the dashboard reads."* | Definitions, synonyms (TG, poly, AU), links to the semantic view | Open `ontology/merlion_glossary.md` |
| 4 | 3:30-5:15 | **The risk of AI without meaning** | CoWork, ask **both** agents Q1. *"Same numbers. Now look at the definitions."* The semantic-view-only agent paraphrases Unmet Need and leaves out Expected Family Contribution; the ontology-grounded agent quotes the governed definition, domain by domain. *"One of these goes in a board paper. Only one is the university's."* | Both: 59.8% vs 87.6%. Only "Merlion University Insights" quotes `Merlion University.Financial Aid and Billing.Unmet Need` | Show the expected answers table below |
| 5 | 5:15-6:45 | **Act on it** | "Merlion University Insights", ask Q2 (the CFO question). *"In one question: what it would cost, who is affected, and the definitions it used."* | About SGD 611,100 to close the gap for 102 students; 41 of them did not return; international students are 56% of the cost | Show the expected answers table below |
| 6 | 6:45-7:45 | Close | Back to the dashboard, filters on defaults. *"Same numbers, same definitions, whether you read a dashboard or ask an agent. Defined once, governed in Snowflake, used everywhere, including by the AI."* Offer the next step: a workshop on the university's own top 10 terms. | | |

**Fitting 7 to 9 minutes**
- **7 minutes (tight room):** in beat 2, make only the cohort change (cuts 0:20). In beat 4, show the baseline
  agent's answer pre-run in its tab instead of asking it live (cuts 0:30).
- **8 minutes:** the core path as written, with 15 seconds of slack.
- **9 minutes:** add one optional beat: the Cortex Sense beat below for a CIO-heavy room, or **Admissions and
  Aid** (+0:45) for a CFO or Provost room: read the income-band bar and net fee by citizenship, then ask the
  yield question below.
- **Don't** explore filters beyond the two changes in beat 2, and put them back on the defaults before beat 4.
  The agent answers are about AY2025/26 Computing, so the dashboard has to match them on screen.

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
