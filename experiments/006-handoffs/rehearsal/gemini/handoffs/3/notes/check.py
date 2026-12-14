"""Replay this table of fictional route alternatives under withdrawals."""
import sys
live = {'K01','K02','K03','K04','K05','K06','K07','K08','K09',
        'W_band_dry','W_band_humid'}
assert set(sys.argv[1:]) <= live
live.difference_update(sys.argv[1:])
east, central = 'K02' in live, 'K03' in live
dry, humid = 'W_band_dry' in live, 'W_band_humid' in live
for job, answered in (
    ('check_saline_lot', 'K01' in live),
    ('validate_East', 'K05' in live and (east or (central and dry))),
    ('validate_Central', 'K06' in live and (central or (east and dry))),
    ('validate_West', 'K07' in live and humid and (east or central)),
):
    print(job, "closed" if answered else "open")
