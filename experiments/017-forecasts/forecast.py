"""Build joint forecasts for the fictional depot, with exact weights.

Use one common scale per forecast. One point is one hundredth of the
whole. The examples use 1,000 ticks per point so 58.042% is exact.
"""

from collections import Counter
from fractions import Fraction
from itertools import combinations, product
from typing import NamedTuple

POINT = 1000
TOTAL = 100 * POINT


class Story(NamedTuple):
    wire: bool
    herald: bool
    courier: bool
    guard: bool
    log: bool
    utc: bool
    early: bool

    def allowed(self):
        return (not (self.guard and any(self[:3])) or self.early) and (
            not self.log or self.early != self.utc)


def marginal(rows, event):
    return sum(n for row, n in rows.items() if event(row))


def tally(rows):
    if not rows or not all(
            all(type(b) is bool for b in r) and r.allowed() and type(n) in (int, Fraction) and n > 0
            for r, n in rows.items()):
        raise ValueError("impossible story or invalid weight")
    if sum(rows.values()) != TOTAL:
        raise ValueError("incomplete forecast")
    result = {name: marginal(rows, lambda row: row[i]) for i, name in enumerate(Story._fields)}
    result["none"] = marginal(rows, lambda r: not any(r[:3]))
    result["mixed"] = marginal(rows, lambda r: 0 < sum(r[:3]) < 3)
    return result


def schedule(t, p, z, *, guard=60000, log=70000, quote=90000, reports=None):
    """Realise a point in the stated region. All five rates are unconditional.

    Assign intervals of a line of length TOTAL. Adjacent endpoints suffice
    to list every state. The report law can also be supplied explicitly.
    """
    if not all(type(x) is int and 0 <= x <= TOTAL for x in (t, p, z, guard, log, quote)):
        raise ValueError("use integer ticks in [0, 100000]")
    single = TOTAL - quote - z
    if not (0 <= z <= guard and single >= 0 and guard - z <= p
            and log <= p + t <= 2 * TOTAL - log):
        raise ValueError("outside the construction")
    if reports is None:
        # Give each paper a separate failure, besides the common failure.
        reports = {
            (False, True, True): single, (True, False, True): single,
            (True, True, False): single, (True, True, True): TOTAL - z - 3 * single,
        }
    if (not all(len(q) == 3 and all(type(b) is bool for b in q) and any(q)
                and type(w) is int and w >= 0 for q, w in reports.items())
            or sum(reports.values()) != TOTAL - z
            or any(sum(w for q, w in reports.items() if q[i]) != quote for i in range(3))):
        raise ValueError("invalid report schedule")

    # E occupies the left end and UTC the right. A reliable log needs
    # exactly one of those events. Fill early and local first. Put any
    # remaining good log mass at the far right where it is late and UTC.
    left = min(log, p, TOTAL - t)
    right = TOTAL - (log - left)
    ends = {0, TOTAL, p, TOTAL - t, guard - z, TOTAL - z, left, right}
    bands = []
    cursor = 0
    for reports_here, length in [*reports.items(), ((False,) * 3, z)]:
        cursor += length
        bands.append((cursor, reports_here))
        ends.add(cursor)
    rows = Counter()
    edges = sorted(ends)
    for x, y in zip(edges, edges[1:]):
        q = next(q for end, q in bands if x < end)
        # Spend z of guard accuracy where no quote check passes.
        rows[Story(*q, x < guard - z or x >= TOTAL - z, x < left or x >= right,
                   x >= TOTAL - t, x < p)] += y - x
    return rows


def independent_reports(pairwise=False):
    """At the greatest feasible t under each report assumption."""
    if pairwise:
        # Exactly two failures never occur. A particular pair fails
        # together in the 1% of cases where all three fail.
        return schedule(71000, 59000, 1000)
    reports = {q: 100 * 9**sum(q) for q in product([False, True], repeat=3) if any(q)}
    return schedule(70100, 59900, 100, reports=reports)


def five_independent():
    """Choose UTC whenever it is consistent with the five flags."""
    rows = Counter()
    for flags in product([False, True], repeat=5):
        w = 1
        for flag, n in zip(flags, (9, 9, 9, 6, 7)):
            w *= n if flag else 10 - n
        early = flags[3] and any(flags[:3])
        rows[Story(*flags, not (early and flags[4]), early)] += w
    return rows


def independent(rows, n, order):
    """Every subfamily through this order has product probabilities."""
    if not 2 <= order <= n <= len(Story._fields):
        raise ValueError("invalid independence check")
    for size in range(2, order + 1):
        for cols in combinations(range(n), size):
            joint = marginal(rows, lambda r: all(r[i] for i in cols))
            want = 1
            for i in cols:
                want *= marginal(rows, lambda r: r[i])
            if joint * TOTAL ** (size - 1) != want:
                return False
    return True


def limit(points):
    """Maximum percent UTC if learning either setting can shift each rate
    by at most this many points. Keep the five original rates fixed."""
    if type(points) not in (int, Fraction) or not 0 <= points <= 100:
        raise ValueError("use an exact tolerance from 0 to 100")
    if 3 * points < 20:
        return Fraction(0)
    room = sum(min(points, cap) for cap in (10, 40, 30))
    return Fraction(100 * room, 20 + room)


def movement(points, t):
    """One joint law at every allowed t, expressed here in percent.

    Tie the three papers together. In each setting use disjoint failures
    of the papers, guard and log. Inside UTC the failure rates must add
    to 100. Give the extra 20 to the three in proportion to local room.
    """
    if type(t) not in (int, Fraction) or not 0 <= t <= limit(points):
        raise ValueError("infeasible UTC forecast at this tolerance")
    caps = (10, 40, 30)
    room = [min(points, cap) for cap in caps]
    lost = [Fraction(20 * r, sum(room)) if t else 0 for r in room]
    rows = Counter()
    # Multiply the UTC failure rate by the chance of UTC. The rest of
    # the original failure mass must be on local time.
    for i, (fail, drop) in enumerate(zip(caps, lost)):
        utc = Fraction(t, 100) * (fail + drop)
        for u, mass in [(True, utc), (False, fail - utc)]:
            if mass:
                papers, guard, log = i != 0, i != 1, i != 2
                row = Story(papers, papers, papers, guard, log, u, not u or not log)
                rows[row] = mass * POINT
    rows[Story(True, True, True, True, True, False, True)] = 20 * POINT
    return rows


def show(rows):
    print("Wire Herald Courier Guard Log UTC Early   %")
    for row, weight in sorted(rows.items()):
        line = " ".join(f"{int(b):>{w}}" for b, w in zip(row, (4, 6, 7, 5, 3, 3, 5)))
        print(f"{line}  {float(weight / POINT):6g}")
    print("Totals in percent", {k: float(v / POINT) for k, v in tally(rows).items()})


if __name__ == "__main__":
    for title, law in [
        ("79% UTC, most mixed quotes", schedule(79000, 51000, 9000)),
        ("80% UTC", schedule(80000, 50000, 10000)),
        ("Pairwise independent quotes", independent_reports(True)),
        ("Jointly independent quotes", independent_reports()),
        ("Five independent flags", five_independent()),
        ("At most ten points of movement", movement(10, 60)),
    ]:
        print(title)
        show(law)
        print()
