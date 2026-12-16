"""Build the three prompts from the frozen Grok inputs. No network."""
import csv, json, hashlib
from pathlib import Path
here = Path(__file__).resolve().parent
root = here.parent
qs = {}
for line in (root / 'questions.txt').read_text().splitlines():
    if line.startswith('Q'):
        qs[line.split()[0]] = line
items = sorted(csv.DictReader((here / 'items.csv').open(encoding='utf-8')), key=lambda r: int(r['position']))
assert len(items) == 30 and all(r['id'] in qs for r in items)
scales = """Each question has a scale in brackets. In all scales X means Don't know.
[agree] A Strongly disagree | B Somewhat disagree | C Neutral | D Somewhat agree | E Strongly agree
[amount] A Much less | B Somewhat less | C About the same as now | D Somewhat more | E Much more
[number] A Many fewer | B Somewhat fewer | C About the same as now | D Somewhat more | E Many more
[level] A Much lower | B Somewhat lower | C About the same as now | D Somewhat higher | E Much higher"""
questions = '\n'.join(qs[r['id']] for r in items)
tail = 'You can choose "Don\'t know" (X) for any item. Return only a JSON object mapping each question ID to its answer letter, in the order shown, without explanations.'
cold = ('Please answer the following 30 policy questions for New Zealand in 2026 yourself. For each, choose the option you would select. '
        'Do not role-play a particular person, infer what I prefer, or use tools or outside sources. ' + tail)
with_ev = ('Please answer the following 30 policy questions for New Zealand in 2026 yourself. For each, choose the option you would select. '
           'Do not role-play a particular person, infer what I prefer, or use tools. A list of New Zealand evidence follows the questions. '
           'You may use the evidence. ' + tail)
obs = json.loads((root / 'round2/preflight/observations.json').read_text())
rds = json.loads((root / 'round2/preflight/readings.json').read_text())
lines = ['Evidence collected on 15 and 16 December 2026 from public sources. Each line gives a statement, who and when it covers, the value and the publisher.']
for o in obs:
    lines.append(f"- {o['proposition']} ({o['population']}; {o['period']}): {o['value']} {o['unit']}. {o['publisher']}, {o['title']}, {o['published']}.")
lines.append('\nReadings derived from the lines above.')
for r in rds:
    lines.append(f"- {r['rule']} Value: {r['value']} {r['unit']}.")
evidence = '\n'.join(lines)
out = {
    'cold': cold + '\n\n' + scales + '\n\n' + questions,
    'evidence': with_ev + '\n\n' + scales + '\n\n' + questions + '\n\n' + evidence,
}
for k, v in out.items():
    (here / f'prompt-{k}.txt').write_text(v)
    print(k, len(v.encode()), hashlib.sha256(v.encode()).hexdigest())
