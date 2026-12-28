-- Cowork agent over the semantic view. After the ontology is published in Snowsight,
-- add the Business Ontology and Cortex Sense tools in the agent editor (see RUNBOOK.md).
USE WAREHOUSE DEMO_SG_HIGHER_ED_WH;

CREATE OR REPLACE AGENT DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_STUDENT_SUCCESS_AGENT
  COMMENT = 'Merlion University (fictional) Student Success assistant for the Singapore higher-ed demo'
  PROFILE = '{"display_name": "Merlion University Insights", "color": "red"}'
  FROM SPECIFICATION
  $$
  orchestration:
    budget:
      seconds: 60
      tokens: 16000
  instructions:
    response: >
      Answer concisely for university leadership in Singapore. Use SGD for money and AYyyyy/yy for
      academic years. When you use a governed term (Retention Rate, Persistence Rate, Yield Rate,
      Unmet Need, Enrolled Student), state its definition in one line. Break down by citizenship
      status using SC, PR and IS. Remind the user once that the data is synthetic.
    orchestration: >
      Use MerlionAnalyst for every quantitative question about admissions, students, retention,
      financial aid, fees or graduate outcomes. Retention means first_year_retention_rate, not
      persistence. Unmet Need excludes loans.
    sample_questions:
      - question: "For the AY2025/26 intake, how did unmet need relate to first-year retention in Computing, and how is Retention Rate defined?"
      - question: "Which admission route has the lowest yield into Engineering?"
      - question: "What is first-year retention by citizenship status for AY2025/26?"
  tools:
    - tool_spec:
        type: "cortex_analyst_text_to_sql"
        name: "MerlionAnalyst"
        description: "Governed metrics for Merlion University: admissions funnel and yield, enrolled students, first-year retention and persistence, Tuition Grant, net fee, unmet need, graduate employment and salary."
    - tool_spec:
        type: "data_to_chart"
        name: "data_to_chart"
        description: "Generates charts from query results"
  tool_resources:
    MerlionAnalyst:
      semantic_view: "DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY"
      execution_environment:
        type: "warehouse"
        warehouse: "DEMO_SG_HIGHER_ED_WH"
  $$;
