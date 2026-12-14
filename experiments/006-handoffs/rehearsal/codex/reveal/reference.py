"""Check the finite answers directly from the original case files."""
import csv
import itertools
import pathlib
import sys
from datetime import date, timedelta
from fractions import Fraction as F
root = pathlib.Path(sys.argv[1])
def rows(i, leaf):
    with (root / str(i) / leaf).open() as f:
        return list(csv.DictReader(f))
items = rows(1, 'cues.csv')
power = {r["stage"] for r in rows(1, "power.csv") if r["signed_by"]}
offsets = {stage: max((abs(F(r["offset"])) * {"ms": 1, "s": 1000}[r["unit"]], r["take"])
                      for r in items if r["stage"] == stage) for stage in power}
assert offsets == {'Harbour': (9, 'K13'), 'Hill': (5, 'K22')}
assert [{s for s in power if offsets[s][0] <= lim} for lim in [12,5]] == [power, {'Hill'}]
print(offsets)
tokens = {r['token'] for r in rows(2,'sources.csv')}
routes = rows(2,'routes.csv')
pairs = set(itertools.product(('Oak', 'Bay', 'Pine'),('location','year','scan')))
def missing(withdrawn):
    return pairs - {(r['item'],r['field']) for r in routes
           if set(r['all_tokens_in_this_route'].split()) <= tokens-withdrawn}
assert not missing(set())
assert missing({'Q'}) == {('Oak','year'), ('Bay','location')}
print(sorted(missing({'Q'})))
days = {r["day"]:int(r["late"]) for r in rows(3,'outcomes.csv')}
sub = rows(3,"forecasts.csv")
def compare(clock):
    out={}
    for person in "AB":
        errors, ids = [], []
        for day, y in sorted(days.items()):
            end = str(date.fromisoformat(day)-timedelta(1)) + "T18:00Z"
            predictions = [r for r in sub if r["by"] == person and r["day"] == day and
                           (clock=="written" or r[clock] <= end)]
            winner = sorted(predictions,key=lambda r:r[clock])[-1]
            ids.append(int(winner["row"]))
            errors.append((F(winner["p"])-y)**2)
        out[person] = (ids,sum(errors)/len(errors))
    return out
written, public = map(compare, ["written", "public"])
print(written, public)
assert written == {"A": ([1,5,8], F(49,600)), "B": ([3,6,10], F(87,400))}
assert public == {"A": ([1,5,7], F(353,1200)), "B": ([2,6,9], F(57,200))}
assert written['A'][1] < written['B'][1] and public['B'][1] < public['A'][1]
