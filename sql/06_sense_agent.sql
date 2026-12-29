-- Cortex Sense agent (deploy.sh --with-sense). Needs the Cortex Sense workspace
-- DEMO_SG_HIGHER_ED.SENSE.MERLION_UNIVERSITY (cortex_sense/scope.yaml), managed by the
-- Merlion University ontology domain. CREATE OR REPLACE keeps it in sync with this file.
USE WAREHOUSE DEMO_SG_HIGHER_ED_WH;

CREATE OR REPLACE AGENT DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_SENSE_AGENT
  COMMENT = 'Merlion University (fictional): Cortex Sense workspace + Business Ontology'
  PROFILE = '{"display_name": "Merlion: Cortex Sense + Ontology", "color": "red"}'
  FROM SPECIFICATION
  $$
  models:
    orchestration: auto
  experimental:
    EnableSnowscopeBusinessOntologySearch: true
  instructions:
    orchestration: |
      You answer questions about Merlion University (fictional, synthetic data): admissions and yield,
      enrolled students, first-year retention and persistence, fees, Tuition Grant, unmet need and graduate
      outcomes. Retrieval comes first: before answering any question about data or metrics, call
      merlion_context. It returns the tables, semantic view, example queries and governed context you need.
      For each business term in the question, also search business_ontology by its plain name, one term per
      call, and keep only results in Merlion University domains. Compute each number with the governed
      definition: prefer the semantic view metric bound to it; otherwise write SQL over the tables in context
      and apply the governed formula exactly. Never invent a definition.
    response: |
      Lead with the direct answer and the key numbers. Name the governed definition each number uses
      (domain.node) and the object it came from. Use SGD and AYyyyy/yy. Break down by SC, PR and IS where
      relevant. Say once that the data is synthetic.
  tools:
    - tool_spec:
        type: cortex_sense
        name: merlion_context
        description: Merlion University admissions, students, enrolments, retention, fees, aid, unmet need and graduate outcomes.
    - tool_spec:
        type: snowscope_search
        name: business_ontology
        description: |
          Search this account's Business Ontology for governed business terms, metrics, entities and dimensions.
          Returns per node: domain-qualified name, kind, definition, formula and synonyms. It doesn't return data.
    - tool_spec:
        type: data_to_chart
        name: data_to_chart
  tool_resources:
    merlion_context:
      context_name: DEMO_SG_HIGHER_ED.SENSE.MERLION_UNIVERSITY
      execution_environment:
        type: warehouse
        warehouse: DEMO_SG_HIGHER_ED_WH
    business_ontology:
      corpus: businessOntology
  $$;
