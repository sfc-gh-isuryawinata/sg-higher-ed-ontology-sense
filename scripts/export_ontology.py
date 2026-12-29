#!/usr/bin/env python3
"""Export the live Merlion University ontology to ontology/*.json (one file per domain).

    python3 scripts/export_ontology.py -c <connection>

Use it after changing the ontology in Snowsight, so the repo matches what's deployed.
Relationships go in the file of their source node; a node in another domain is written as
"<domain fqn>.<node>". Standard library only.
"""
import argparse
import json
import pathlib
import re

from sfexec import Runner
from ontology import DOMAINS, SPEC_DIR, lit

REF_TYPES = {"TABLE": "TABLE", "VIEW": "VIEW", "COLUMN": "COLUMN", "SEMANTIC VIEW": "SEMANTIC_VIEW",
             "SEMANTIC_VIEW": "SEMANTIC_VIEW"}
NODE_FIELDS = ("name", "itemKind", "description", "synonyms", "formula", "formulaSource")
REF_FIELDS = ("fqn", "objectName", "dimensionName", "subObjectType", "entityQualifier", "subObjectName")


def slug(text):
    return re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_")


def ref_of(a):
    object_type = (a.get("objectType") or "").upper()
    if a.get("subObjectName"):
        ref_type = "SEMANTIC_VIEW"
    elif a.get("dimensionName"):
        ref_type = "COLUMN"
    else:
        ref_type = REF_TYPES.get(object_type, object_type)
    ref = {"refType": ref_type, **{k: a[k] for k in REF_FIELDS if a.get(k)}}
    if ref_type == "COLUMN":
        ref.pop("objectName", None)
    return ref


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("-c", "--connection", required=True)
    args = parser.parse_args()
    db = Runner(args.connection)

    summary = db.json("SELECT SYSTEM$GET_ONTOLOGY_SUMMARY()")
    ids = {d.get("fqn"): d.get("domainId") for d in summary.get("domains", [])}
    terms, edges, assets = {}, {}, {}
    for fqn, _ in DOMAINS:
        for t in db.json(f"SELECT SYSTEM$GET_ONTOLOGY_TERM_LIST({lit(fqn)})").get("terms", []):
            if t.get("domainFqn") == fqn:
                terms[t["termId"]] = t
        graph = db.json("SELECT SYSTEM$GET_ONTOLOGY_GRAPH("
                        + lit({"domainId": str(ids[fqn]), "includeAssociations": True}) + ")")
        for r in graph.get("relationships", []):
            edges[(r["sourceTermId"], r["targetTermId"], r["relationshipType"])] = r
        for a in graph.get("associations", []):
            assets[a.get("associationId") or json.dumps(a, sort_keys=True)] = a

    def ref_name(term_id, home):
        t = terms[term_id]
        return t["name"] if t["domainFqn"] == home else f"{t['domainFqn']}.{t['name']}"

    for i, (fqn, description) in enumerate(DOMAINS, 1):
        mine = sorted((t for t in terms.values() if t["domainFqn"] == fqn), key=lambda t: t["name"])
        spec = {
            "domain": fqn,
            "description": description,
            "nodes": [{k: t[k] for k in NODE_FIELDS if t.get(k)} for t in mine],
            "relationships": [
                {"source": ref_name(s, fqn), "target": ref_name(g, fqn), "type": typ,
                 **({"label": r["label"]} if r.get("label") else {})}
                for (s, g, typ), r in sorted(edges.items(), key=lambda kv: (terms[kv[0][0]]["name"], terms[kv[0][1]]["name"]))
                if s in terms and g in terms and terms[s]["domainFqn"] == fqn],
            "representations": [
                {"node": terms[a["termId"]]["name"], "role": a["associationRole"], "ref": ref_of(a)}
                for a in sorted(assets.values(), key=lambda a: (terms.get(a["termId"], {}).get("name", ""), a.get("fqn") or ""))
                if a["termId"] in terms and terms[a["termId"]]["domainFqn"] == fqn],
        }
        path = SPEC_DIR / f"{i:02d}_{slug(fqn.split('.')[-1])}.json"
        path.write_text(json.dumps(spec, indent=2, ensure_ascii=False) + "\n")
        print(f"wrote {path.name}: {len(spec['nodes'])} nodes, {len(spec['relationships'])} edges, "
              f"{len(spec['representations'])} links")


if __name__ == "__main__":
    main()
