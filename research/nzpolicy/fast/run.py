"""One request per label. No retries. Usage: run.py <label>"""
from pathlib import Path
import os, sys, json, re, urllib.request, urllib.error
here = Path(__file__).resolve().parent
os.chdir(here)
out = Path('xrun')
PLAN = {'cold': ('prompt-cold.txt', 'none', 1600), 'evidence': ('prompt-evidence.txt', 'none', 1600), 'think': ('prompt-evidence.txt', 'medium', 12000)}
CAP, RESERVE = 5 * 10**10, 6 * 10**9
class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args): return None
def main():
    label = sys.argv[1]
    m = re.fullmatch(r'(cold|evidence|think)([123])', label)
    assert m
    prompt_file, effort, limit = PLAN[m[1]]
    dest = out / (label + '.json')
    if dest.exists() or dest.with_suffix('.request').exists(): raise SystemExit('Recorded ' + label)
    if list(out.glob('*.pending')): raise SystemExit('Uncertain charge')
    used = sum(json.loads(p.read_text())['usage']['cost_in_usd_ticks'] for p in out.glob('*.json'))
    if used + RESERVE > CAP: raise SystemExit('Reserve reached')
    body = dict(model='grok-4.3', input=Path(prompt_file).read_text(), max_output_tokens=limit, store=False, reasoning=dict(effort=effort))
    (out / (label + '.request')).write_text(json.dumps(body, ensure_ascii=False))
    pending = out / (label + '.pending'); pending.touch(exist_ok=False)
    req = urllib.request.Request('https://api.x.ai/v1/responses', data=json.dumps(body).encode(), headers={'Authorization': 'Bearer ' + os.environ['XAI_API_KEY'], 'Content-Type': 'application/json', 'User-Agent': 'PolicyPilot/1'})
    try:
        with urllib.request.build_opener(NoRedirect).open(req, timeout=600) as r: rec = json.load(r)
    except urllib.error.HTTPError as e:
        if e.code in [400, 401, 402, 403, 404, 422, 429]: pending.unlink()
        print('HTTP', e.code, re.sub(r'[a-zA-Z0-9_=-]{20,}', '[omitted]', e.read().decode(errors='replace'))[:320]); sys.exit(1)
    dest.write_text(json.dumps(rec, ensure_ascii=False))
    text = '\n'.join(c['text'] for o in rec['output'] if o['type'] == 'message' for c in o.get('content', []) if c['type'] == 'output_text')
    (out / (label + '.txt')).write_text(text)
    ticks = rec['usage']['cost_in_usd_ticks']
    pending.unlink()
    print(label, rec['model'], rec['status'], len(text), 'USD', ticks / 1e10, 'total', (used + ticks) / 1e10, flush=True)
main()
