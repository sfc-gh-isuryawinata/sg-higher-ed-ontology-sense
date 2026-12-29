#!/usr/bin/env bash
# One-command, idempotent deploy of the Merlion University demo. Safe to re-run.
#
#   bash deploy.sh <connection>                 # data, semantic view, ontology, agents, AI/BI dashboard
#   bash deploy.sh <connection> --with-sense    # also the Cortex Sense workspace (paid build) + Sense agent
#   bash deploy.sh <connection> --reload-data   # rebuild the synthetic data even if it is loaded
#   bash deploy.sh <connection> --status        # what is deployed
#   bash deploy.sh <connection> --teardown      # remove everything this repo creates
#
# <connection> is a Snowflake CLI connection (snow connection list). Needs python3 and snow;
# --with-sense also needs PyYAML (pip install pyyaml) and the SNOWFLAKE.CORTEX_SENSE_BUILDER role.
set -euo pipefail
cd "$(dirname "$0")"

CONN="${1:?usage: bash deploy.sh <connection> [--with-sense] [--reload-data] [--status] [--teardown]}"
shift
ACTION=deploy; EXTRA=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --with-sense|--reload-data) EXTRA+=("$1"); shift ;;
    --status) ACTION=status; shift ;;
    --teardown) ACTION=teardown; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done

command -v snow >/dev/null || { echo "Snowflake CLI (snow) not found" >&2; exit 1; }
if [[ $ACTION == teardown ]]; then
  read -r -p "Remove the Merlion University demo (database, warehouse, app, ontology domains, Sense workspace) from '$CONN'? [y/N] " ok
  [[ $ok == [yY]* ]] || { echo "Cancelled."; exit 0; }
fi
exec python3 scripts/demo.py "$ACTION" -c "$CONN" ${EXTRA[@]+"${EXTRA[@]}"}
