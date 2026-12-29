-- Agents for the Cowork beat. Same model and question, different grounding:
--   MERLION_BASELINE_AGENT         Cortex Analyst on SV_MERLION_UNIVERSITY only ("before")
--   MERLION_STUDENT_SUCCESS_AGENT  the same, plus Business Ontology search for governed definitions ("after")
-- The Cortex Sense agent is in 06_sense_agent.sql (needs the Sense workspace).
-- CREATE OR REPLACE keeps each agent in sync with this file, so re-running is safe.
USE WAREHOUSE DEMO_SG_HIGHER_ED_WH;

CREATE OR REPLACE AGENT DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_BASELINE_AGENT
  COMMENT = 'Merlion University (fictional): semantic view only, no governed definitions. The "before" agent.'
  PROFILE = '{"display_name": "Merlion: Semantic View only"}'
  FROM SPECIFICATION
  $$
  instructions:
    response: >
      Answer concisely for university leadership in Singapore. Use SGD for money and AYyyyy/yy for
      academic years. Remind the user once that the data is synthetic.
    orchestration: >
      Use MerlionAnalyst for every quantitative question.
  tools:
    - tool_spec:
        type: "cortex_analyst_text_to_sql"
        name: "MerlionAnalyst"
        description: "Merlion University admissions, students, retention, financial aid, fees and graduate outcomes."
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

CREATE OR REPLACE AGENT DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_STUDENT_SUCCESS_AGENT
  COMMENT = 'Merlion University (fictional): semantic view numbers, Business Ontology definitions. The "after" agent.'
  PROFILE = '{"display_name": "Merlion University Insights", "color": "red"}'
  FROM SPECIFICATION
  $$
  experimental:
    EnableSnowscopeBusinessOntologySearch: true
  orchestration:
    budget:
      seconds: 90
      tokens: 24000
  instructions:
    response: >
      Answer concisely for university leadership in Singapore. Lead with the answer and the key numbers.
      Use SGD for money and AYyyyy/yy for academic years. For each governed term you used, give its
      domain-qualified name (for example Merlion University.Financial Aid and Billing.Unmet Need) and its
      governed definition in one line, quoted from the ontology, never paraphrased from memory.
      Break down by citizenship status using SC, PR and IS. Say once that the data is synthetic and that a
      link in the data is not proof of cause.
    orchestration: >
      Before answering, search business_ontology for each business term in the question (one term per call,
      plain name, for example "unmet need", "retention", "enrolled student"). Keep only results whose domain is
      Merlion University or starts with "Merlion University."; discard nodes from other demos' domains even if
      the name matches. Use the governed definition you found: it decides which metric and filters are correct
      (retention is First-Year Retention Rate, not persistence; Unmet Need excludes loans and subtracts Expected
      Family Contribution). Then get every number from MerlionAnalyst; never write SQL yourself, so the
      numbers always come from the governed semantic view metrics. For retention questions about unmet need,
      use the first-year unmet need flag (has_first_year_unmet_need), which is Unmet Need in the intake
      academic year. If no governed definition is found, say so instead of inventing one.
    sample_questions:
      - question: "For the AY2025/26 intake, how did unmet need relate to first-year retention in Computing, and how is Retention Rate defined?"
      - question: "What would it cost in SGD to close the first-year Unmet Need gap for the AY2025/26 Computing intake, and how many of those students did we lose after first year?"
      - question: "Which admission route has the lowest yield into Engineering?"
      - question: "What counts as an Enrolled Student, and how many were in the AY2025/26 intake by citizenship status?"
  tools:
    - tool_spec:
        type: "snowscope_search"
        name: "business_ontology"
        description: >
          Search this account's Business Ontology for governed business terms, metrics, entities and dimensions.
          Returns per node: domain-qualified name, kind, definition, formula and synonyms. Query one concept at a
          time by its plain name. It doesn't return data.
    - tool_spec:
        type: "cortex_analyst_text_to_sql"
        name: "MerlionAnalyst"
        description: "Governed metrics for Merlion University: admissions funnel and yield, enrolled students, first-year retention and persistence, Tuition Grant, net fee, unmet need, graduate employment and salary."
    - tool_spec:
        type: "data_to_chart"
        name: "data_to_chart"
        description: "Generates charts from query results"
  tool_resources:
    business_ontology:
      corpus: businessOntology
    MerlionAnalyst:
      semantic_view: "DEMO_SG_HIGHER_ED.ANALYTICS.SV_MERLION_UNIVERSITY"
      execution_environment:
        type: "warehouse"
        warehouse: "DEMO_SG_HIGHER_ED_WH"
  $$;
