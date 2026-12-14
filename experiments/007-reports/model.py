"""Exact, self-contained, fictional three-report example.

Run python3 model.py for the complete table. No external inputs or randomness.
The two rows are conditional on arrival before and arrival after. There is
no prior, posterior, legal threshold or action recommendation here.
"""
from fractions import Fraction as F
from itertools import product
from math import prod

SOURCES = ('copy', 'apart', 'clock', 'unknown')
RATES = (80, 60, 90, None)
REPORTS = ('A','B','C')

def distribution(p, source):
    """Distribution of three reports, 1 for before and 0 for after.

    The unit of error is the underlying comparison. One shared result
    is duplicated exactly. Separate judgments are mutually independent
    under EACH hypothesis only in the explicitly independent model.
    """
    if source in ('copy','clock'):
        return {(1,1,1): p, (0,0,0): 1-p}
    if source == 'apart':
        return {b: prod(p if bit else 1-p for bit in b)
                for b in product((0,1), repeat=3)}
    raise ValueError('No joint distribution selected')

def bounds(p):
    """Sharp possible range of P(all three say before) from three marginals."""
    return (max(F(0),3*p-2),p)

def answers(source, accuracy):
    if source not in SOURCES or accuracy not in RATES:
        raise ValueError((source,accuracy))
    if accuracy is None:
        return ('no-rate',None,None,None)
    p=F(accuracy,100)
    if source=='unknown':
        return ('range', bounds(p), bounds(1-p), None)
    a,b=(distribution(q,source)[1,1,1] for q in (p,1-p))
    return ('point',a,b,a/b)

def reversal():
    """Two conditional populations with 60% individual accuracy on each.

    A 1 denotes an answer of "before". On genuinely early arrivals the
    mistakes differ. On late arrivals the same four mistakes are shared.
    """
    early=[(1,1,1)]+[(1,1,0),(1,0,1),(0,1,1)]*2+[(1,0,0),(0,1,0),(0,0,1)]
    late=[(1,1,1)]*4+[(0,0,0)]*6
    return early,late

def check():
    # Construct actual joint tables at BOTH extremes. No independence
    # assumption is needed for the bounds. For the lower end put the
    # expected number of yes votes on the two nearest integers, then
    # split that mass equally among patterns with each count.
    for n in range(101):
        p=F(n,100)
        k=3*p
        lo=int(k)
        low={}
        for count,mass in [(lo,1-(k-lo)),(lo+1,k-lo)]:
            if not mass: continue
            codes=[v for v in product((0,1),repeat=3) if sum(v)==count]
            low.update({code:mass/len(codes) for code in codes})
        for d in (low,distribution(p,'copy'),distribution(p,'clock'),distribution(p,'apart')):
            assert sum(d.values())==1 and min(d.values())>=0
            assert all(sum(m for code,m in d.items() if code[i])==p for i in range(3))
        assert low.get((1,1,1),0)==bounds(p)[0]
        assert distribution(p,'clock')[1,1,1]==bounds(p)[1]
    assert answers('copy',80)==('point',F(4,5),F(1,5),4)
    assert answers('apart',80)==('point',F(64,125),F(1,125),64)
    assert answers('clock',80)==answers('copy',80)
    assert answers('unknown',80)==('range',(F(2,5),F(4,5)),(F(0),F(1,5)),None)
    early,late=reversal()
    for group,truth in ((early,1),(late,0)):
        assert len(group)==10
        assert all(sum(row[i]==truth for row in group)==6 for i in range(3))
    assert F(early.count((1,1,1)),late.count((1,1,1)))==F(1,4)
    assert answers('apart',60)[3]==F(27,8)
    for rate,minimum in ((60,0),(80,2),(90,7)):
        _,a,b,_=answers('unknown',rate)
        assert b[0]==0 and a[-1]>0
        assert a[0]/b[1]==minimum
    assert answers('apart',90)[3]==729
    for source in SOURCES:
        assert answers(source,None)==('no-rate',None,None,None)
    for source,rate in product(SOURCES,RATES[:-1]):
        kind,a,b,r=answers(source,rate)
        if kind=='point':
            assert (a*1000).denominator==(b*1000).denominator==1
            assert r==F(rate,100-rate)**(3 if source=='apart' else 1)

if __name__=='__main__':
    check()
    for source,accuracy in product(SOURCES,RATES):
        print(source,accuracy,*answers(source,accuracy))
