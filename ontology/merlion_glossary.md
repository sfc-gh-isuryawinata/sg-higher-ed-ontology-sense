# Merlion University Business Glossary (fictional, synthetic)

Approved definitions for the Merlion University demo. Merlion University is a fictional
Singapore university; all figures are synthetic and fee amounts are illustrative.

## Domain: Admissions and Enrolment

### Applicant
A person who has submitted an application for undergraduate admission for an intake
academic year. One applicant may hold one application per intake in this dataset.
Represented by `DEMO_SG_HIGHER_ED.ANALYTICS.V_ADMISSIONS_FUNNEL` (one row per application).

### Admission Route
The qualification an applicant applies with. Allowed values: A-Level, Polytechnic
Diploma, International Baccalaureate, International Qualification.
Synonyms: route, entry qualification, "poly" (Polytechnic Diploma), "JC" (A-Level).

### Offer
An application the university has offered a place to (`is_offered = TRUE`).

### Yield Rate
Matriculated applications divided by offered applications, for the same intake cohort.
Formula: `COUNT(is_matriculated) / COUNT(is_offered)`. Acceptances that do not
matriculate do not count toward yield. Synonyms: yield, offer-to-matriculation rate.

### Enrolled Student (shared term)
A matriculated student with at least one course enrolment in the semester being
reported. Used by both Admissions and Enrolment (matriculation counts) and Student
Success (cohort denominators). An accepted offer alone is not an Enrolled Student.
Represented by `DEMO_SG_HIGHER_ED.RAW.STUDENTS` and `DEMO_SG_HIGHER_ED.RAW.ENROLLMENTS`.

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

### Academic Advisor
Faculty member assigned to guide a student. Each student has one advisor from their
own faculty.

## Domain: Financial Aid and Billing

### Tuition Grant
Government tuition subsidy (illustrative amounts) deducted from the gross annual fee.
Amount depends on Citizenship Status. Synonyms: TG, MOE Tuition Grant.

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

### Bursary
Need-based grant for SC and PR students in lower per capita income bands.

## Domain: Graduate Outcomes

### Graduate Employment Rate
Share of graduates employed within six months of graduation, as surveyed in a
Graduate Employment Survey style survey. Synonyms: employment rate, GES employment.

### Median Gross Monthly Salary
Median gross monthly salary in SGD of employed graduates.

## Relationships
- Applicant becomes Enrolled Student (on matriculation).
- Enrolled Student enrols in Course; Course belongs to Programme; Programme belongs to Faculty.
- Enrolled Student is assigned to Academic Advisor.
- Enrolled Student receives Aid Award (Tuition Grant, Bursary, Scholarship, Tuition Fee Loan).
- Unmet Need is a driver of First-Year Retention Rate.
- Enrolled Student becomes Graduate; Graduate has Graduate Employment Rate outcome.
