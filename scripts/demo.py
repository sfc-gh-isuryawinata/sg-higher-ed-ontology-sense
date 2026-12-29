#!/usr/bin/env python3
"""Deploy or tear down the Merlion University demo.

    python3 scripts/demo.py deploy   -c <connection> [--with-sense] [--reload-data]
    python3 scripts/demo.py teardown -c <connection>
    python3 scripts/demo.py status   -c <connection>

Every step is idempotent, so `deploy` is safe to re-run after a failure or a change:
  1 database, schemas, warehouse        CREATE ... IF NOT EXISTS
  2 synthetic data and analytics views  skipped when the data is already loaded (--reload-data rebuilds it)
  3 semantic view                       CREATE OR REPLACE
  4 Business Ontology                   scripts/ontology.py writes only what's missing, then reads it back
  5 agents                              CREATE OR REPLACE, then attached to CoWork if not already
  6 Native App dashboard                package created once, app upgraded in place
  7 AI/BI dashboard                     uploaded to your Snowsight My Workspace (overwritten)
  8 Cortex Sense workspace + agent      only with --with-sense; build queued only when the scope changes

`teardown` removes everything in reverse order and only touches objects this repo creates.
Standard library only (plus PyYAML for --with-sense); SQL runs through `snow sql -c <connection>`.
"""
import argparse
import os
import pathlib
import sys

import ontology
import sense
from sfexec import Runner

ROOT = pathlib.Path(__file__).resolve().parent.parent
SQL = ROOT / "sql"
EXPECTED_STUDENTS = 7829  # 02_data.sql is reproducible, so this is the same on every deploy
AGENTS = ["DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_BASELINE_AGENT",
          "DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_STUDENT_SUCCESS_AGENT"]
SENSE_AGENT = "DEMO_SG_HIGHER_ED.ANALYTICS.MERLION_SENSE_AGENT"
DASHBOARD = ROOT / "dashboard" / "Merlion_Student_Success.dash"
WORKSPACE_DIR = "snow://workspace/USER$.PUBLIC.DEFAULT$/versions/live/merlion-university/"


def cowork_object(db):
    """The account's CoWork (Snowflake Intelligence) object; CoWork lists only agents attached to it."""
    # One call: each snow sql run is its own session, so RESULT_SCAN must follow SHOW in the same file.
    try:
        names = db.json('SHOW SNOWFLAKE INTELLIGENCES; '
                        'SELECT TO_JSON(ARRAY_AGG("name")) FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))')
    except RuntimeError as err:
        print(f"WARNING: can't list CoWork objects ({err}); add the agents in CoWork admin")
        return None
    return names[0] if names else None


def attached_agents(db, si):
    sql = (f"SHOW AGENTS IN SNOWFLAKE INTELLIGENCE {si}; "
           'SELECT TO_JSON(ARRAY_AGG("database_name" || \'.\' || "schema_name" || \'.\' || "name")) '
           "FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))")
    return set(db.json(sql) or [])


def attach_agents(db, agents):
    si = cowork_object(db)
    if not si:
        print("WARNING: no CoWork object in this account; agents are usable in Snowsight > AI & ML > Agents")
        return
    have = attached_agents(db, si)
    for agent in agents:
        if agent in have:
            print(f"= CoWork {agent.split('.')[-1]}")
            continue
        db.value(f"ALTER SNOWFLAKE INTELLIGENCE {si} ADD AGENT {agent}")
        print(f"+ CoWork {agent.split('.')[-1]}")


def detach_agents(db):
    si = cowork_object(db)
    if not si:
        return
    try:
        have = attached_agents(db, si)
    except RuntimeError as err:
        print(f"WARNING: {err}")
        return
    for agent in AGENTS + [SENSE_AGENT]:
        if agent in have:
            db.value(f"ALTER SNOWFLAKE INTELLIGENCE {si} DROP AGENT {agent}")
            print(f"- CoWork {agent.split('.')[-1]}")


def upload_dashboard(db):
    db.value(f"PUT 'file://{DASHBOARD}' '{WORKSPACE_DIR}' AUTO_COMPRESS = FALSE OVERWRITE = TRUE")
    print(f"+ My Workspace > merlion-university/{DASHBOARD.name}")


def remove_dashboard(db):
    try:
        db.value(f"REMOVE '{WORKSPACE_DIR}{DASHBOARD.name}'")
        print(f"- My Workspace > merlion-university/{DASHBOARD.name}")
    except RuntimeError as err:
        print(f"WARNING: couldn't remove the dashboard file ({err}); delete merlion-university/ in My Workspace")


def _ignore_missing(db, statement):
    try:
        db.value(statement)
    except RuntimeError as err:
        if "does not exist" not in str(err).lower() and "not authorized" not in str(err).lower():
            raise


def data_loaded(db):
    try:
        return db.value("SELECT COUNT(*) FROM DEMO_SG_HIGHER_ED.RAW.STUDENTS") == EXPECTED_STUDENTS
    except RuntimeError:
        return False


def deploy(connection, with_sense=False, reload_data=False):
    os.chdir(ROOT)  # 06_native_app.sql uploads app/ with relative PUT paths
    db = Runner(connection)
    print("==> 1 Database, schemas, warehouse")
    db.file(SQL / "01_setup.sql")
    if reload_data or not data_loaded(db):
        print("==> 2 Synthetic data and analytics views (about a minute)")
        db.file(SQL / "02_data.sql")
        db.file(SQL / "03_analytics.sql")
        if not data_loaded(db):
            raise RuntimeError(f"data load check failed: expected {EXPECTED_STUDENTS} students")
    else:
        print("==> 2 Synthetic data already loaded (use --reload-data to rebuild)")
        db.file(SQL / "03_analytics.sql")
    print("==> 3 Semantic view SV_MERLION_UNIVERSITY")
    db.file(SQL / "04_semantic_view.sql")
    print("==> 4 Business Ontology (Merlion University + 4 subdomains)")
    ontology.apply(ontology.Ontology(connection), ontology.load_specs())
    print("==> 5 Agents (baseline and ontology-grounded), attached to CoWork")
    db.file(SQL / "05_agents.sql")
    attach_agents(db, AGENTS)
    print("==> 6 Native App dashboard")
    db.file(SQL / "06_native_app.sql")
    print("==> 7 AI/BI dashboard")
    upload_dashboard(db)
    if with_sense:
        print("==> 8 Cortex Sense workspace MERLION_UNIVERSITY + Sense agent")
        sense.apply(connection)
        db.file(SQL / "07_sense_agent.sql")
        attach_agents(db, [SENSE_AGENT])
    print("\nDone. Check it with: bash deploy.sh", connection, "--status")


def teardown(connection):
    db = Runner(connection)
    print("==> CoWork agents and AI/BI dashboard")
    detach_agents(db)
    remove_dashboard(db)
    print("==> Cortex Sense workspace")
    try:
        sense.destroy(connection)
    except RuntimeError as err:
        print(f"WARNING: {err}")
    # Before the data, so no ontology link is left pointing at a dropped object.
    print("==> Business Ontology (Merlion University domains only)")
    ontology.destroy(ontology.Ontology(connection))
    print("==> Native App, database, warehouse")
    db.file(SQL / "99_teardown.sql")
    print("Done.")


def status(connection):
    db = Runner(connection)
    try:
        print("students loaded:", db.value("SELECT COUNT(*) FROM DEMO_SG_HIGHER_ED.RAW.STUDENTS"))
    except RuntimeError:
        print("students loaded: database not deployed")
    state = ontology.load_state(ontology.Ontology(connection))
    print(f"ontology: {len(state['domains'])} domains, {len(state['active'])} nodes, "
          f"{len(state['edges'])} edges, {len(state['assets'])} links, {len(state['drafts'])} drafts pending")
    try:
        sense.status(connection)
    except RuntimeError:
        print("cortex sense: not deployed (deploy with --with-sense)")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=["deploy", "teardown", "status"])
    parser.add_argument("-c", "--connection", required=True, help="snow CLI connection name")
    parser.add_argument("--with-sense", action="store_true", help="also create the Cortex Sense workspace (paid build)")
    parser.add_argument("--reload-data", action="store_true", help="rebuild the synthetic data even if it is loaded")
    args = parser.parse_args()
    try:
        if args.action == "deploy":
            deploy(args.connection, args.with_sense, args.reload_data)
        elif args.action == "teardown":
            teardown(args.connection)
        else:
            status(args.connection)
    except RuntimeError as err:
        sys.exit(f"error: {err}")


if __name__ == "__main__":
    main()
