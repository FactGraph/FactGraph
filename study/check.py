"""Independent decision replay, including the effect of each observation edit."""
from collections import defaultdict,Counter
from pathlib import Path
from decimal import Decimal as D
import sys
from compile import records,extra
from check_screen import screen

def calc(xs,env):
    stack=[]
    for x in xs:
        if x=='ln':stack.append(stack.pop().ln())
        elif x=='sqrt':
            stack.append(stack.pop().sqrt())
        elif x in ['+','-','*','/','<','>','min','max']:
            v=stack.pop()
            u=stack.pop()
            if x in ['min','max']:stack.append((min if x=='min' else max)(u,v))
            else:stack.append(D({'+':u.__add__,'-':u.__sub__,'*':u.__mul__,'/':u.__truediv__,'<':u.__lt__,'>':u.__gt__}[x](v)))
        else:stack.append(env[x] if x in env else D(x))
    assert len(stack)==1
    return stack[0]

def derive(i,lines,edit=None,drop=(),changes=None):
    home,_=screen(edit if (edit or '').startswith('obs.annual0.') else None)
    env=home.copy()
    values={}
    env['precision']=D((changes or {}).get('prior.precision','1'))
    values['prior.precision']=env['precision']
    disabled=set(drop)
    if 'prior.precision' in disabled:disabled.add('precision')
    if "annual0" in disabled:disabled.update(home)
    reasons=[]
    for rule,_ in lines:
        k,*args=rule.split()
        key=k[1:]
        if k[0]=='$':
            ref,v,w=args
            name=f'obs.{ref}.{key}'
            env[key]=D((changes or {}).get(name,w if name==edit else v))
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

def vote(reasons,order,mode,s):
    tie='X'
    for tier in order:
        candidates=[k for k in reasons if k and k[1]==tier and k[2] in ('!',mode)]
        sides={k[0] for k in candidates}
        if len(sides)==1:return 'D' if '+' in sides else 'B'
        if sides:
            if s=='defer' or (s!='offset' and all(k[2]!='!' for k in candidates)):return 'X'
            tie='C'
    return tie

def answer(reasons,scale,s):
    order={'standing':'SHCWF','care':'CHSWF','benefit':'WHSCF','fiscal':'FWCHS'}.get(s,'HSCWF')
    if s.startswith('rank.'):order=s[5:]
    mode={'rival':'?','direct':'!'}.get(s,'~')
    a=vote(reasons,order,mode,s)
    protected=any(k and k[1:] in ('H!','S!') and k[0]==('+' if a=='D' else '-') for k in reasons)
    if protected and a in 'BD' and scale=='agree' and all(vote(reasons,o,m,s)==a for o,m in [('SHCWF',mode),('CHSWF',mode),(order,'!'),('SHCWF','!'),('CHSWF','!')]):
        a='A' if a=='B' else 'E'
    return a,','.join(str(i) for i,k in enumerate(reasons) if k and k[2] in ('!',mode))

families=dict(labour='unionmargin0 unionmargin1 deal0 voice0 unionstudy0',defence='defencebudget0 vote26 risk0 rotation2 def0',hils='annual0 empirical0 floor0 singleweight0',payroll='wagee1 wagecut0 employer2 wage0',orders='outreach2 msp0 move0',habitat='minecase0 minecase1 biodiv0',health='healthdata0 soda0 smoke0',climate='cf0 path0',migration='mig0 mig2',tuition='uni0 nzc0',justice='yso0 yso1',cash='cash2 pay5',ban='ban1 tobac1 banmodel0',sf='controlsf0 supplyr0',transport='trip0 free0 nzfare0 bus0 halfprice0',local='rcap0 localt0 capnz1 period0',housing='rehouse0 rehouse1 socialage0 supply0 houses0',agency='staff0 staff1 backlog1 stafftiming0')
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

def inputs():
    probes,bundles={},{}
    for (kind,tag,*args),_ in extra('experiments'):
        if kind=='V':probes[tag]=dict(zip(args[::2],args[1::2],strict=True))
        else:bundles[tag]=args
    return probes,bundles

def revised(file):
    values=defaultdict(dict)
    for line in Path(file).read_text().splitlines():
        if line.startswith('V\t'):
            _,tag,name,x=line.split('\t')
            assert name not in values[tag]
            values[tag][name]=D(x)
    return values

def check(file):
    nodes,counts,runs,edits=read(file)
    print(len(nodes),counts)
    assert len(runs)>300 and all(len(r)==30 for r in runs.values())
    assert len(edits)==counts['datum']
    probes,bundles=inputs()
    more=revised(file)
    assert set(more)==set(probes)
    from itertools import permutations
    assert {'rank.'+''.join(p) for p in permutations('CFHSW')}=={k for k in runs if k.startswith('rank.')}
    original={}
    for line in Path('study/panel.tsv').read_text().splitlines():
        g,c,_,weekly,_,*ix=line.split()
        original[f'p.{g}.{c}.cost']=D(weekly)*52*(D(ix[-1])-D(ix[-2]))/D(ix[-3])
    scenarios={'central':original.copy()}
    for key in list(edits)+list(more):scenarios[key]=original.copy()
    changed=0
    for i,(q,scale,*_),lines in records():
        for s,row in runs.items():
            drop=[]
            edit=None
            variants={}
            key=None
            if s.startswith('edit.'):key=edit=s[5:]
            if s.startswith('probe.'):
                key=s[6:]
                variants=probes[key]
            if s.startswith('bundle.'):drop=bundles[s[7:]]
            if s.startswith('drop.'):drop=[s[5:]]
            if s.startswith('without.'):drop=[s[8:]]
            if s.startswith('family.'):drop=families[s[7:]].split()
            rs,vals=derive(i,lines,edit,drop,variants)
            a=answer(rs,scale,s)
            assert row[i]==a,(q,s,row[i],a)
            if key or s=='central':scenarios[key or s].update(vals)
            if edit:changed+=int(row[i][0]!=runs['central'][i][0])
        print(q,*(runs[k][i][0] for k in 'central direct rival care standing benefit fiscal'.split()),
              'edits',*[s[5:] for s in runs if s.startswith('edit.') and runs[s][i][0]!=runs['central'][i][0]])
    for key,values in scenarios.items():
        values.update(screen(key if key.startswith('obs.annual0.') else None)[1])
        for (name,*terms),_ in extra('joint'):
            values['joint.'+name[1:]]=calc(terms,values)
        if key=='central':
            for k,x in values.items():assert abs(nodes[k]-x)<D('1e-7'),(k,x,nodes[k])
        else:
            got=edits[key] if key in edits else more[key]
            expected={k:v for k,v in values.items() if v!=scenarios['central'][k]}
            assert expected.keys()==got.keys(),(key,set(got)^set(expected))
            for k,x in expected.items():assert abs(got[k]-x)<D('1e-7'),(key,k,x,got[k])
    assert all(runs['probe.'+s][1]==runs['central'][1]==runs['edit.obs.citz0.grants'][1] for s in ['grantOne','grantTwo','grantMinusOne','grantPlusOne'])
    assert runs['edit.obs.cit0.scope'][1]==runs['probe.noApplicants'][1]==('X','')
    for s in ['rentHigh','rentLow']:
        assert {'case20.gap','case28.buffer'}<=set(more[s])
    assert {'case4.potential','case4.parent','case5.outside','case20.residual'}<=set(more['hilsFeb'])
    print('checked',len(runs)*30,'policy results',len(edits),'single edits',changed,'answer changes',len(more),'additional tests')
if __name__=='__main__':check(sys.argv[1])
