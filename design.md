# Design: Merlion University (fictional) - Business Ontology + Cortex Sense demo

All data is synthetic. "Merlion University" is fictional. Fee and grant amounts are
illustrative and are not MOE or institutional figures.

- Account: sfseapac (AWS ap-southeast-1, Singapore)
- Database: `DEMO_SG_HIGHER_ED` (schemas `RAW`, `ANALYTICS`)
- Warehouse: `DEMO_SG_HIGHER_ED_WH` (XSMALL, auto-suspend 60)

## Domains and tables

| Domain | Table | Grain | Rows (approx) |
|---|---|---|---|
| Shared | `RAW.FACULTIES` | faculty | 6 |
| Shared | `RAW.PROGRAMMES` | programme | 18 |
| Shared | `RAW.SEMESTERS` | semester (AY2022/23 Sem 1 to AY2026/27 Sem 1) | 9 |
| Admissions and Enrolment | `RAW.APPLICATIONS` | application (offer, acceptance, matriculation) | 24,000 |
| Student Success | `RAW.STUDENTS` | matriculated student (one per enrolled application) | ~8,000 |
| Student Success | `RAW.ADVISORS` | academic advisor | 80 |
| Student Success | `RAW.COURSES` | course | 396 |
| Student Success | `RAW.ENROLLMENTS` | student x course x semester | ~150,000 |
| Financial Aid and Billing | `RAW.FEE_TIERS` | citizenship status | 3 |
| Financial Aid and Billing | `RAW.AID_AWARDS` | student x AY x award type | ~25,000 |
| Financial Aid and Billing | `RAW.BILLING_ACCOUNTS` | student x AY | ~25,000 |
| Graduate Outcomes | `RAW.GRAD_OUTCOMES` | graduate (AY2022/23 intake) | ~1,800 |

`ANALYTICS` holds clean views (`V_STUDENT_FIRST_YEAR`, `V_ADMISSIONS_FUNNEL`,
`V_STUDENT_AID_BY_YEAR`) and a semantic view `SV_MERLION_UNIVERSITY`.

## Planted insights (one story)

1. **Admissions yield:** Polytechnic Diploma applicants to Engineering accept and
   matriculate far less often (yield ~36% vs ~60% elsewhere).
2. **Aid gap:** students whose first-year net fee exceeds expected family
   contribution (Unmet Need > 0) are concentrated in lower household income bands.
3. **Retention:** first-year retention is ~94% without Unmet Need, ~79% with it, and
   drops further for Computing, AY2025/26 intake with Unmet Need (~60%).

## Shared and localized terms

- Enrolled Student (shared by Admissions and Student Success): a matriculated
  student with at least one course enrolment in the semester.
- Citizenship status classification: SC, PR, IS. Drives the fee tier.
- Academic Unit (AU), GPA on a 5.0 scale, honours classification.
