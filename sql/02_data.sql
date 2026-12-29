-- Merlion University synthetic data. All values are invented; fees and grants are illustrative.
-- Reproducible: every random draw is seeded by HASH(<row key>, <constant>), so each run produces
-- identical rows and the numbers in RUNBOOK.md hold on every deploy. Constant RANDOM seeds are not
-- used: they are not guaranteed to repeat row for row once rows pass through joins or parallel scans.
USE WAREHOUSE DEMO_SG_HIGHER_ED_WH;
USE SCHEMA DEMO_SG_HIGHER_ED.RAW;

-- ---------- Shared dimensions ----------
CREATE OR REPLACE TABLE FACULTIES (faculty_id INT, faculty_name STRING, faculty_code STRING) AS
SELECT * FROM VALUES
  (1, 'Engineering', 'ENG'), (2, 'Computing', 'CS'), (3, 'Business', 'BIZ'),
  (4, 'Arts and Social Sciences', 'FASS'), (5, 'Science', 'SCI'), (6, 'Design and Environment', 'DE');

CREATE OR REPLACE TABLE PROGRAMMES (programme_id INT, programme_name STRING, faculty_id INT, degree STRING) AS
SELECT * FROM VALUES
  (1, 'Mechanical Engineering', 1, 'B.Eng'), (2, 'Electrical Engineering', 1, 'B.Eng'), (3, 'Civil Engineering', 1, 'B.Eng'),
  (4, 'Computer Science', 2, 'B.Comp'), (5, 'Information Systems', 2, 'B.Comp'), (6, 'Data Science and AI', 2, 'B.Comp'),
  (7, 'Business Administration', 3, 'BBA'), (8, 'Accountancy', 3, 'BAcc'), (9, 'Real Estate', 3, 'B.Sc'),
  (10, 'Economics', 4, 'B.Soc.Sci'), (11, 'Psychology', 4, 'B.Soc.Sci'), (12, 'Communications and New Media', 4, 'B.A.'),
  (13, 'Life Sciences', 5, 'B.Sc'), (14, 'Chemistry', 5, 'B.Sc'), (15, 'Mathematics', 5, 'B.Sc'),
  (16, 'Architecture', 6, 'B.A. (Arch)'), (17, 'Industrial Design', 6, 'B.A. (ID)'), (18, 'Landscape Architecture', 6, 'B.A. (Landscape)');

CREATE OR REPLACE TABLE SEMESTERS AS
SELECT SEQ4() + 1 AS semester_id,
       2022 + FLOOR(SEQ4() / 2) AS ay_start_year,
       'AY' || (2022 + FLOOR(SEQ4() / 2)) || '/' || RIGHT(TO_VARCHAR(2023 + FLOOR(SEQ4() / 2)), 2) AS academic_year,
       IFF(MOD(SEQ4(), 2) = 0, 'Semester 1', 'Semester 2') AS semester_name,
       IFF(MOD(SEQ4(), 2) = 0, DATE_FROM_PARTS(2022 + FLOOR(SEQ4() / 2), 8, 1), DATE_FROM_PARTS(2023 + FLOOR(SEQ4() / 2), 1, 8)) AS start_date
FROM TABLE(GENERATOR(ROWCOUNT => 9));

-- ---------- Admissions and Enrolment ----------
CREATE OR REPLACE TABLE APPLICATIONS AS
WITH base AS (
  SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS application_id,
         2022 + UNIFORM(0, 3, HASH(application_id, 101)) AS intake_year,
         UNIFORM(1, 18, HASH(application_id, 102)) AS programme_id,
         UNIFORM(1, 100, HASH(application_id, 103)) AS r_route,
         UNIFORM(1, 100, HASH(application_id, 104)) AS r_cit,
         UNIFORM(1, 100, HASH(application_id, 105)) AS r_offer,
         UNIFORM(1, 100, HASH(application_id, 106)) AS r_accept,
         UNIFORM(1, 100, HASH(application_id, 107)) AS r_matric,
         UNIFORM(0, 120, HASH(application_id, 108)) AS d_offset
  FROM TABLE(GENERATOR(ROWCOUNT => 24000))
), routed AS (
  SELECT *, CASE WHEN r_route <= 50 THEN 'A-Level'
                 WHEN r_route <= 80 THEN 'Polytechnic Diploma'
                 WHEN r_route <= 88 THEN 'International Baccalaureate'
                 ELSE 'International Qualification' END AS admission_route
  FROM base
)
SELECT application_id, intake_year, programme_id, admission_route,
       CASE WHEN admission_route = 'International Qualification' THEN IFF(r_cit <= 85, 'IS', 'PR')
            WHEN r_cit <= 85 THEN 'SC' WHEN r_cit <= 95 THEN 'PR' ELSE 'IS' END AS citizenship_status,
       DATEADD(day, d_offset, DATE_FROM_PARTS(intake_year, 1, 2)) AS application_date,
       r_offer <= 55 AS is_offered,
       r_offer <= 55 AND r_accept <= IFF(admission_route = 'Polytechnic Diploma' AND programme_id <= 3, 38, 63) AS is_accepted,
       r_offer <= 55 AND r_accept <= IFF(admission_route = 'Polytechnic Diploma' AND programme_id <= 3, 38, 63) AND r_matric <= 95 AS is_matriculated
FROM routed;

-- ---------- Student Success ----------
CREATE OR REPLACE TABLE ADVISORS AS
SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS advisor_id,
       MOD(advisor_id - 1, 6) + 1 AS faculty_id,
       'Dr ' || ARRAY_CONSTRUCT('Tan','Lim','Lee','Ng','Ong','Wong','Goh','Chua','Rahman','Kumar','Nair','Fernandez')[UNIFORM(0, 11, HASH(advisor_id, 301))]::STRING
             || ' ' || CHR(65 + UNIFORM(0, 25, HASH(advisor_id, 302))) || '.' AS advisor_name
FROM TABLE(GENERATOR(ROWCOUNT => 80));

CREATE OR REPLACE TABLE COURSES AS
WITH g AS (SELECT SEQ4() AS n FROM TABLE(GENERATOR(ROWCOUNT => 396)))
SELECT g.n + 1 AS course_id,
       p.programme_id,
       f.faculty_code || TO_VARCHAR(1000 + FLOOR(g.n / 18) * 100 + p.programme_id) AS course_code,
       4 AS academic_units
FROM g
JOIN PROGRAMMES p ON p.programme_id = MOD(g.n, 18) + 1
JOIN FACULTIES f ON f.faculty_id = p.faculty_id;

CREATE OR REPLACE TABLE STUDENTS AS
SELECT ROW_NUMBER() OVER (ORDER BY a.application_id) AS student_id,
       a.application_id,
       'A' || RIGHT(TO_VARCHAR(a.intake_year), 2) || LPAD(ROW_NUMBER() OVER (ORDER BY a.application_id), 5, '0') || 'X' AS matric_no,
       ARRAY_CONSTRUCT('Wei Ling','Jun Jie','Hui Min','Zhi Hao','Xin Yi','Kai Wen','Nurul','Muhammad Hafiz','Siti Aisyah','Aisyah','Arjun','Priya',
                       'Kavya','Rahul','Daniel','Sarah','Rachel','Ethan','Chloe','Ryan','Farhan','Divya','Jia Hui','Wen Xuan')[UNIFORM(0, 23, HASH(a.application_id, 201))]::STRING
         || ' ' || ARRAY_CONSTRUCT('Tan','Lim','Lee','Ng','Ong','Wong','Goh','Chua','Chan','Koh','Teo','Ang','Yeo','Tay','Ho','Abdullah',
                       'Rahman','Ismail','Kumar','Nair','Pillai','Singh','De Souza','Fernandez')[UNIFORM(0, 23, HASH(a.application_id, 202))]::STRING AS student_name,
       a.intake_year,
       'AY' || a.intake_year || '/' || RIGHT(TO_VARCHAR(a.intake_year + 1), 2) AS intake_cohort,
       a.programme_id,
       p.faculty_id,
       a.admission_route,
       a.citizenship_status,
       CASE WHEN UNIFORM(1, 100, HASH(a.application_id, 203)) <= 20 THEN 'Below $1,500'
            WHEN UNIFORM(1, 100, HASH(a.application_id, 204)) <= 38 THEN '$1,500 - $2,999'
            WHEN UNIFORM(1, 100, HASH(a.application_id, 205)) <= 60 THEN '$3,000 - $4,999'
            ELSE '$5,000 and above' END AS per_capita_income_band,
       IFF(a.citizenship_status = 'IS', 'Overseas',
           ARRAY_CONSTRUCT('Tampines','Jurong West','Woodlands','Sengkang','Bedok','Punggol','Ang Mo Kio','Yishun',
                           'Bukit Batok','Queenstown','Toa Payoh','Hougang')[UNIFORM(0, 11, HASH(a.application_id, 206))]::STRING) AS home_planning_area,
       ARRAY_CONSTRUCT('Merlion Hall','Orchid Residence','Rain Tree Hall','Bukit Hall','Off-campus','Off-campus')[UNIFORM(0, 5, HASH(a.application_id, 207))]::STRING AS residence,
       p.faculty_id + 6 * UNIFORM(0, 12, HASH(a.application_id, 208)) AS advisor_id,
       ROUND(LEAST(5.0, GREATEST(1.8, NORMAL(3.7, 0.5, HASH(a.application_id, 209)))), 2) AS cumulative_gpa,
       UNIFORM(1, 100, HASH(a.application_id, 210)) AS r_retain,
       UNIFORM(1, 100, HASH(a.application_id, 211)) AS r_leave_after_sem1,
       TRUE AS is_first_year_retained
FROM APPLICATIONS a
JOIN PROGRAMMES p ON p.programme_id = a.programme_id
WHERE a.is_matriculated;

-- ---------- Financial Aid and Billing ----------
CREATE OR REPLACE TABLE FEE_TIERS (citizenship_status STRING, tier_name STRING, gross_annual_fee NUMBER(10,2), tuition_grant_amount NUMBER(10,2)) AS
SELECT * FROM VALUES
  ('SC', 'Singapore Citizen (subsidised)', 38000, 29750),
  ('PR', 'Permanent Resident (subsidised)', 38000, 26450),
  ('IS', 'International Student (subsidised)', 38000, 20450);

-- One row per student per academic year the student could attend (trimmed after retention is set)
CREATE OR REPLACE TABLE AID_AWARDS AS
WITH yrs AS (
  SELECT s.student_id, s.citizenship_status, s.per_capita_income_band, s.intake_year + y.k AS ay_start_year
  FROM STUDENTS s
  CROSS JOIN (SELECT SEQ4() AS k FROM TABLE(GENERATOR(ROWCOUNT => 4))) y
  WHERE s.intake_year + y.k <= 2026
), rolls AS (
  SELECT yrs.*, UNIFORM(1, 100, HASH(student_id, ay_start_year, 401)) AS r_burs, UNIFORM(1, 100, HASH(student_id, ay_start_year, 402)) AS r_schol, UNIFORM(1, 100, HASH(student_id, ay_start_year, 403)) AS r_loan,
         f.gross_annual_fee, f.tuition_grant_amount
  FROM yrs JOIN FEE_TIERS f ON f.citizenship_status = yrs.citizenship_status
), awards AS (
  SELECT student_id, ay_start_year, 'Tuition Grant' AS award_type, tuition_grant_amount AS amount FROM rolls
  UNION ALL
  SELECT student_id, ay_start_year, 'Bursary',
         CASE per_capita_income_band WHEN 'Below $1,500' THEN 6500 ELSE 2500 END
  FROM rolls
  WHERE citizenship_status IN ('SC', 'PR')
    AND ((per_capita_income_band = 'Below $1,500' AND r_burs <= 70) OR (per_capita_income_band = '$1,500 - $2,999' AND r_burs <= 40))
  UNION ALL
  SELECT student_id, ay_start_year, 'Scholarship', gross_annual_fee - tuition_grant_amount FROM rolls WHERE r_schol <= 6
  UNION ALL
  SELECT student_id, ay_start_year, 'Tuition Fee Loan', ROUND((gross_annual_fee - tuition_grant_amount) * 0.5, 0)
  FROM rolls WHERE r_loan <= 20 AND r_schol > 6
)
SELECT ROW_NUMBER() OVER (ORDER BY student_id, ay_start_year, award_type) AS award_id,
       student_id, ay_start_year,
       'AY' || ay_start_year || '/' || RIGHT(TO_VARCHAR(ay_start_year + 1), 2) AS academic_year,
       award_type,
       IFF(award_type = 'Tuition Fee Loan', 'Loan', 'Grant') AS award_category,
       amount::NUMBER(10,2) AS amount_sgd
FROM awards;

CREATE OR REPLACE TABLE BILLING_ACCOUNTS AS
SELECT s.student_id, a.ay_start_year,
       'AY' || a.ay_start_year || '/' || RIGHT(TO_VARCHAR(a.ay_start_year + 1), 2) AS academic_year,
       f.gross_annual_fee AS gross_fee_sgd,
       SUM(IFF(a.award_type = 'Tuition Grant', a.amount_sgd, 0)) AS tuition_grant_sgd,
       SUM(IFF(a.award_type IN ('Bursary', 'Scholarship'), a.amount_sgd, 0)) AS bursary_scholarship_sgd,
       SUM(IFF(a.award_type = 'Tuition Fee Loan', a.amount_sgd, 0)) AS loan_sgd,
       CASE s.per_capita_income_band WHEN 'Below $1,500' THEN 2000 WHEN '$1,500 - $2,999' THEN 6000
                                     WHEN '$3,000 - $4,999' THEN 12000 ELSE 25000 END AS expected_family_contribution_sgd
FROM STUDENTS s
JOIN AID_AWARDS a ON a.student_id = s.student_id
JOIN FEE_TIERS f ON f.citizenship_status = s.citizenship_status
GROUP BY ALL;

-- ---------- Planted insight: unmet need (and Computing AY2025/26) drives first-year attrition ----------
UPDATE STUDENTS s SET is_first_year_retained = s.r_retain <= CASE
    WHEN b.unmet > 0 AND s.faculty_id = 2 AND s.intake_year = 2025 THEN 62
    WHEN b.unmet > 0 THEN 80
    WHEN s.faculty_id = 2 AND s.intake_year = 2025 THEN 91
    ELSE 95 END
FROM (SELECT student_id, ay_start_year,
             GREATEST(0, gross_fee_sgd - tuition_grant_sgd - bursary_scholarship_sgd - expected_family_contribution_sgd) AS unmet
      FROM BILLING_ACCOUNTS) b
WHERE b.student_id = s.student_id AND b.ay_start_year = s.intake_year;

-- Students who left after year 1 have no later aid or billing
DELETE FROM AID_AWARDS a USING STUDENTS s
WHERE a.student_id = s.student_id AND NOT s.is_first_year_retained AND a.ay_start_year > s.intake_year;
DELETE FROM BILLING_ACCOUNTS b USING STUDENTS s
WHERE b.student_id = s.student_id AND NOT s.is_first_year_retained AND b.ay_start_year > s.intake_year;

CREATE OR REPLACE TABLE BILLING_ACCOUNTS AS
SELECT student_id, ay_start_year, academic_year, gross_fee_sgd, tuition_grant_sgd, bursary_scholarship_sgd, loan_sgd,
       gross_fee_sgd - tuition_grant_sgd - bursary_scholarship_sgd AS net_fee_sgd,
       expected_family_contribution_sgd,
       ROUND((gross_fee_sgd - tuition_grant_sgd - bursary_scholarship_sgd) * IFF(UNIFORM(1, 100, HASH(student_id, ay_start_year, 501)) > 85, 0.6, 1.0), 2) AS amount_paid_sgd
FROM BILLING_ACCOUNTS;

-- Enrolments: 5 courses per attended semester. Non-retained students attend Sem 1 only (30%) or Sem 1-2.
CREATE OR REPLACE TABLE ENROLLMENTS AS
WITH slots AS (
  SELECT FLOOR(SEQ4() / 5) AS sem_offset, MOD(SEQ4(), 5) AS slot FROM TABLE(GENERATOR(ROWCOUNT => 40))
)
SELECT ROW_NUMBER() OVER (ORDER BY s.student_id, sem.semester_id, sl.slot) AS enrollment_id,
       s.student_id,
       sem.semester_id,
       s.programme_id + 18 * UNIFORM(0, 21, HASH(s.student_id, sem.semester_id, sl.slot, 601)) AS course_id,
       ARRAY_CONSTRUCT('A+','A','A-','B+','B','B-','C+','C','D+','D','F')[LEAST(10, GREATEST(0, ROUND(NORMAL(3.5, 2, HASH(s.student_id, sem.semester_id, sl.slot, 602)))))::INT]::STRING AS grade
FROM STUDENTS s
JOIN slots sl
  ON sl.sem_offset < CASE WHEN s.is_first_year_retained THEN 8 WHEN s.r_leave_after_sem1 <= 30 THEN 1 ELSE 2 END
JOIN SEMESTERS sem ON sem.semester_id = (s.intake_year - 2022) * 2 + 1 + sl.sem_offset;

-- ---------- Graduate Outcomes (AY2022/23 intake, graduated end of AY2025/26) ----------
CREATE OR REPLACE TABLE GRAD_OUTCOMES AS
SELECT s.student_id,
       2026 AS graduation_year,
       CASE WHEN s.cumulative_gpa >= 4.5 THEN 'Honours (Highest Distinction)'
            WHEN s.cumulative_gpa >= 4.0 THEN 'Honours (Distinction)'
            WHEN s.cumulative_gpa >= 3.5 THEN 'Honours (Merit)'
            WHEN s.cumulative_gpa >= 3.0 THEN 'Honours'
            ELSE 'Pass' END AS honours_classification,
       UNIFORM(1, 100, HASH(s.student_id, 701)) <= CASE s.faculty_id WHEN 2 THEN 93 WHEN 3 THEN 91 WHEN 1 THEN 90 ELSE 84 END AS is_employed_within_6_months,
       ROUND(CASE s.faculty_id WHEN 2 THEN 5800 WHEN 1 THEN 4600 WHEN 3 THEN 4500 WHEN 5 THEN 4000 WHEN 6 THEN 4100 ELSE 3900 END
             + NORMAL(0, 500, HASH(s.student_id, 702)), -1) AS gross_monthly_salary_sgd
FROM STUDENTS s
WHERE s.intake_year = 2022 AND s.is_first_year_retained;

ALTER TABLE STUDENTS DROP COLUMN r_retain, r_leave_after_sem1;
