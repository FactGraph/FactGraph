"""Independent decision replay, including the effect of each observation edit."""
from collections import defaultdict,Counter
from pathlib import Path
from decimal import Decimal as D
import sys
from compile import records

def calc(xs,env):
    stack=[]
    for x in xs:
        if x=='sqrt':
            stack.append(stack.pop().sqrt())
        elif x in ['+','-','*','/','<','>','min','max']:
            v=stack.pop()
            u=stack.pop()
            if x in ['min','max']:stack.append((min if x=='min' else max)(u,v))
            else:stack.append(D({'+':u.__add__,'-':u.__sub__,'*':u.__mul__,'/':u.__truediv__,'<':u.__lt__,'>':u.__gt__}[x](v)))
        else:stack.append(env[x] if x in env else D(x))
    assert len(stack)==1
    return stack[0]

def derive(i,lines,edit=None,drop=()):
    env={}
    values={}
    disabled=set(drop)
    reasons=[]
    for rule,_ in lines:
        k,*args=rule.split()
        key=k[1:]
        if k[0]=='$':
            ref,v,w=args
            name=f'obs.{ref}.{key}'
            env[key]=D(w if name==edit else v)
            values[name]=env[key]
            if ref in disabled:disabled.add(key)
        elif k[0]==':':
            env[key]=calc(args,env)
            values[f'case{i}.{key}']=env[key]
            if disabled.intersection(args):disabled.add(key)
        else:
            j=len(reasons)
            absent=(f'case{i}.argument{j}.bridge' in disabled or f'principle.{k[1]}' in disabled)
            reasons.append(None if absent or disabled.intersection(args) or any(env.get(x,1)<=0 for x in args) else k)
    return reasons,values

def vote(reasons,order,mode):
    tie='X'
    for tier in order:
        candidates=[k for k in reasons if k and k[1]==tier and k[2] in ('!',mode)]
        sides={k[0] for k in candidates}
        if len(sides)==1:return 'D' if '+' in sides else 'B'
        if sides:
            if all(k[2]!='!' for k in candidates):return 'X'
            tie='C'
    return tie

def answer(reasons,scale,s):
    order={'standing':'SHCWF','care':'CHSWF','benefit':'WHSCF','fiscal':'FWCHS'}.get(s,'HSCWF')
    mode={'rival':'?','direct':'!'}.get(s,'~')
    a=vote(reasons,order,mode)
    if a in 'BD' and scale=='agree' and all(vote(reasons,o,m)==a for o,m in [('SHCWF',mode),('CHSWF',mode),(order,'!')]):
        a='A' if a=='B' else 'E'
    return a,','.join(str(i) for i,k in enumerate(reasons) if k and k[2] in ('!',mode))

families=dict(health='healthdata0 soda0 smoke0',climate='cf0 path0',migration='mig0 mig2',tuition='uni0 nzc0',justice='yso0 yso1',cash='cash2 pay5',ban='ban1 tobac1 banmodel0',sf='controlsf0 supplyr0',transport='trip0 free0 nzfare0 bus0',local='rcap0 localt0 capnz1')
def read(file):
    nodes={}
    counts=Counter()
    runs=defaultdict(dict)
    edits=defaultdict(dict)
    for line in Path(file).read_text().splitlines():
        tag,*rest=line.split('\t')
        if tag=='N':
            name,kind,v,parents=rest
            assert name not in nodes and all(k in nodes for k in parents.split(',') if k),(name,parents)
            counts[kind]+=1
            nodes[name]=D(v)
        elif tag=='P':
            s,i,a,path=rest
            assert int(i) not in runs[s]
            runs[s][int(i)]=(a,path)
        elif tag=='E':
            k,name,_,v=rest
            edits[k][name]=D(v)
    return nodes,counts,runs,edits

def check(file):
    nodes,counts,runs,edits=read(file)
    print(len(nodes),counts)
    assert len(runs)>300 and all(len(r)==30 for r in runs.values())
    assert len(edits)==counts['datum']
    changed=0
    for i,(q,scale,*_),lines in records():
        _,ref=derive(i,lines)
        for k,x in ref.items():assert abs(nodes[k]-x)<D('1e-7'),(k,x,nodes[k])
        for s,row in runs.items():
            drop=[]
            edit=None
            if s.startswith('edit.'):edit=s[5:]
            if s.startswith('drop.'):drop=[s[5:]]
            if s.startswith('without.'):drop=[s[8:]]
            if s.startswith('family.'):drop=families[s[7:]].split()
            rs,vals=derive(i,lines,edit,drop)
            a=answer(rs,scale,s)
            assert row[i]==a,(q,s,row[i],a)
            if edit:
                for k,x in vals.items():
                    if x!=ref[k]:
                        assert abs(edits[edit][k]-x)<D('1e-7'),(k,x)
                    else:assert k not in edits[edit]
                changed+=int(row[i][0]!=runs['central'][i][0])
        print(q,*(runs[k][i][0] for k in 'central direct rival care standing benefit fiscal'.split()),
              'edits',*[s[5:] for s in runs if s.startswith('edit.') and runs[s][i][0]!=runs['central'][i][0]])
    print('checked',len(runs)*30,'policy results',len(edits),'edits',changed,'answer changes')
if __name__=='__main__':check(sys.argv[1])
