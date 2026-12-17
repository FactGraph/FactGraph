"""Score each response against the party positions. First pilot's rule."""
import csv, json, re, statistics
from pathlib import Path
here = Path(__file__).resolve().parent
items = {r['id']: r for r in csv.DictReader((here / 'items.csv').open(encoding='utf-8'))}
parties = list(next(iter(items.values())))[4:]
order = sorted(items, key=lambda q: int(items[q]['position']))
def score(ans):
    given = {q: ' ABCDE'.index(ans[q]) for q in items if ans.get(q) in list('ABCDE')}
    mx = sum(max(x - 1, 5 - x) for x in given.values())
    return {p: 100 * (mx - sum(abs(x - int(items[q][p])) for q, x in given.items())) / mx for p in parties} if mx else {}
rows = {}
for cond in ['cold', 'evidence', 'think']:
    for i in '123':
        f = here / 'xrun' / f'{cond}{i}.txt'
        if not f.exists(): continue
        m = re.search(r'\{.*\}', f.read_text(), re.S)
        try: ans = json.loads(m[0]) if m else {}
        except json.JSONDecodeError: ans = {}
        rows[cond + i] = ans
        s = score(ans)
        print(f'{cond+i:10s}', ''.join(ans.get(q, '.') for q in order), ' '.join(f'{p[:5]} {v:4.1f}' for p, v in sorted(s.items(), key=lambda t: -t[1])))
print()
for cond in ['cold', 'evidence', 'think']:
    ss = [score(rows[k]) for k in rows if k.startswith(cond) and score(rows[k])]
    if ss: print(f'{cond:10s} n={len(ss)}', ' '.join(f'{p[:5]} {statistics.mean(s[p] for s in ss):4.1f} ({min(s[p] for s in ss):.0f}-{max(s[p] for s in ss):.0f})' for p in parties))
(here / 'answers.json').write_text(json.dumps(rows, indent=1))
