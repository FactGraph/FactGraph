import csv
from decimal import Decimal
from pathlib import Path
import sys
base = Path(__file__).resolve().parents[3]/'inputs/1'
with (base/'records.csv').open() as f:
    rows = {r['record_id']:r for r in csv.DictReader(f)}
assert len(rows) == 9
omit = set(sys.argv[1:])
assert omit <= {*rows,'W_batch'}
live = {k:v for k,v in rows.items() if k not in omit}
bridge = ('R01' in live and Decimal(live['R01']['value']) >= 80
          and live.get('R08',{}).get('value')=='not_submerged')
print('FB1', 'park' if bridge else 'inspect')
donors = {r['asset'] for r in live.values()
          if r['kind'] in ('ultrasonic_core','core_drill') and r['unit']=='mm'
          and Decimal(r['value']) >= 140}
batch = set(live['S01']['asset'].split(';')) if 'S01' in live else set()
for pier in ('P1','P2','P3','P4'):
    transfer = pier in batch and 'W_batch' not in omit and bool((donors & batch) - {pier})
    print(pier, 'park' if pier in donors or transfer else 'inspect')
