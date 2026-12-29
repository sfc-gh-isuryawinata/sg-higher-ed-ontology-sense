-- DO NOT RUN THIS FILE ON ITS OWN. It is the last teardown step of `bash deploy.sh <conn> --teardown`,
-- which first removes the Cortex Sense workspace and the Merlion University ontology domains.
-- Dropping the database alone leaves those behind, with ontology links pointing at dropped objects.
DROP APPLICATION IF EXISTS MERLION_INSIGHTS_APP;
DROP APPLICATION PACKAGE IF EXISTS MERLION_INSIGHTS_PKG;
DROP DATABASE IF EXISTS DEMO_SG_HIGHER_ED;     -- tables, views, semantic view, agents, Sense schema
DROP WAREHOUSE IF EXISTS DEMO_SG_HIGHER_ED_WH;
