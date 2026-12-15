"""Compile HILS response categories into implications of hypothetical income tests.
The outcome and the responses designating an adverse observation are specified here.
The arithmetic goes through native FactGraph with the other policy effects.
"""
from pathlib import Path
from collections import defaultdict

domains={'cash':'D','life':'A','food':'B','space':'AB','damp':'C'}
labels={'cash':'Insufficient income','life':'Life satisfaction 0 to 6','food':'Used a food bank','space':'Crowded or severely crowded','damp':'Major dampness or mould'}
def cells():
    return [l.split() for l in Path('study/households.tsv').read_text().splitlines()]

def glossary():
    buckets=defaultdict(list)
    for quint,code,val,low,high in cells():
        d=list(domains)[int(code[3])-1]
        group=d+quint[-1]
        k=group+code[-1]
        yield f'${k} annual0 {val} {low}',f'Table 13 {quint} {code}, thousands. Upper endpoint {high}.'
        buckets[group].append(k)
    def add(keys):return ' '.join(keys)+' +'*(len(keys)-1)
    for d,events in domains.items():
        total=[]
        affected=[]
        for j in range(1,6):
            group=d+str(j)
            col=buckets[group]
            y=[k for k in col if k[-1] in events]
            if len(y)>1:
                yield f':{group}y '+add(y),'Crowded including severe, thousands.'
                y=[group+'y']
            yield f':{group}n '+add(col),'Responding households in band, thousands.'
            total.append(group+'n')
            affected.extend(y)
            yield f':{group}rate {y[0]} {group}n / 100 *','Percent in the band with this outcome.'
        yield f':{d}total '+add(affected),'All affected, thousands, from bands.'
        for j in range(1,5):
            k=d+str(j)
            yield f':{k}reach '+add(affected[:j]),'Affected within income screen, thousands.'
            yield f':{k}miss '+add(affected[j:]),'Affected above screen, thousands.'
            yield f':{k}cover {k}reach {d}total / 100 *','Percent of affected within screen.'
            yield f':{k}inside '+add(total[:j])+f' {k}reach /','Eligible per affected inside screen.'
            yield f':{k}outside '+add(total[j:])+f' {k}miss /','Extra households per additional affected above screen.'
            yield f':{k}relative {k}outside {k}inside /','Affected prevalence inside divided by prevalence outside.'
        yield f':{d}excess {d}2relative 1 -','Excess over equal prevalence at the second cutoff.'
        yield f':{d}majority {d}2cover 50 -','Points above majority capture at the second cutoff.'
    # Non-identification. A food-bank user need not be in the self-reported shortfall count.
    # Upper bound by band; no common denominator needed and overlap zero is feasible.
    terms=[f'cash{i}D food{i}B min' for i in range(1,6)]
    yield ':overlap '+' '.join(terms)+' + + + +','Maximum observed joint reports by band, thousands.'
    yield ':distinct '+' '.join(f'cash{i}D food{i}B max' for i in range(1,6))+' + + + +','Minimum households reporting one or both, thousands.'
    yield ':either cashtotal foodtotal +','Maximum households reporting one or both, thousands.'
