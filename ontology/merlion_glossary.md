# Merlion University Business Glossary (fictional, synthetic)

Approved definitions for the Merlion University demo. Merlion University is a fictional
Singapore university; all figures are synthetic and fee amounts are illustrative.

## Domain layout

Parent domain **Merlion University** with four subdomains: Admissions and Enrolment,
Student Success, Financial Aid and Billing, Graduate Outcomes. Shared terms (Enrolled
Student, Citizenship Status, Faculty, Programme, Academic Year) sit on the parent domain;
every other term sits in the subdomain of its section below.

## Domain: Merlion University (shared)

### Faculty
An academic division that groups degree programmes. Six faculties: Engineering, Computing,
Business, Arts and Social Sciences, Science, Design and Environment.
Represented by `DEMO_SG_HIGHER_ED.RAW.FACULTIES`.

### Programme
The undergraduate degree programme a student matriculates into (e.g. Computer Science,
B.Comp). Each Programme belongs to exactly one Faculty. Synonyms: program, major.
Represented by `DEMO_SG_HIGHER_ED.RAW.PROGRAMMES`.

### Academic Year
The August-to-July teaching year, written AYyyyy/yy (e.g. AY2025/26). Semester 1 starts in
August, Semester 2 in January. Synonym: AY. Represented by `DEMO_SG_HIGHER_ED.RAW.SEMESTERS`.

## Domain: Admissions and Enrolment

### Applicant
A person who has submitted an application for undergraduate admission for an intake
academic year. One applicant may hold one application per intake in this dataset.
Represented by `DEMO_SG_HIGHER_ED.ANALYTICS.V_ADMISSIONS_FUNNEL` (one row per application).

### Admission Route
The qualification an applicant applies with. Allowed values: A-Level, Polytechnic
Diploma, International Baccalaureate, International Qualification.
Synonyms: route, entry qualification, "poly" (Polytechnic Diploma), "JC" (A-Level).

### Application
One submission by an Applicant for one intake Academic Year, to one Programme, through one
Admission Route, recording whether it was offered, accepted and matriculated.
Represented by `DEMO_SG_HIGHER_ED.RAW.APPLICATIONS` and `DEMO_SG_HIGHER_ED.ANALYTICS.V_ADMISSIONS_FUNNEL`.

### Offer
Application status: an application the university has offered a place to
(`is_offered = TRUE`). Node kind: dimension (a status, not a measure); the count of
offers is the semantic view metric `offers`.

### Yield Rate
Matriculated applications divided by offered applications, for the same intake cohort.
Formula: `COUNT(is_matriculated) / COUNT(is_offered)`. Acceptances that do not
matriculate do not count toward yield. Synonyms: yield, offer-to-matriculation rate.

### Enrolled Student (shared term)
A matriculated student with at least one course enrolment in the semester being
reported. Used by both Admissions and Enrolment (matriculation counts) and Student
Success (cohort denominators). An accepted offer alone is not an Enrolled Student.
Represented by `DEMO_SG_HIGHER_ED.RAW.STUDENTS` and `DEMO_SG_HIGHER_ED.RAW.ENROLLMENTS`.
The semantic view metric `enrolled_students` represents this term: it counts an intake
cohort's Enrolled Students as of Semester 1 of the intake academic year (every matriculated
student has a Semester 1 enrolment). It is not a headcount for later semesters.

### Citizenship Status
Governed classification for every applicant and student: SC (Singapore Citizen),
PR (Permanent Resident), IS (International Student). Determines the fee tier and the
Tuition Grant amount. Reports must always break down by this classification using these
three codes; "local" means SC and PR together.

## Domain: Student Success

### Intake Cohort
The academic year a student matriculated in, written AYyyyy/yy (e.g. AY2025/26).
Academic years start in August with Semester 1; Semester 2 starts in January.

### First-Year Retention Rate
Share of an intake cohort's Enrolled Students who are Enrolled Students again in
Semester 1 of the following academic year. Synonyms: retention, year-1 retention.
Represented by `DEMO_SG_HIGHER_ED.ANALYTICS.V_STUDENT_FIRST_YEAR.is_retained`.

### First-Year Persistence Rate
Share of an intake cohort's Enrolled Students enrolled in Semester 2 of the intake
academic year. Persistence is not retention: it is measured within the first year.

### Academic Unit (AU)
Unit of course credit. A standard course carries 4 AUs. Synonyms: AU, credit, MC.

### GPA
Cumulative Grade Point Average on a 5.0 scale.

### Honours Classification
Degree class awarded at graduation from cumulative GPA: Honours (Highest Distinction)
4.50 and above; Honours (Distinction) 4.00 to 4.49; Honours (Merit) 3.50 to 3.99;
Honours 3.00 to 3.49; Pass below 3.00.

### Course
A module of 4 Academic Units offered by one Programme; Enrolled Students enrol in courses
each semester. Synonym: module. Represented by `DEMO_SG_HIGHER_ED.RAW.COURSES`.

### Residence
Where a student lives during term: a named residential hall or Off-campus.
Synonyms: hall, hostel. Represented by `DEMO_SG_HIGHER_ED.RAW.STUDENTS.residence`.

### Academic Advisor
Faculty member assigned to guide a student. Each student has one advisor from their
own faculty. Represented by `DEMO_SG_HIGHER_ED.RAW.ADVISORS`.

## Domain: Financial Aid and Billing

### Tuition Grant
A kind of Aid Award: government tuition subsidy (illustrative amounts) deducted from the
gross annual fee. Amount depends on Citizenship Status. Synonyms: TG, MOE Tuition Grant.
Node kind: entity. Represented by the semantic view metric `total_tuition_grant_sgd`.

### Net Fee
Gross annual fee minus Tuition Grant, bursaries and scholarships. Loans do not reduce
the Net Fee.

### Expected Family Contribution
Amount a household is expected to pay per academic year, set by per capita income band.

### Unmet Need
Greater of zero and (Net Fee minus Expected Family Contribution) for an academic year.
Tuition Fee Loans are excluded: a loan defers cost but does not meet need.
Synonyms: aid gap, financial gap. Represented by
`DEMO_SG_HIGHER_ED.ANALYTICS.V_STUDENT_AID_BY_YEAR.unmet_need_sgd`.

### Aid Award
A grant, scholarship or loan given to a student for one Academic Year. Types: Tuition Grant,
Bursary, Scholarship, Tuition Fee Loan. Category: Grant, or Loan for Tuition Fee Loan.
Represented by `DEMO_SG_HIGHER_ED.RAW.AID_AWARDS`.

### Per Capita Income Band
Gross monthly household income divided by the number of household members, grouped into
four bands: Below $1,500; $1,500 - $2,999; $3,000 - $4,999; $5,000 and above. Decides
bursary eligibility and Expected Family Contribution. Synonym: PCI.
Represented by `DEMO_SG_HIGHER_ED.RAW.STUDENTS.per_capita_income_band`.

### Bursary
Need-based grant for SC and PR students in lower per capita income bands.

## Domain: Graduate Outcomes

### Graduate
An Enrolled Student who has been awarded a degree; surveyed for Graduate Outcomes six
months after graduation. In this dataset, the AY2022/23 intake who graduated in 2026.
Represented by `DEMO_SG_HIGHER_ED.ANALYTICS.V_GRAD_OUTCOMES`.

### Graduate Employment Rate
Share of graduates employed within six months of graduation, as surveyed in a
Graduate Employment Survey style survey. Synonyms: employment rate, GES employment.

### Median Gross Monthly Salary
Median gross monthly salary in SGD of employed graduates.

## Relationships
Types use the Business Ontology vocabulary (HAS_PART, IS_A, DERIVES, MEASURES, CLASSIFIES,
SCOPES, RELATED_TO). Unmet Need and retention are associated in the data; that is not a
causal claim, so the edge is RELATED_TO.

| Source | Type | Target | Note |
|---|---|---|---|
| Applicant | RELATED_TO | Application | submits |
| Applicant | RELATED_TO | Enrolled Student | becomes, on matriculation |
| Enrolled Student | RELATED_TO | Course | enrols in |
| Programme | HAS_PART | Course | |
| Faculty | HAS_PART | Programme | |
| Enrolled Student | RELATED_TO | Academic Advisor | is assigned to |
| Enrolled Student | RELATED_TO | Aid Award | receives |
| Enrolled Student | RELATED_TO | Graduate | becomes, on graduation |
| Tuition Grant | IS_A | Aid Award | |
| Bursary | IS_A | Aid Award | |
| Tuition Grant | DERIVES | Net Fee | |
| Bursary | DERIVES | Net Fee | |
| Net Fee | DERIVES | Unmet Need | |
| Expected Family Contribution | DERIVES | Unmet Need | |
| Per Capita Income Band | DERIVES | Expected Family Contribution | |
| Offer | DERIVES | Yield Rate | |
| GPA | DERIVES | Honours Classification | |
| Unmet Need | RELATED_TO | First-Year Retention Rate | associated with lower first-year retention |
| Citizenship Status | CLASSIFIES | Applicant | |
| Citizenship Status | CLASSIFIES | Enrolled Student | |
| Citizenship Status | SCOPES | Tuition Grant | sets the amount |
| Per Capita Income Band | CLASSIFIES | Enrolled Student | |
| Admission Route | CLASSIFIES | Application | |
| Honours Classification | CLASSIFIES | Graduate | |
| Intake Cohort | SCOPES | Yield Rate | |
| Intake Cohort | SCOPES | First-Year Retention Rate | |
| Intake Cohort | SCOPES | First-Year Persistence Rate | |
| First-Year Retention Rate | MEASURES | Enrolled Student | |
| First-Year Persistence Rate | MEASURES | Enrolled Student | |
| Graduate Employment Rate | MEASURES | Graduate | |
| Median Gross Monthly Salary | MEASURES | Graduate | |
