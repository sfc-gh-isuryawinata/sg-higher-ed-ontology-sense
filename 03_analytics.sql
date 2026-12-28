-- Analytics views: governed shapes the ontology and semantic view point at.
USE WAREHOUSE DEMO_SG_HIGHER_ED_WH;
USE SCHEMA DEMO_SG_HIGHER_ED.ANALYTICS;

-- One row per application with funnel flags
CREATE OR REPLACE VIEW V_ADMISSIONS_FUNNEL COMMENT = 'Admissions funnel: one row per application. Yield Rate = matriculated / offered.' AS
SELECT a.application_id, a.intake_year,
       'AY' || a.intake_year || '/' || RIGHT(TO_VARCHAR(a.intake_year + 1), 2) AS intake_cohort,
       a.admission_route, a.citizenship_status, p.programme_name, f.faculty_name,
       a.is_offered, a.is_accepted, a.is_matriculated
FROM DEMO_SG_HIGHER_ED.RAW.APPLICATIONS a
JOIN DEMO_SG_HIGHER_ED.RAW.PROGRAMMES p ON p.programme_id = a.programme_id
JOIN DEMO_SG_HIGHER_ED.RAW.FACULTIES f ON f.faculty_id = p.faculty_id;

-- One row per student per academic year with aid and Unmet Need (loans excluded from need)
CREATE OR REPLACE VIEW V_STUDENT_AID_BY_YEAR COMMENT = 'Net fee and Unmet Need per student per AY. Unmet Need = max(0, net fee after grants, bursaries and scholarships - expected family contribution). Loans do not reduce Unmet Need.' AS
SELECT b.student_id, b.academic_year, b.ay_start_year, s.citizenship_status, s.per_capita_income_band,
       b.gross_fee_sgd, b.tuition_grant_sgd, b.bursary_scholarship_sgd, b.loan_sgd, b.net_fee_sgd,
       b.expected_family_contribution_sgd,
       GREATEST(0, b.net_fee_sgd - b.expected_family_contribution_sgd) AS unmet_need_sgd,
       b.net_fee_sgd - b.amount_paid_sgd AS outstanding_balance_sgd
FROM DEMO_SG_HIGHER_ED.RAW.BILLING_ACCOUNTS b
JOIN DEMO_SG_HIGHER_ED.RAW.STUDENTS s ON s.student_id = b.student_id;

-- One row per student: first-year outcome, derived from enrolments (the governed definition)
CREATE OR REPLACE VIEW V_STUDENT_FIRST_YEAR COMMENT = 'One row per matriculated student. Retained = enrolled in Semester 1 of the following AY. Persisted = enrolled in Semester 2 of the intake AY.' AS
WITH sem AS (
  SELECT e.student_id, sm.ay_start_year, sm.semester_name
  FROM DEMO_SG_HIGHER_ED.RAW.ENROLLMENTS e
  JOIN DEMO_SG_HIGHER_ED.RAW.SEMESTERS sm ON sm.semester_id = e.semester_id
  GROUP BY ALL
)
SELECT s.student_id, s.matric_no, s.intake_cohort, s.intake_year, s.admission_route, s.citizenship_status,
       s.per_capita_income_band, s.residence, s.home_planning_area,
       p.programme_name, f.faculty_name, ad.advisor_name,
       aid.unmet_need_sgd AS first_year_unmet_need_sgd,
       aid.unmet_need_sgd > 0 AS has_first_year_unmet_need,
       EXISTS (SELECT 1 FROM sem WHERE sem.student_id = s.student_id AND sem.ay_start_year = s.intake_year AND sem.semester_name = 'Semester 2') AS is_persisted,
       EXISTS (SELECT 1 FROM sem WHERE sem.student_id = s.student_id AND sem.ay_start_year = s.intake_year + 1 AND sem.semester_name = 'Semester 1') AS is_retained
FROM DEMO_SG_HIGHER_ED.RAW.STUDENTS s
JOIN DEMO_SG_HIGHER_ED.RAW.PROGRAMMES p ON p.programme_id = s.programme_id
JOIN DEMO_SG_HIGHER_ED.RAW.FACULTIES f ON f.faculty_id = s.faculty_id
JOIN DEMO_SG_HIGHER_ED.RAW.ADVISORS ad ON ad.advisor_id = s.advisor_id
LEFT JOIN V_STUDENT_AID_BY_YEAR aid ON aid.student_id = s.student_id AND aid.ay_start_year = s.intake_year;

CREATE OR REPLACE VIEW V_GRAD_OUTCOMES COMMENT = 'Graduate employment outcomes, AY2022/23 intake, surveyed six months after graduation.' AS
SELECT g.student_id, g.graduation_year, g.honours_classification, f.faculty_name, p.programme_name,
       g.is_employed_within_6_months,
       IFF(g.is_employed_within_6_months, g.gross_monthly_salary_sgd, NULL) AS gross_monthly_salary_sgd
FROM DEMO_SG_HIGHER_ED.RAW.GRAD_OUTCOMES g
JOIN DEMO_SG_HIGHER_ED.RAW.STUDENTS s ON s.student_id = g.student_id
JOIN DEMO_SG_HIGHER_ED.RAW.PROGRAMMES p ON p.programme_id = s.programme_id
JOIN DEMO_SG_HIGHER_ED.RAW.FACULTIES f ON f.faculty_id = s.faculty_id;
