"""Run from the checkout. No private input other than the cached public files."""
import csv, hashlib, pathlib, subprocess, sys
from collections import Counter

cache = pathlib.Path("study-input")
base = 'https://www.stats.govt.nz/assets/Uploads/'
hlpi = base+'Household-living-costs-price-indexes/Household-living-costs-price-indexes-June-2026-quarter/Download-data/household-living-costs-price-indexes-june-2026-quarter-'
age = base+'International-migration/International-migration-August-2026/Download-data/international-migration-august-2026-estimated-migration-by-age-and-sex.csv'

def read(key):
    url = local if key=='local' else age if key=='age' else hlpi+key+'.csv'
    path = cache/(key+'.csv')
    if not path.exists():
        subprocess.run(['curl','-fLsS',url,'-o',path],check=True)
    out = list(csv.DictReader(path.open(encoding='utf-8-sig')))
    print(url,len(out),hashlib.sha256(path.read_bytes()).hexdigest())
    return out

# A current-vintage backtest. Use households' own basket, never pool overlapping groups.
facts = {r['hlpi']: r for r in read('group-facts') if r['year']=='2024'}
cats='1 2.2 4.1 4.3 4.4 4.5 6.2 7.2 7.3 10.2 10.3 11.4 13.1'.split()
def keep(r):
    k=r['nzhec']
    return k in cats and r['level']==('group' if k=='1' else 'subgroup')

weights={(r['hlpi'],r['nzhec']):r for r in read('expenditure-weights-corrected')
         if r['year']=='2024' and keep(r)}
prices={}
for r in read('time-series-indexes'):
    if keep(r) and r['quarter'].endswith('Q2'):
        k=r['hlpi'],r['nzhec'],int(r['quarter'][:4])
        assert k not in prices
        prices[k]=r['index']

assert len(facts)==14
with open('study/panel.tsv','w') as out:
    for g,f in sorted(facts.items()):
        if g == 'expq2':  # Dec 4 correction after cutoff
            continue
        for c in cats:
            w=weights[g,c]
            vals=[prices[g,c,y] for y in range(2016,2027)]
            if 'NA' in vals:
                print('missing',g,c,vals)
                continue
            print(g,c,w['weight'],w['exp_pw'],f['income'],*vals,sep='\t',file=out)

flow=Counter()
for r in read('age'):
    if r['sex']==r['age']=='TOTAL' and r['year_month']>'2025-08':
        flow[r['direction']]+=int(r['estimate'])
print(flow)
assert abs(flow['Net']-20500)<100
assert abs(flow['Net']-flow['Arrivals']+flow['Departures'])<20

local=base+'Local-authority-statistics/Local-authority-statistics-June-2026-quarter/Download-data/local-authority-statistics-june-2026-quarter.csv'
data=read('local')
for year in ('2025.06','2026.06'):
    part={r['Series_reference'][7:]:int(r['Data_value']) for r in data
          if r['Period']==year and r['Series_reference'].startswith('LASA.SA') and r['MAGNTUDE']=='3'}
    assert part['RAZZ']-part['EAZZ']==part['1AZZ']
    print(year,'rates, income, costs, balance ($000)',*(part[k] for k in ('RABE','RAZZ','EAZZ','1AZZ')))

# HILS Table 9. The ZIP codebook labels the bounds as 95% confidence limits.
import zipfile,io
rent_url=base+'Household-income-and-housing-cost-statistics/Household-income-and-housing-cost-statistics-Year-ended-June-2025/Download-data/household-income-and-housing-cost-statistics-year-ended-june-2025-corrected.ZIP'
rent_file=cache/'annual.zip'
if not rent_file.exists():
    subprocess.run(['curl','-fsSL',rent_url,'-o',rent_file],check=True)
with zipfile.ZipFile(rent_file) as archive:
    rent=[r for r in csv.DictReader(io.TextIOWrapper(archive.open('Table 9.csv'),encoding='utf-8-sig'))
          if r['MsCode']=='M001' and r['ExpCode']=='E003' and r['Year'] in ['2024','2025']]
print(rent_url,hashlib.sha256(rent_file.read_bytes()).hexdigest(),rent)
assert [(x['Year'],x['Estimate'],x['LowerCIB'],x['UpperCIB']) for x in rent]==[
    ('2024','463.8','456','471.7'),('2025','505.5','497.3','513.6')]

# Ordered income bands under $33,600, under $47,900, under $63,500,
# under $85,100 and above. Keep all response categories (thousands).
# The M002F mean is a different statistic. Q006 totals are checks only.
with zipfile.ZipFile(rent_file) as archive:
    table=list(csv.DictReader(io.TextIOWrapper(archive.open('Table 13.csv'),encoding='utf-8-sig')))
    table={(r['QuintCode'],r['MsCode']):r for r in table if r['QuintCode'] and r['MsCode']!='M002F'}
with open('study/households.tsv','w') as dest:
    for (q,k),r in sorted(table.items()):
        if q=='Q006':
            subtotal=sum(float(table['Q00'+str(i),k]['Estimate']) for i in range(1,6))
            # Rounded to 100 households. Categories may show extra residuals.
            assert abs(subtotal-float(r['Estimate']))<.301,(k,subtotal,r['Estimate'])
            continue
        print(q,k,r['Estimate'],r['LowerCIB'],r['UpperCIB'],sep='\t',file=dest)
print('Table 13 counts checked against published totals',len(table)//6,'response categories')
