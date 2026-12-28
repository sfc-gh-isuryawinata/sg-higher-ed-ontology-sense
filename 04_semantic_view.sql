-- Semantic view: governed metrics for Merlion University (fictional)
USE WAREHOUSE DEMO_SG_HIGHER_ED_WH;

CREATE OR REPLACE SEMANTIC VIEW DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY
  TABLES (
    first_year AS DEMO_SG_HIGHER_ED.ANALYTICS.V_STUDENT_FIRST_YEAR PRIMARY KEY (student_id)
      COMMENT = 'Student Success: one row per matriculated (enrolled) student with first-year outcomes',
    funnel AS DEMO_SG_HIGHER_ED.ANALYTICS.V_ADMISSIONS_FUNNEL PRIMARY KEY (application_id)
      COMMENT = 'Admissions and Enrolment: one row per application',
    aid AS DEMO_SG_HIGHER_ED.ANALYTICS.V_STUDENT_AID_BY_YEAR PRIMARY KEY (student_id, ay_start_year)
      COMMENT = 'Financial Aid and Billing: one row per student per academic year',
    grads AS DEMO_SG_HIGHER_ED.ANALYTICS.V_GRAD_OUTCOMES PRIMARY KEY (student_id)
      COMMENT = 'Graduate Outcomes: AY2022/23 intake graduates surveyed six months after graduation'
  )
  RELATIONSHIPS (
    aid_to_student AS aid (student_id) REFERENCES first_year,
    grad_to_student AS grads (student_id) REFERENCES first_year
  )
  FACTS (
    aid.unmet_need_sgd AS unmet_need_sgd COMMENT = 'Unmet Need in SGD; loans do not reduce it',
    aid.net_fee_sgd AS net_fee_sgd COMMENT = 'Fee after Tuition Grant, bursaries and scholarships',
    aid.tuition_grant_sgd AS tuition_grant_sgd,
    aid.loan_sgd AS loan_sgd,
    grads.gross_monthly_salary_sgd AS gross_monthly_salary_sgd
  )
  DIMENSIONS (
    first_year.intake_cohort AS intake_cohort WITH SYNONYMS = ('intake', 'cohort', 'matriculation year') COMMENT = 'e.g. AY2025/26',
    first_year.faculty_name AS faculty_name WITH SYNONYMS = ('faculty', 'school', 'college'),
    first_year.programme_name AS programme_name WITH SYNONYMS = ('programme', 'program', 'major', 'degree'),
    first_year.admission_route AS admission_route WITH SYNONYMS = ('route', 'qualification', 'poly', 'JC', 'A-Level'),
    first_year.citizenship_status AS citizenship_status WITH SYNONYMS = ('residency', 'SC/PR/IS', 'nationality status')
      COMMENT = 'SC = Singapore Citizen, PR = Permanent Resident, IS = International Student',
    first_year.per_capita_income_band AS per_capita_income_band WITH SYNONYMS = ('PCI', 'household income'),
    first_year.residence AS residence WITH SYNONYMS = ('hall', 'hostel'),
    first_year.has_first_year_unmet_need AS has_first_year_unmet_need WITH SYNONYMS = ('financial need', 'aid gap'),
    first_year.is_retained AS is_retained,
    first_year.is_persisted AS is_persisted,
    funnel.funnel_intake_cohort AS funnel.intake_cohort,
    funnel.funnel_faculty_name AS funnel.faculty_name,
    funnel.funnel_admission_route AS funnel.admission_route WITH SYNONYMS = ('poly', 'polytechnic diploma', 'A-Level', 'IB'),
    funnel.funnel_citizenship_status AS funnel.citizenship_status,
    aid.academic_year AS academic_year WITH SYNONYMS = ('AY'),
    grads.honours_classification AS honours_classification WITH SYNONYMS = ('honours', 'degree class')
  )
  METRICS (
    first_year.enrolled_students AS COUNT(first_year.student_id) WITH SYNONYMS = ('headcount', 'number of students'),
    first_year.first_year_retention_rate AS AVG(IFF(first_year.is_retained, 1, 0))
      WITH SYNONYMS = ('retention', 'retention rate', 'year 1 retention')
      COMMENT = 'Share of an intake cohort enrolled in Semester 1 of the following academic year',
    first_year.first_year_persistence_rate AS AVG(IFF(first_year.is_persisted, 1, 0))
      WITH SYNONYMS = ('persistence') COMMENT = 'Share of an intake cohort enrolled in Semester 2 of the intake year',
    first_year.unmet_need_share AS AVG(IFF(first_year.has_first_year_unmet_need, 1, 0))
      COMMENT = 'Share of students with first-year Unmet Need above zero',
    funnel.applications AS COUNT(funnel.application_id),
    funnel.offers AS SUM(IFF(funnel.is_offered, 1, 0)),
    funnel.yield_rate AS SUM(IFF(funnel.is_matriculated, 1, 0)) / NULLIF(SUM(IFF(funnel.is_offered, 1, 0)), 0)
      WITH SYNONYMS = ('yield', 'conversion', 'offer to matriculation') COMMENT = 'Matriculated / offered',
    aid.total_unmet_need_sgd AS SUM(aid.unmet_need_sgd),
    aid.average_net_fee_sgd AS AVG(aid.net_fee_sgd),
    aid.total_tuition_grant_sgd AS SUM(aid.tuition_grant_sgd) WITH SYNONYMS = ('TG', 'MOE Tuition Grant'),
    grads.employment_rate AS AVG(IFF(grads.is_employed_within_6_months, 1, 0))
      WITH SYNONYMS = ('graduate employment rate', 'GES employment') COMMENT = 'Employed within six months of graduation',
    grads.median_gross_monthly_salary_sgd AS MEDIAN(grads.gross_monthly_salary_sgd) WITH SYNONYMS = ('starting salary', 'median salary')
  )
  COMMENT = 'Merlion University (fictional, synthetic data): Student Success, Admissions and Enrolment, Financial Aid and Billing, Graduate Outcomes';
