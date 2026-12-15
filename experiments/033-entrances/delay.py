"""Start minutes on the two Sixth Avenue routes. Synthetic calendars only."""

from calendar import monthrange
from itertools import accumulate

import hours
import outages

DAY = 1440
DAYS = {m: monthrange(2025, m)[1] for m in range(1, 13)}
START = dict(enumerate(accumulate((days * DAY for days in DAYS.values()), initial=0), 1))
EP, WP, ES, WS = hours.CODES[:4]  # E/W = northeast/northwest, P/S = platform/street


def calendar(d, limited, separate=False):
    """Witnesses tailored to these 36 rows. Times start at minute 0 on 1 Jan."""
    if d not in (0, 1, 2):
        raise ValueError("Only the three delays in the note")
    closed = {code: set() for code in (EP, WP, ES, WS)}

    def put(code, start, length):
        if length < 0:
            raise ValueError("Invalid interval")
        closed[code].update(range(start, start + length))

    records = hours.saved()
    for (month, period), block in records.items():
        origin = START[month]
        # A long overnight window for the hours outside both peaks.
        t = origin + 3 * DAY + {"AM": 420, "PM": 960, "other": 1200}[period]
        ep, wp, es, ws, _ = block.down
        if separate:
            for day, code in enumerate(closed):
                put(code, t + day * DAY, block.down[day])
            continue

        # In March and December, shift the last d street checks of
        # each selected morning to just after 10 at the platform.
        if month in (3, 12) and d:
            morning = records[month, "AM"].down[3]
            if limited:
                # Let the street outage run past 10 too. These minutes
                # are also covered by the platform outage.
                runs = 2 if month == 3 else 1
                tail = 59 if month == 3 else 40
                for i in range(runs):
                    end = origin + i * DAY + 600
                    if period == "AM":
                        put(WS, end - d, d + tail)
                        ws -= d
                    if period == "other":
                        length = 102 + i if month == 3 else 60
                        put(EP, end, length)
                        ep -= length
                        ws -= tail
            else:
                for i in range(DAYS[month]):
                    end = origin + i * DAY + 600
                    take = min(d, max(0, morning - i * d))
                    if period == "AM":
                        put(WS, end - d, take)
                        ws -= take
                    if period == "other":
                        put(EP, end, take)
                        ep -= take
                # At d=2 the final two street checks fall outside the test.
                if month == 12 and d == 2 and period == "other":
                    put(WS, START[13] - d, d)
                    ws -= d

        # In August put west platform failures at the start of the
        # peaks. The corresponding street checks can fall before the peak.
        if month == 8 and d:
            for peak, start, length in (("AM", 360, 64), ("PM", 900, 63)):
                count = records[month, peak].down[1]
                if limited:
                    if period == peak:
                        put(WP, origin + start - length + d, length - d + count)
                        wp -= count
                    if period == "other":
                        put(ES, origin + start - length, length)
                        es -= length
                        wp -= length - d
                else:
                    for i in range(DAYS[month]):
                        at = origin + i * DAY + start
                        take = min(d, max(0, count - i * d))
                        if period == peak:
                            put(WP, at, take)
                            wp -= take
                        if period == "other":
                            put(ES, at - d, take)
                            es -= take

        # Cover as many of the remaining west failures as possible.
        # In start time, put east outages end to end and nest west outages.
        put(ES, t, es)
        put(EP, t + es + d, ep)
        put(WS, t, ws)
        put(WP, t + d, wp)
    if limited:
        split_runs(closed, d, separate)
    return closed


def split_runs(closed, d, separate):
    """Split the overnight window into the reported number of runs.

    For the two east lifts cut spare minutes off the street stretch,
    bring the platform stretch forward and put the spare street minutes
    at the far end. No hole opens up in the middle of the east coverage.
    """
    for m, *caps in outages.saved():
        for code in (ES, EP, WP, WS):  # street east before platform east
            i = hours.CODES.index(code)
            times = closed[code]
            n = sum(t - 1 not in times for t in times if START[m] <= t < START[m + 1])
            k = caps[i] - n
            if k < 0:
                raise ValueError(f"Too many intervals for {code} in {m}")
            if k == 0:
                continue
            base = START[m] + (3 + (i if separate else 0)) * DAY + 1200
            last = max(t for t in times if base <= t < base + 600)
            times.difference_update(range(last - k + 1, last + 1))
            after = last - k + 2
            if code == ES and not separate:
                platform = {t for t in closed[EP] if base <= t < base + 600}
                if platform:
                    closed[EP].difference_update(platform)
                    closed[EP].update(t - k for t in platform)
                    after = max(platform) - d - k + 1
            times.update(after + 2 * j for j in range(k))


def period_at(t):
    minute = t % DAY
    if 360 <= minute < 600:
        return "AM"
    if 900 <= minute < 1140:
        return "PM"
    return "other"


def check(closed, limited):
    """Read back every total and count contiguous pieces inside each month."""
    records = hours.saved()
    limits = outages.saved() if limited else None
    for i, code in enumerate((EP, WP, ES, WS)):
        times = closed[code]
        if any(not 0 <= t < START[13] for t in times):
            raise ValueError("Outside 2025")
        for month in DAYS:
            window = {t for t in times if START[month] <= t < START[month + 1]}
            for period in hours.PERIODS:
                actual = sum(period_at(t) == period for t in window)
                if actual != records[month, period].down[i]:
                    raise ValueError(f"{code} {month} {period} minutes differ ({actual})")
            runs = sum(t - 1 not in window for t in window)
            if limited and runs != limits[month - 1][i + 1]:
                raise ValueError(f"{code} {month} has {runs} runs")


def losses(closed, d):
    def failed(street, platform):
        return ({t for t in closed[street] if t + d < START[13]}
                | {t - d for t in closed[platform] if t >= d})

    east = failed(ES, EP)
    west = failed(WS, WP)
    return len(east - west), len(west - east)


def lower(d, limited):
    """Lower bounds for each fixed entrance in every history. See delay.md."""
    if d not in (0, 1, 2):
        raise ValueError("Only the three delays in the note")
    records = hours.saved()
    counts = outages.saved() if limited else None

    def n(month, period, code):
        return records[month, period].down[hours.CODES.index(code)]

    def events(month, code):
        return counts[month - 1][1 + hours.CODES.index(code)]

    def total(month, code):
        return sum(n(month, p, code) for p in hours.PERIODS)

    # East street failures versus all possible west failures in Feb and Jun.
    east = sum(total(m, ES) - total(m, WS) - total(m, WP) - d for m in (2, 6))

    # West street failures in March and December mornings.
    def morning(m):
        # A single east platform outage can't stretch from a month edge
        # to a morning boundary here, nor between two such boundaries.
        if n(m, "AM", ES) or n(m, "AM", EP) or total(m, EP) >= 360 - d:
            raise ValueError("Revisit the morning argument")
        windows = events(m, EP) if limited else DAYS[m]
        return max(0, n(m, "AM", WS) - windows * d)

    # West platform failures in both August peaks, combined.
    # 360 - d is the shortest possible separation from a month edge.
    if (any(n(8, p, code) for p in ("AM", "PM") for code in (EP, ES))
            or total(8, ES) >= 360 - d):
        raise ValueError("Revisit the August argument")
    aug = [n(8, p, WP) for p in ("AM", "PM")]
    if limited:
        august = max(0, sum(aug) - events(8, ES) * d)
    else:
        august = sum(max(0, minutes - DAYS[8] * d) for minutes in aug)

    # Competing use of the same east platform failures in December.
    outside_pm = (total(12, WS) - n(12, "PM", WS) - d
                  - (total(12, ES) - n(12, "PM", ES)) - total(12, EP))
    west = morning(3) + august + max(morning(12), outside_pm)
    return east, west


def certify(d, limited):
    """The two floors need not both be tight. The smaller one must be."""
    lo = min(lower(d, limited))
    hi = sum(r.down[1] + r.down[3] for r in hours.saved().values())
    for separate, expected in ((False, lo), (True, hi)):
        closed = calendar(d, limited, separate)
        check(closed, limited)
        if min(losses(closed, d)) != expected:
            raise ValueError("Endpoint lacks a witness")
    return lo, hi


if __name__ == "__main__":
    for d in (0, 1, 2):
        for limited in (False, True):
            lo, hi = certify(d, limited)
            print(d, "hours and interval caps" if limited else "hours only", lo, hi)
