#!/usr/bin/env python3
"""Reconcile the Merlion University Business Ontology against ontology/*.json.

    python3 scripts/ontology.py apply   -c <connection>   # create whatever is missing
    python3 scripts/ontology.py destroy -c <connection>   # remove the Merlion University domains

Each JSON file is one domain, keyed by its full name ("Merlion University" or
"Merlion University.Student Success"). Files are applied in name order, so the parent comes
first and is removed last. A node reference without a dot means "this domain"; otherwise the
text before the last dot is the domain ("Merlion University.Enrolled Student").

`apply` is idempotent: it reads the live ontology first and only writes the domains, nodes,
relationships and representations that are missing. Nodes left as drafts by an interrupted run
are approved. Existing nodes are never modified, so after editing a description or formula in
the JSON, run `destroy` then `apply` (or edit in Snowsight and re-export with
scripts/export_ontology.py).

Only domains listed in DOMAINS are touched; other demos' ontologies in the account are left alone.
Standard library only; SQL runs through scripts/sfexec.py (Snowpark session or `snow sql`).
"""
import argparse
import json
import pathlib
import sys

from sfexec import Runner

SPEC_DIR = pathlib.Path(__file__).resolve().parent.parent / "ontology"
PARENT = "Merlion University"
DOMAINS = [
    (PARENT, "Merlion University (fictional Singapore university, synthetic data). Shared terms used across all subdomains."),
    (f"{PARENT}.Admissions and Enrolment", "Applicants, applications, offers and matriculation."),
    (f"{PARENT}.Student Success", "Intake cohorts, first-year outcomes, courses, credit and advising."),
    (f"{PARENT}.Financial Aid and Billing", "Fees, Tuition Grant, aid awards and unmet need."),
    (f"{PARENT}.Graduate Outcomes", "Graduates and their employment and salary outcomes."),
]


class Ontology:
    def __init__(self, connection=None, session=None):
        self.runner = Runner(connection, session)

    def call(self, sql, check=True):
        """Run one statement returning a single SYSTEM$ JSON value; return it parsed."""
        value = self.runner.json(sql)
        if check and value.get("error"):
            raise RuntimeError(value.get("errorMessage", value))
        return value


def lit(value):
    """SQL string literal for a value (JSON objects are serialised once, then escaped once)."""
    if value is None:
        return "NULL"
    if not isinstance(value, str):
        value = json.dumps(value)
    return "'" + value.replace("\\", "\\\\").replace("'", "''") + "'"


def qualify(domain, ref):
    """'Node' -> 'Domain.Node'; 'Other.Domain.Node' stays as is."""
    return ref if "." in ref else f"{domain}.{ref}"


def asset_key(term_id, ref):
    return (str(term_id), (ref.get("fqn") or "").upper(), (ref.get("dimensionName") or "").upper(),
            (ref.get("subObjectName") or "").upper())


def load_specs():
    specs = [json.loads(p.read_text()) for p in sorted(SPEC_DIR.glob("*.json"))]
    known = {fqn for fqn, _ in DOMAINS}
    stray = [s["domain"] for s in specs if s["domain"] not in known]
    if stray:
        raise RuntimeError(f"ontology/*.json names domains not in DOMAINS: {stray}")
    return specs


def load_state(db):
    """Live state of the demo domains: ids by domain fqn, node ids by 'Domain.Node', edges, links."""
    summary = db.call("SELECT SYSTEM$GET_ONTOLOGY_SUMMARY()")
    by_fqn = {d.get("fqn") or d.get("name"): d.get("domainId") for d in summary.get("domains", [])}
    state = {"domains": {}, "active": {}, "drafts": {}, "edges": set(), "assets": set()}
    for fqn, _ in DOMAINS:
        if by_fqn.get(fqn) is None:
            continue
        state["domains"][fqn] = by_fqn[fqn]
        for t in db.call(f"SELECT SYSTEM$GET_ONTOLOGY_TERM_LIST({lit(fqn)})").get("terms", []):
            if t.get("domainFqn") == fqn:
                state["active"][f"{fqn}.{t['name']}"] = t["termId"]
        for t in db.call(f"SELECT SYSTEM$GET_ONTOLOGY_TERM_DRAFTS({lit(fqn)}, '500', '0')").get("terms", []):
            if t.get("draftKind") != "EDIT" and t.get("status") == "DRAFT" and t.get("domainFqn", fqn) == fqn:
                state["drafts"][f"{fqn}.{t['name']}"] = t["termId"]
        # By id: short names repeat across trees (several accounts have more than one "Finance").
        graph = db.call("SELECT SYSTEM$GET_ONTOLOGY_GRAPH("
                        + lit({"domainId": str(by_fqn[fqn]), "includeAssociations": True}) + ")")
        state["edges"] |= {(r["sourceTermId"], r["targetTermId"], r["relationshipType"])
                           for r in graph.get("relationships", [])}
        state["assets"] |= {asset_key(a["termId"], a) for a in graph.get("associations", [])}
    return state


def create_relationship(db, src, tgt, typ, label):
    db.call(f"SELECT SYSTEM$CREATE_ONTOLOGY_RELATIONSHIP({lit(src)}, {lit(tgt)}, {lit(typ)}, "
            f"{lit(label or '')}, 'MANUAL')")


def apply(db, specs):
    state = load_state(db)
    ids = dict(state["active"])
    descriptions = dict(DOMAINS)

    # Domains and nodes, parent first so subdomains have something to nest under.
    for spec in specs:
        name = spec["domain"]
        if name in state["domains"]:
            print(f"= domain {name}")
        else:
            state["domains"][name] = db.call(
                f"SELECT SYSTEM$CREATE_ONTOLOGY_DOMAIN({lit(name)}, "
                f"{lit(spec.get('description') or descriptions[name])})")["domainId"]
            print(f"+ domain {name}")
        to_approve = []
        for node in spec["nodes"]:
            key = f"{name}.{node['name']}"
            if key in state["active"]:
                continue
            if key in state["drafts"]:
                ids[key] = state["drafts"][key]
            else:
                payload = dict(node, domainId=str(state["domains"][name]), sourceType="MANUAL")
                ids[key] = db.call(f"SELECT SYSTEM$DRAFT_ONTOLOGY_TERM({lit(payload)})")["termId"]
            to_approve.append(ids[key])
            print(f"+ node {key}")
        if to_approve:
            result = db.call(f"SELECT SYSTEM$APPROVE_ALL_ONTOLOGY_TERMS({lit(to_approve)}, 'ACTIVE')")
            if result.get("failed"):
                raise RuntimeError(f"node approval failed in {name}: {result}")

    # Relationships and representations, once every node has an id.
    for spec in specs:
        name = spec["domain"]
        for rel in spec["relationships"]:
            src, tgt = qualify(name, rel["source"]), qualify(name, rel["target"])
            typ, label = rel["type"], rel.get("label")
            if (ids[src], ids[tgt], typ) in state["edges"]:
                continue
            create_relationship(db, ids[src], ids[tgt], typ, label)
            state["edges"].add((ids[src], ids[tgt], typ))
            print(f"+ edge {src} -{label or typ}-> {tgt}")
        for rep in spec["representations"]:
            key, ref = f"{name}.{rep['node']}", rep["ref"]
            if asset_key(ids[key], ref) in state["assets"]:
                continue
            db.call(f"SELECT SYSTEM$CREATE_ONTOLOGY_ASSOCIATION({lit(ids[key])}, {lit(ref)}, {lit(rep['role'])}, 'MANUAL')")
            state["assets"].add(asset_key(ids[key], ref))
            print(f"+ link {key} -> {ref['fqn']}" + "".join(
                f".{ref[k]}" for k in ("dimensionName", "subObjectName") if ref.get(k)))

    # Read back: writes are only trusted once they show up in the graph.
    state = load_state(db)
    want_nodes = {f"{s['domain']}.{n['name']}" for s in specs for n in s["nodes"]}
    want_edges = {(state["active"].get(qualify(s["domain"], r["source"])),
                   state["active"].get(qualify(s["domain"], r["target"])), r["type"])
                  for s in specs for r in s["relationships"]}
    want_assets = {asset_key(state["active"].get(f"{s['domain']}.{r['node']}"), r["ref"])
                   for s in specs for r in s["representations"]}
    missing = sorted(want_nodes - set(state["active"]))
    lost_edges, lost_assets = want_edges - state["edges"], want_assets - state["assets"]
    if missing or lost_edges or lost_assets:
        raise RuntimeError(f"read-back mismatch: missing nodes {missing}, "
                           f"{len(lost_edges)} edges and {len(lost_assets)} links not found")
    print(f"ok: {len(specs)} domains, {len(want_nodes)} nodes, {len(want_edges)} edges, {len(want_assets)} links")


REF_FIELDS = ("fqn", "objectName", "dimensionName", "subObjectType", "entityQualifier", "subObjectName")
# GET_ONTOLOGY_TERM_ASSETS reports a display objectType instead of the refType writes need.
OBJECT_TYPE_TO_REF = {"TABLE": "TABLE", "VIEW": "VIEW", "COLUMN": "COLUMN", "SEMANTIC VIEW": "SEMANTIC_VIEW",
                      "CORTEX SEARCH SERVICE": "CORTEX_SEARCH_SERVICE", "DASHBOARD": "DASHBOARD"}


def destroy(db, specs=None):
    state = load_state(db)
    ids = {**state["drafts"], **state["active"]}
    if not state["domains"]:
        print("= no Merlion University domains present")
        return
    # Dependents first: a node with links or edges can't be deleted, nor a domain with nodes.
    # Read them live rather than from the JSON, so links added in Snowsight are removed too.
    for term_id in ids.values():
        assets = db.call(f"SELECT SYSTEM$GET_ONTOLOGY_TERM_ASSETS({lit(term_id)}, '')", check=False)
        for a in assets.get("assets", []):
            ref_type = a.get("refType") or OBJECT_TYPE_TO_REF.get((a.get("objectType") or "").upper())
            if not ref_type or not a.get("fqn"):
                continue  # external or redacted reference: can't be addressed safely
            ref = {"refType": ref_type, **{k: a[k] for k in REF_FIELDS if a.get(k)}}
            db.call(f"SELECT SYSTEM$DELETE_ONTOLOGY_ASSOCIATION({lit(term_id)}, {lit(ref)})", check=False)
    for src, tgt, _ in state["edges"]:
        db.call(f"SELECT SYSTEM$DELETE_ONTOLOGY_RELATIONSHIP({lit(src)}, {lit(tgt)})", check=False)
    # Subdomains before the parent.
    for fqn, _ in reversed(DOMAINS):
        if fqn not in state["domains"]:
            continue
        for key, term_id in ids.items():
            if key.rsplit(".", 1)[0] == fqn:
                db.call(f"SELECT SYSTEM$DELETE_ONTOLOGY_TERM({lit(term_id)})")
                print(f"- node {key}")
        db.call(f"SELECT SYSTEM$DELETE_ONTOLOGY_DOMAIN({lit(str(state['domains'][fqn]))})")
        print(f"- domain {fqn}")


def apply_all(connection=None, session=None):
    apply(Ontology(connection, session), load_specs())


def destroy_all(connection=None, session=None):
    destroy(Ontology(connection, session))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=["apply", "destroy"])
    parser.add_argument("-c", "--connection", required=True, help="snow CLI connection name")
    args = parser.parse_args()
    try:
        (apply_all if args.action == "apply" else destroy_all)(args.connection)
    except RuntimeError as err:
        sys.exit(f"error: {err}")


if __name__ == "__main__":
    main()
