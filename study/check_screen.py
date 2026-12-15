"""Recalculate Table 13 screens by grouping columns, without using their rule strings."""
from decimal import Decimal as D
from functools import lru_cache
from households import cells

@lru_cache(None)
def screen(edit=None):
    raw={}
    v={}
    for q,k,n,lo,_ in cells():
        key=('cash','life','food','space','damp')[int(k[3])-1]+q[-1]+k[-1]
        name='obs.annual0.'+key
        v[key]=raw[name]=D(lo if edit==name else n)
    for label,target in [('cash','D'),('food','B'),('space','AB'),('life','A'),('damp','C')]:
        cases=[]
        base=[]
        for j in range(1,6):
            a=label+str(j)
            row={k[-1]:x for k,x in v.items() if k.startswith(a) and k[-1].isupper()}
            count=sum(row[c] for c in target)
            total=sum(row.values())
            cases.append(count)
            base.append(total)
            v[a+'n']=total
            if label=='space':v[a+'y']=count
            v[a+'rate']=100*count/total
        v[label+'total']=sum(cases)
        for j in range(1,5):
            a=label+str(j)
            inside=sum(cases[:j])
            outside=sum(cases)-inside
            v[a+'reach']=inside
            v[a+'miss']=outside
            v[a+'cover']=100*inside/sum(cases)
            v[a+'inside']=sum(base[:j])/inside
            v[a+'outside']=sum(base[j:])/outside
            v[a+'relative']=inside*sum(base[j:])/(outside*sum(base[:j]))
        v[label+'excess']=v[label+'2relative']-1
        v[label+'majority']=v[label+'2cover']-50
    v['overlap']=sum(min(v[f'food{i}B'],v[f'cash{i}D']) for i in range(1,6))
    v['either']=v['cashtotal']+v['foodtotal']
    v['distinct']=v['either']-v['overlap']
    return v,{**raw,**{'home.'+k:x for k,x in v.items() if 'obs.annual0.'+k not in raw}}
if __name__=='__main__':
    v,_=screen()
    for d in ['cash','food','space','damp','life']:
        print(d,*[round(v[d+k],2) for k in ['1rate','2rate','3rate','4rate','5rate','2cover','2miss','2inside','2outside','2relative']])
    print(v['distinct'],v['either'])
