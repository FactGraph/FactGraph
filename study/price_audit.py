"""Check how portable the one-year price result is. No policy votes here."""
from statistics import mean
from math import prod
from pathlib import Path
from collections import defaultdict
import sys
from report import read,root,write,as_table,cite

def forecast(seq):
    # Integrated ordered-path likelihood using the predictive product.
    def fit(xs):
        num=1
        weight=[1,1]
        for x in xs:
            num*=weight[x]/sum(weight)
            weight[x]+=1
        return num,weight[1]/sum(weight)
    flat,p=fit(seq[1:])
    rows=[fit([b for a,b in zip(seq,seq[1:]) if a==v]) for v in [0,1]]
    law=prod(r[0] for r in rows)
    q=rows[seq[-1]][1]
    return [(p*flat+q*law)/(flat+law),p,q,seq[-1],.5]

def main(file):
    nodes,*_=read(file)
    groups=defaultdict(dict)
    cats={'1':'Food','2.2':'Cigarettes and tobacco','4.1':'Rent','4.3':'Property maintenance','4.4':'Rates and related services','4.5':'Household energy','6.2':'Outpatient services','7.2':'Private transport supplies and services','7.3':'Passenger transport services','10.2':'Primary and secondary education','10.3':'Tertiary and post-school education','11.4':'Insurance','13.1':'Interest payments'}
    means=defaultdict(list)
    predictions={}
    for l in (root/'panel.tsv').read_text().splitlines():
        g,c,wt,exp,annual,*ix=l.split()
        ix=list(map(int,ix))
        path='p.'+g+'.'+c+'.'
        groups[g][c]=[float(nodes[path+'cost']),float(annual),float(nodes[path+'incomePoints']),float(nodes[path+'stressDollars']),float(wt)]
        for level in [2,3,4,5]:
            series=[int(b*100>(100+level)*a) for a,b in zip(ix,ix[1:])]
            for t in range(4,10):
                p=forecast(series[:t])
                if level==3 and t==9:
                    assert abs(p[0]-float(nodes[path+'forecast']))<1e-8
                    predictions[g,c]=(p[0],series[t])
                loss=[(x-series[t])**2 for x in p]
                means[level,t].append(loss)
                means[level,'pooled'].append(loss)
                if level==3:means[c,'cat'].append(loss)
    def averages(x):return [mean(col) for col in zip(*means[x])]
    def formatted(row):return [f'{v:.4f}' for v in row]
    scores=['Mixture','One rate','Markov','Repeat last','Coin']
    rows=['# A harder check of the price model','',
          'The first run tested one June. I went back and withheld each June from 2021 through 2026 in turn. For each prediction I fit only the preceding annual changes since 2017, conditioning on the first. I used the same prior throughout. This is a retrospective rolling check. I chose the other cutoffs after seeing 2026. They do not enter the survey choices.','',
          'The data come from the June 2026 '+cite('hlpi0')+' and '+cite('weights0')+'. Each [panel](panel.tsv) row gives group, category, expenditure weight percent, 2024 weekly dollars and group income, then June indexes from 2016 to 2026. I use the released group income column without equivalisation. The household counts and totals differ across groups. Never add them.','',
          '## Mean squared error on crossing 3%','',
          'Lower is better. Each cell averages 169 rows. The fiscal stress in the original model used only three household groups. All groups test the price predictions.','']
    rows+=as_table(['June']+scores,[[str(t+2017)]+formatted(averages((3,t))) for t in range(4,10)])
    rows+=['## All six Junes, by cutoff','']
    rows+=as_table(['Annual increase above']+scores,[[str(v)+'%']+formatted(averages((v,'pooled'))) for v in [2,3,4,5]])
    rows+=['## All six Junes, by category at 3%','']
    rows+=as_table(['Group of goods or services']+scores,[[c+' · '+desc]+formatted(averages((c,'cat'))) for c,desc in cats.items()])
    wins=[c for c in cats if averages((c,'cat'))[0]<averages((c,'cat'))[1]]
    leave=[]
    for omit in cats:
        leave.append(mean(averages((c,'cat'))[0]-averages((c,'cat'))[1] for c in cats if c!=omit))
    rows+=[f'The mixture beats the one-rate comparator in {len(wins)} of 13 categories. Omitting one category at a time, the pooled loss difference (mixture minus one rate) ranges from {min(leave):.5f} to {max(leave):.5f}. Groups overlap, price series share common shocks and the training windows overlap. I do not report an independent-sample significance test.','',
           '## How well did predicted frequencies match 2026?','']
    reliability=[]
    for i in range(5):
        group=[(p,y) for p,y in predictions.values() if i<=5*p<i+1]
        if group:
            reliability.append([f'{20*i} to <{20*(i+1)}%',str(len(group)),f'{mean(p for p,y in group):.3f}',f'{mean(y for p,y in group):.3f}'])
    rows+=as_table(['Prediction band','Rows','Mean forecast','Observed share'],reliability)
    rows+=['## Fixed-basket exposures','',
           'The five-category subtotal uses food, actual rentals, energy, outpatient services and passenger transport. The wider total adds the other eight categories above, keeping decreases. Both columns give annualised NZ dollars from price changes only. The next stress assumes exactly 5% growth on a hit and zero otherwise after updating through 2026. This artificial two-point law does not estimate the distribution of actual growth sizes.','']
    compare=[]
    for g,row in groups.items():
        assert row.keys()==cats.keys()
        subset=sum(row[c][0] for c in ['1','4.1','4.5','6.2','7.3'])
        display=[sum(r[j] for r in row.values()) for j in (4,0,2,3)]
        compare.append([g,f'{display[0]:.1f}%',f'{subset:.2f}',*[f'{x:.2f}' for x in display[1:]]])
    rows+=as_table(['Household group','Weight of 13','Five categories','All 13','Income points','Next stress $'],compare)
    rows+=['The codes disq1 to disq5 run from lower to higher income. The expq codes order expenditure. The post-cutoff correction excludes expq2. The other codes identify all households, beneficiaries, Māori and superannuitants. A basket average can conceal non-payers and households facing extreme costs. The insurance category cannot identify the value of national defence. Interest payments cannot establish how heavily a wealthy family is taxed. I rejected those links as decision criteria.','',
           '[Model and priors](uncertainty.md) · [Cross-policy calculations](connections.md)']
    write('prices.md',rows)
if __name__=='__main__':main(sys.argv[1])
