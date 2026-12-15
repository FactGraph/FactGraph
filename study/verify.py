"""Independent arithmetic check. Reads cases and public data, never the Rust rule export."""
from collections import Counter,defaultdict
from math import factorial as f, isclose
from statistics import mean
from pathlib import Path
import sys
from prepare import cases

nodes={}
runs=defaultdict(dict)
kinds=Counter()
for l in Path(sys.argv[1]).read_text().splitlines():
    if l.startswith('N\t'):
        _,name,kind,x,parents=l.split('\t')
        assert name not in nodes and all(k in nodes for k in parents.split(',') if k)
        kinds[kind]+=1
        nodes[name]=float(x)
    if l.startswith('D\t'):
        _,s,i,a,*nums=l.split('\t')
        assert int(i) not in runs[s]
        runs[s][int(i)]=(a,*map(float,nums))
assert len(runs)>300 and all(len(r)==30 for r in runs.values())
print(len(nodes),kinds,len(runs),'runs')
def match(a,b):
    assert isclose(a,b,abs_tol=1e-7),(a,b)

def pred(y):
    # Integrate likelihood of a particular ordered sequence under uniform priors.
    def fit(r):
        k=sum(r)
        return (k+1)/(len(r)+2), f(k)*f(len(r)-k)/f(len(r)+1)
    p,L=fit(y[1:])
    rows=[fit([v for u,v in zip(y,y[1:]) if u==k]) for k in (0,1)]
    M=rows[0][1]*rows[1][1]
    return (L*p+M*rows[y[-1]][0])/(L+M)

loss=defaultdict(list)
risk=defaultdict(float)
for l in Path('study/panel.tsv').read_text().splitlines():
    g,c,*v=l.split()
    _,d,income,*ix=map(float,v)
    y=[int(b/a>1.03) for a,b in zip(ix,ix[1:])]
    pre=pred(y[:-1])
    post=pred(y)
    ref='p.'+g+'.'+c+'.'
    match(pre,nodes[ref+'forecast'])
    match(post,nodes[ref+'next'])
    yearly=d*52/ix[-3]
    delta=(ix[-1]-ix[-2])*yearly
    match(delta,nodes[ref+'cost'])
    risk[g,c]=100*(max(0,delta)+post*.05*yearly*ix[-1])/income
    for k,p in {'mixture':pre,'flat':(sum(y[1:-1])+1)/10,'last':y[-2],'coin':.5}.items():
        loss[k].append((p-y[-1])**2)
print('2026 mean squared errors', {k:round(mean(v),5) for k,v in loss.items()})
def grade(score,scale):
    if abs(score)<2:return 'C'
    if abs(score)>=12 and scale=='agree':return 'AE'[score>0]
    return 'BD'[score>0]

for i,(q,scale,cats,h,refs,m,rs) in enumerate(cases()):
    codes=cats.split(',')
    pressure=max(sum(risk[g,k] for k in codes) for g in ['benef','maori','disq1'])
    vals=[list(map(int,r[0].split()[1:])) for r in rs]
    w=[3,3,2+(pressure>=.5),2,2,1]
    labels=[r[0].split()[0][1:] for r in refs]
    inputs,op,x,y,inequality,cut=m[0][1:].split()
    x,y=float(x),float(y)
    z={'pct':lambda:100*(x-y)/y,'ratio':lambda:x/y,'sub':lambda:x-y,'mul':lambda:x*y}[op]()
    assert z>float(cut) if inequality=='>' else z<float(cut)
    for scenario,r in runs.items():
        a,s,radius,p,metric=r[i]
        match(z,metric)
        if scenario=='base':match(p,pressure)
        if scenario.startswith('drop.') or scenario.startswith('without.q') or scenario in ('base','rival','grantProxy','noPrice','quarter','half','now','future'):
            lo=hi=0
            drop=scenario.removeprefix('drop.')
            weights=w.copy()
            if scenario in ('noPrice','drop.hlpi0','drop.weights0'):weights[2]=2
            for j,((u,v,b),reason,weight) in enumerate(zip(vals,rs,weights)):
                keys=reason[0].split()[0]
                names=[labels[ord(c)-97] for c in keys.replace('*','')+(inputs if '*' in keys else '')]
                if drop in names or scenario==f'without.q{i}.bridge{j}' or (j==4 and drop in ['gdp0','budget0']):
                    hi+=2*weight
                    lo-=2*weight
                else:
                    mid=(u+v)/2
                    delta=weight*{'rival':b,'quarter':.75*mid+.25*b,'half':.5*(mid+b),'now':u,'future':v}.get(scenario,mid)
                    lo+=delta
                    hi+=delta
            match(s,(lo+hi)/2)
            match(radius,(hi-lo)/2)
            allowed=cats!='?' or scenario in ('grantProxy','rival')
            answer=grade(lo,scale) if allowed and grade(lo,scale)==grade(hi,scale) else 'X'
            assert answer==a,(q,scenario,answer,a)
    a,s,_,p,_=runs['base'][i]
    print(q,a,s,round(p,2),''.join(runs[v][i][0] for v in 'equal rights outcomes tight priority now future quarter half rival noPrice'.split()))
print('all checks passed')

# Recompute all views, including multi-release drops and noncentral priors.
# This additional pass checks the full reported score, uncertainty radius,
# household pressure and grade, independent of the graph's support mask.
from math import prod
from prepare import links

def integrated(samples,shape):
    # Rising factorials integrate the probability of an ordered path.
    def row(obs):
        yes=sum(obs)
        def rising(start,n):return prod(start+j for j in range(n))
        L=rising(shape,yes)*rising(shape,len(obs)-yes)/rising(2*shape,len(obs))
        return L,(yes+shape)/(len(obs)+2*shape)
    iid,p=row(samples[1:])
    trans=[row([b for a,b in zip(samples,samples[1:]) if a==z]) for z in range(2)]
    mark=trans[0][0]*trans[1][0]
    wt=mark/(iid+mark)
    q=trans[samples[-1]][1]
    return p,q,wt,p+wt*(q-p)

pressure_by_shape=defaultdict(float)
for l in Path('study/panel.tsv').read_text().splitlines():
    g,c,_,weekly,income,*ix=l.split()
    ix=list(map(int,ix))
    y=[int(b*100>103*a) for a,b in zip(ix,ix[1:])]
    k=f'p.{g}.{c}.'
    for shape in (.5,1,2):
        u=integrated(y,shape)[-1]
        delta=float(weekly)*52/ix[-3]
        pressure_by_shape[g,c,shape]=100*delta*(max(ix[-1]-ix[-2],0)+u*.05*ix[-1])/float(income)
        if shape==1:
            a,b,w,z=integrated(y[:-1],shape)
            for name,value in {'flat':a,'markov':b,'stateWeight':w,'forecast':z,'next':u,'inflation':100*(ix[-1]/ix[-2]-1),
                'brierAdvantage':(a-y[-1])**2-(z-y[-1])**2,'incomePoints':100*delta*(ix[-1]-ix[-2])/float(income),
                'stressDollars':delta*u*.05*ix[-1],'fivePointStress':delta*.05*ix[-1]}.items():
                match(nodes[k+name],value)
weights={'equal':[2]*6,'rights':[2,6,2,1,1,1],'outcomes':[6,1,2,2,1,1],
         'tight':[2,2,1,1,5,2],'priority':[2,2,5,2,1,1]}
families={'health':'healthdata0 soda0 smoke0','migration':'mig0 mig2','tuition':'uni0 nzc0','justice':'yso0 yso1','local':'rcap0 localt0'}
for i,(q,scale,cats,h,refs,metric,rs) in enumerate(cases()):
    mapping=dict(zip('abcdef',[info.split()[0][1:] for info,txt in refs]))
    needed=[]
    for j,(xs,*_) in enumerate(rs):
        route=xs.split()[0]
        keys=route.strip('*')+(metric[0][1:].split()[0] if '*' in route else '')
        needed.append({mapping[k] for k in keys}|{f'q{i}.bridge{j}',f'value{j}','transcription'})
        if j==4:needed[j].update(['tradeoffs','budget0','gdp0'])
    for tag,row in runs.items():
        a,total,radius,pressure,_=row[i]
        gone=set()
        if tag.startswith(('drop.','without.')):gone.add(tag.split('.',1)[1])
        if tag.startswith('family.'):gone.update(families[tag[7:]].split())
        shape={'jeffreys':.5,'shrink':2}.get(tag,1)
        exposed=0
        if tag!='noPrice' and not gone.intersection(['hlpi0','weights0','fixedBasket','exchangeableYears']):
            exposed=max(sum(pressure_by_shape[g,c,shape] for c in cats.split(',')) for g in ['benef','disq1','maori'])
        match(pressure,exposed)
        wt=weights.get(tag,[3,3,2,2,2,1]).copy()
        if exposed>=.5:wt[2]+=1
        centre=spread=0
        for j,(xs,*_) in enumerate(rs):
            if not needed[j].isdisjoint(gone):
                spread+=2*wt[j]
                continue
            n,future,bad=map(int,xs.split()[1:])
            core={'now':n,'future':future}.get(tag,(n+future)/2)
            mix={'quarter':.25,'half':.5,'rival':1,f'swap{j}':1}.get(tag,0)
            if tag.startswith('shock.') and q in links[tag[6:]].split():mix=1
            centre+=(core+(bad-core)*mix)*wt[j]
        match(total,centre)
        match(radius,spread)
        endpoints={grade(centre-spread,scale),grade(centre+spread,scale)}
        if cats=='?' and tag not in ('grantProxy','rival'):endpoints={'X'}
        assert a==(endpoints.pop() if len(endpoints)==1 else 'X'),(q,tag)
print('Full check',len(runs)*30,'case views and all 11 derived values per panel row')
