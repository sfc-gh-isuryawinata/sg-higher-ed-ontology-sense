-- Teardown for DEMO_SG_HIGHER_ED. Review before running; drops ONLY demo objects.
DROP APPLICATION IF EXISTS MERLION_INSIGHTS_APP;
DROP APPLICATION PACKAGE IF EXISTS MERLION_INSIGHTS_PKG;
DROP DATABASE IF EXISTS DEMO_SG_HIGHER_ED;     -- tables, views, semantic view, agent
DROP WAREHOUSE IF EXISTS DEMO_SG_HIGHER_ED_WH;
-- The Business Ontology domain and the Cortex Sense workspace created in Snowsight
-- are removed separately (Snowsight > Business Ontology / Cortex Sense).
