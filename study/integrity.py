"""Fail if a policy loses its trace, a reference breaks locally, or an output is stale."""
from datetime import datetime
from zoneinfo import ZoneInfo
from decimal import Decimal as D
from pathlib import Path
from collections import Counter
import re,hashlib
from report import root,read,refs,records,inputs,revised,families,vintage,names,label

assert __debug__
assert datetime.fromisoformat('2026-11-02T20:53:09.630+00:00').astimezone(ZoneInfo('Pacific/Auckland')).isoformat(timespec='milliseconds')=='2026-11-03T09:53:09.630+13:00'
file=root/'replay.tsv'
nodes,counts,runs,edits=read(file)
probes,bundles=inputs()
v=revised(file)
def val(s,k):
    return v[s].get(k,nodes[k])
def approx(x,y):
    assert abs(x-D(y))<D('0.000001'),(x,y)
# Closed forms independent of the postfix interpreter.
approx(nodes['case5.break'],D('3.46')*(D('89.61')/D('85.05')-1))
approx(nodes['joint.parttime'],'1.437')
approx(val('jobFlat','joint.parttime'),'4.79')
approx(val('jobHigher','joint.parttime'),'4.79')
approx(nodes['case6.late'],707)
approx(val('olderWork','case6.late'),953)
approx(nodes['case12.expansion'],'427.2')
approx(nodes['case25.short'],'529.48072')
approx(nodes['case20.gap'],'132.95')
approx(val('rentLow','case20.gap'),'124.75')
approx(val('rentHigh','case28.buffer'),'267.072')
approx(nodes['home.cash2cover'],D('178.5')/D('247.2')*100)
approx(nodes['home.distinct'],'247.2')
approx(nodes['home.either'],'379.8')
approx(nodes['case5.outside'],'1.4')
approx(val('hilsFeb','case5.outside'),'1.7')
approx(nodes['case27.alone'],'77220')
approx(nodes['case27.later'],'75675.6')
# Study-specific regression checks for the shared exposure and rounding bugs.
assert all(runs[k][1]==('B','0,1,2') for k in ('central','edit.obs.citz0.grants','probe.grantOne'))
assert runs['probe.noApplicants'][1]==runs['edit.obs.houses0.homes'][10]==('X','')
assert runs['probe.waitNarrow'][15][0]==runs['probe.waitOne'][15][0]=='X'
assert runs['probe.waitTwo'][15][0]=='B'
assert runs['probe.survival'][27][0]=='A'
assert runs['probe.fareNearZero'][29][0]=='C'
assert runs['probe.wageTie'][26][0]=='C'
assert {s[6:] for s in runs if s.startswith('probe.')}==set(probes)
assert {s[7:] for s in runs if s.startswith('bundle.')}==set(bundles)
assert {s[7:] for s in runs if s.startswith('family.')}==set(families)
assert {s[5:] for s in runs if s.startswith('edit.')}==set(edits)
assert len([s for s in runs if s.startswith('drop.')])==counts['report']
assert len([s for s in runs if s.startswith('without.case')])==counts['argument']
assert len(vintage(file))==9840
for group,keys in bundles.items():
    assert all(k in nodes and k.endswith('.bridge') for k in keys),group
for name,keys in families.items():assert all(k in nodes for k in keys.split())
assert len(refs)==len((root/'sources.tsv').read_text().splitlines())
assert set(re.findall(r'^### \[([a-z0-9]+)\]',(root/'references.md').read_text(),re.M))==set(refs)
assert all(url.startswith('https://') and not any(x.isspace() for x in url) for url,title in refs.values())
literal=[]
if Path("study-input/questions.txt").is_file():
    questionnaire=Path('study-input/questions.txt').read_text()
    literal=[line.split('] ',1)[1] for line in questionnaire.splitlines() if line.startswith('Q')]
    for scale,words in names.items():
        legend=next(s for s in questionnaire.splitlines() if s.startswith(f'[{scale}] '))
        assert legend.split('] ',1)[1]==' | '.join(f'{k} {w}' for k,w in zip('ABCDE',words.split('|'),strict=True))
    assert "X means "+label("X","agree")+"." in questionnaire
    assert len(literal)==30
assert len(runs)==706 and len(nodes)==4234 and counts['argument']==121
assert len((root/'subsets.tsv').read_text().splitlines())==2461
assert len((root/'negative-tests.txt').read_text().splitlines())==4
assert len((root/'rust-tests.txt').read_text().splitlines())==16
assert sum(int(n) for n in re.findall(r'ok\. (\d+) passed; 0 failed',(root/'rust-tests.txt').read_text()))==68
assert runs['family.hils'][4]==('D','1,2')
approx(edits['obs.singleweight0.childWeight']['case4.parent'],D('55143')/52)
answers=(root/'answers.tsv').read_text().splitlines()[1:]
assert len(answers)==len(list((root/'traces').glob('*.md')))==30
for i,(q,scale,*_),lines in records():
    a,path=runs['central'][i]
    key,layout,choice,word,used=answers[i].split('\t')
    assert (q,scale,a,path,label(a,scale))==(key,layout,choice,used,word)
    trace=(root/'traces'/f'{q}.md').read_text()
    for text in ['Strongest objection','What would change my mind','Attempts to overturn','Evidence from the first replay',f'**{choice} · {word}**']:assert text in trace
    for k,desc in lines:
        if k.startswith('$'):assert refs[k.split()[1]][0] in trace
for path in root.rglob('*.md'):
    data=path.read_text()
    assert all(q not in data for q in literal),path
    for link in re.findall(r'\]\(([^)]+)\)',data):
        if link.startswith(('https:','<https:','#')):continue
        dest=path.parent/link.split('#')[0]
        assert dest.is_file(),(path,link)
print('Integrity checks pass for chronology, 30 local traces, numerical regressions and all registered links to local files.')
