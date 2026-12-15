"""Check the exported proof paths without calling the Rust mask or the policy formulas."""
import sys
from decimal import Decimal as D
from collections import defaultdict
from pathlib import Path
from check import read,revised,inputs,families
from compile import records

def audit(file):
    nodes,_,runs,edits=read(file)
    changes=revised(file)
    _,bundles=inputs()
    parents={}
    kinds={}
    for line in Path(file).read_text().splitlines():
        if not line.startswith('N\t'):continue
        _,name,kind,raw,up=line.split('\t')
        parents[name]=[k for k in up.split(',') if k]
        kinds[name]=kind
    routes={}
    leaves={}
    for k,up in parents.items():
        leaves[k]=set().union(*(leaves[a] for a in up)) if up else {k}
    for i,_,desc in records():
        routes[i]=[]
        for rule,_ in desc:
            if rule[0] not in '+-':continue
            j=len(routes[i])
            k=f'case{i}.argument{j}'
            assert kinds[k]=='argument' and nodes[k]==(1 if rule[0]=='+' else -1)
            assert {k+'.passes',k+'.bridge','principle.'+rule[1]}<=leaves[k]
            numerical=[a for a in parents[k] if kinds[a] in ('effect','datum','screen')]
            assert nodes[k+'.passes']==int(all(nodes[x]>0 for x in numerical))
            routes[i].append((k,rule[2],numerical))
    checked=0
    for tag,row in runs.items():
        disabled=set()
        override={}
        part,_,suffix=tag.partition('.')
        if part in ('without','drop'):disabled.add(suffix)
        if part=='family':disabled.update(families[suffix].split())
        if part=='bundle':disabled.update(bundles[suffix])
        if part=='edit':override=edits[suffix]
        if part=='probe':override=changes[suffix]
        selected={'direct':'!','rival':'?'}.get(tag,'~')
        for i,(a,basis) in row.items():
            active=[]
            for j,(k,mode,tests) in enumerate(routes[i]):
                on=leaves[k].isdisjoint(disabled) and all(override.get(x,nodes[x])>0 for x in tests)
                if on and mode in ('!',selected):active.append(str(j))
                checked+=1
            assert ','.join(active)==basis,(tag,i,basis,active)
    print('Ancestry and numerical prerequisites agree for',checked,'reason and view pairs.')
    return parents

if __name__=='__main__':
    assert __debug__
    audit(sys.argv[1])
