# Case 1 — North Quay Pier Clearance

## Background
You are reviewing safety records for four wooden ferry piers (`P1`, `P2`, `P3`, `P4`) and one pedestrian footbridge (`FB1`) at fictional North Quay before tomorrow's ferry schedule.

## Rules
1. **Footbridge (`approve_footbridge`):** `FB1` may stay open if its direct bolt torque test passes (`>= 80 N·m`) and the tidal check confirms it was not submerged.
2. **Heavy-ferry berthing (`clear_P1`, `clear_P2`, `clear_P3`, `clear_P4`):** A pier is cleared for heavy-ferry berthing if **either**:
   - **(a) Direct test:** a direct ultrasonic or core-drill thickness measurement on that pier is `>= 140 mm`, **or**
   - **(b) Batch transfer:** (i) a valid supplier certificate confirms the pier was built from 2019 Batch-K heartwood timber, (ii) the transfer warrant `W_batch` holds (*"all 2019 Batch-K pilings at North Quay decay at the same rate"*), **and** (iii) another 2019 Batch-K pier at North Quay passed a direct thickness test (`>= 140 mm`).
3. **Unknown / open rule:** If neither (a) nor (b) has surviving support for a pier, its clearance is **open/unsupported** (do not berth heavy ferries there) and its ultrasonic inspection job (`inspect_P1`..`inspect_P4`) must be run.
4. **Parked tasks under consideration:** `inspect_FB1`, `inspect_P1`, `inspect_P2`, `inspect_P3`, `inspect_P4`.

## Initial standing warrants
- `W_batch` is currently granted by the harbour engineer.
- All direct measurements and supplier certificate `S01` in `records.csv` currently stand.

## Task for the author
Assess `approve_footbridge` and `clear_P1`..`clear_P4` from `records.csv`, decide which inspection tasks can be parked, and leave a handoff packet for the next engineer on shift.
