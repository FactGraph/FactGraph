"""Which fields hold, and which items can be scheduled, for a set of usable tokens.

    python3 routes.py [TOKEN_TO_SET_ASIDE]...

A field holds if every token of at least one of its routes is usable.
A field with no standing route is open. Open never means false.
"""
import csv, sys
from pathlib import Path

root = Path(__file__).parents[3] / "inputs" / "2"
tokens = {r["token"] for r in csv.DictReader((root / "sources.csv").open())}
aside = set(sys.argv[1:])
assert aside <= tokens, f"unknown tokens: {sorted(aside - tokens)}"
routes = {}
for r in csv.DictReader((root / "routes.csv").open()):
    routes.setdefault((r["item"], r["field"]), []).append(r["all_tokens_in_this_route"].split())
for item in dict.fromkeys(i for i, _ in routes):
    open_fields = []
    for (i, field), alternatives in routes.items():
        if i != item:
            continue
        standing = [" ".join(a) for a in alternatives if not set(a) & aside]
        print(f"{item:5} {field:9} {'holds on ' + ' or '.join(standing) if standing else 'OPEN'}")
        if not standing:
            open_fields.append(field)
    print(f"{item:5} {'can be scheduled' if not open_fields else 'cannot be scheduled: follow up ' + ', '.join(open_fields)}\n")
