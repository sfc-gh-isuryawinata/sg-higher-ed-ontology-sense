CREATE APPLICATION ROLE IF NOT EXISTS app_public;
CREATE OR ALTER VERSIONED SCHEMA core;
GRANT USAGE ON SCHEMA core TO APPLICATION ROLE app_public;

CREATE OR REPLACE STREAMLIT core.dashboard
  FROM '/streamlit'
  MAIN_FILE = 'dashboard.py'
  TITLE = 'Merlion University Insights';

GRANT USAGE ON STREAMLIT core.dashboard TO APPLICATION ROLE app_public;
