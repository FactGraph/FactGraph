"""Audit graph structure and sensitivity. All counts are deterministic replays."""
from collections import defaultdict, Counter
from decimal import Decimal as D
from pathlib import Path
from itertools import product
import sys
from check import read, revised, inputs, families
from compile import records,extra

def vintage(file):
    seen={}
    for line in Path(file).read_text().splitlines():
        if line.startswith('D\t'):
            _,s,i,a,x,r,p,v=line.split('\t')
            seen[s,int(i)]=(a,D(x),D(r),D(p),D(v))
    return seen

def classes(key,new):
    src,label=key.split('.')[1:]
    if src=='annual0' and label!='rent':return 'Table 13 lower limit'
    if key in ['obs.dent0.visit','obs.phys2.strength','obs.hunger0.attendance','obs.rehouse0.adjusted']:return 'published limit'
    if src=='empirical0' or key=='obs.phys2.width':return 'older release'
    if key in ('obs.singleweight0.childWeight','obs.annual0.rent','obs.staff0.old','obs.reotal0.stock','obs.lang0.stock','obs.reotal0.schools','obs.reotal0.oldSchools','obs.reotal0.then','obs.buyerpolicy1.peak','obs.buyers0.observed','obs.trip0.car','obs.trip0.attributed','obs.bene0.weekly','obs.healthdata0.hungry','obs.carenz1.contact','obs.carenz1.other'):return 'other period or group'
    if key in ('obs.tobac1.share','obs.pay5.offset','obs.test5.early','obs.test5.late','obs.rehouse1.effect','obs.primarysex14.odds','obs.staff0.head','obs.transstudy0.grip','obs.transstudy0.control','obs.transstudy0.oxygen','obs.transstudy0.peer','obs.clinic0.poor','obs.clinic0.rich','obs.capital0.wealth','obs.capital0.middle','obs.food0.prior','obs.socialage0.queue','obs.jobs0.operating','obs.treaty0.acts','obs.case0.review','obs.rehouse0.usual','obs.rehouse0.housed'):return 'boundary'
    if key in ('obs.vote26.vote','obs.vote26.last','obs.stafftiming0.oldTime','obs.stafftiming0.newTime'):return 'boundary'
    if key=='obs.stafftiming0.timely':return 'other period or group'
    if key in ('obs.classroom0.duration','obs.taxbound0.elastic'):return 'scenario range'
    if key in ('obs.rentunder0.notice','obs.rent0.rise','obs.nzsmoke0.start'):return 'boundary'
    if key=='obs.banmodel0.package':return 'simulation limit'
    if new==0:return 'boundary'
    return 'constructed stress'

def inspect(file):
    nodes,kinds,runs,edits=read(file)
    graph=defaultdict(set)
    parents={}
    category={}
    for line in Path(file).read_text().splitlines():
        if line.startswith('N\t'):
            _,k,kind,x,up=line.split('\t')
            category[k]=kind
            parents[k]={p for p in up.split(',') if p}
            for p in parents[k]:
                graph[k].add(p)
                graph[p].add(k)
    def traverse(start,nbrs):
        reached=set()
        stack=list(start)
        while stack:
            k=stack.pop()
            if k not in reached:
                stack.extend(nbrs[k])
                reached.add(k)
        return reached
    seen=set()
    parts=[]
    for key in nodes:
        if key not in seen:
            part=traverse([key],graph)
            seen.update(part)
            parts.append(part)
    print('Components',[(len(p),sorted(p)[:1]) for p in sorted(parts,key=len,reverse=True)[:10]])
    print('Single isolated entries',sorted(k for k in nodes if not graph[k]))
    assert len(parts)==1
    print('Numeric and support nodes',len(nodes),kinds,'edges',sum(map(len,parents.values())))
    for condition in ('all','active'):
        reasons=[]
        for i,_,lines in records():
            n=sum(r[0] in '+-' for r,_ in lines)
            indices=range(n) if condition=='all' else runs['central'][i][1].split(',')
            reasons.extend(f'case{i}.argument{j}' for j in indices if j!='')
        reach=traverse(reasons,parents)
        print(condition,'final reasons and ancestors',len(reach),Counter(sorted(category[k] for k in reach)))
    data={k:D(v) for k,v in ((k,values[k]) for k,values in edits.items())}
    buckets=defaultdict(Counter)
    changed=Counter()
    detail=['edit\tclass\told\tnew\tcalculations_changed\tletter_changes\tbasis_changes']
    for k in sorted(data):
        kind=classes(k,data[k])
        change=edits[k]
        r=runs['edit.'+k]
        votes=[]
        basis=[]
        for i,row,_ in records():
            a,b=runs['central'][i]
            if r[i][0]!=a:
                votes.append(row[0]+a+'>'+r[i][0])
                changed[i]+=1
            if r[i][1]!=b:basis.append(row[0])
        calc=sorted(key for key in change if key!=k)
        buckets[kind].update(tests=1,effects=len(calc),letters=len(votes),paths=len(basis))
        detail.append('\t'.join([k,kind,str(nodes[k]),str(data[k]),','.join(calc) or '-',','.join(votes) or '-',','.join(basis) or '-']))
    Path('study/edits.tsv').write_text('\n'.join(detail)+'\n')
    print('Single-edit changes',sum(changed.values()),'on',len(changed),'questions')
    for key,c in sorted(buckets.items()):print(key,dict(c))
    for group in ['probe','bundle','family','without.principle']:
        print(group)
        for s,row in runs.items():
            if s.startswith(group+'.'):
                changes=[q+row[i][0] for i,(q,*_),_ in records() if row[i][0]!=runs['central'][i][0]]
                basis=[q for i,(q,*_),_ in records() if row[i][1]!=runs['central'][i][1]]
                print(s,*changes,'/ paths',*basis)
    for k in ['defer','offset']:
        print(k,*[q+runs[k][i][0] for i,(q,*_),_ in records() if runs[k][i][0]!=runs['central'][i][0]])
    print('first replay checks')
    first=Path('study/first/replay.tsv')
    assert vintage(file)==vintage(first)
    lines=lambda f:[l for l in Path(f).read_text().splitlines() if l.startswith(('N\t','D\t'))]
    old=[l for l in lines(first) if not l.startswith("N\tcontradicted\t")]
    oldset=set(old)
    assert [l for l in lines(file) if l in oldset]==old
    d=vintage(file)
    def grade(x,agree,lo,hi):
        return 'C' if abs(x)<lo else ('AE' if agree and abs(x)>=hi else 'BD')[int(x>0)]
    rows=['id\tneutral_below\tstrong_from\tscore\tanswer']
    diff=Counter()
    for i,(q,scale,cats,*_),_ in records():
        base,x,r,*_=d['base',i]
        assert not r
        for lo,hi in product([1,2,3,4],[8,10,12,14,16]):
            a=grade(x,scale=='agree',lo,hi) if cats!='?' else 'X'
            if (lo,hi)==(2,12):assert a==base
            rows.append(f'{q}\t{lo}\t{hi}\t{x}\t{a}')
            if a!=base:diff[q]+=1
    Path('study/thresholds.tsv').write_text('\n'.join(rows)+'\n')
    print('20 first-score threshold pairs per question. Number disagreeing with original grade',dict(diff))
    for p in ['jeffreys','shrink','noPrice','equal','rights','outcomes','priority','tight','rival','now','future']:
        print('D',p,*[q+d[p,i][0] for i,(q,*_),_ in records() if d['base',i][0]!=d[p,i][0]])
    print('First to current',*[q+d['base',i][0]+runs['central'][i][0] for i,(q,*_),_ in records() if d['base',i][0]!=runs['central'][i][0]])
    print('Null probes and changes all retained. Letter suffixes give result in that run.')
if __name__=='__main__':inspect(sys.argv[1])
