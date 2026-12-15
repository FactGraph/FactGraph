"""Which counts are attainable, under the assumptions of overlap.Table?

The interval proof and the sole exception are in gaps.md. This check is
separate from the endpoint calculation so the two can be tested separately.
"""


def gap(table):
    """The single missing interior count for extra, or None."""
    n = table.n
    lo, hi = table.bounds()["extra"]
    if not lo < n - 1 < hi:
        return None
    rows = [0 not in row for row in table.rows]
    cols = [n not in col for col in zip(*table.rows)]
    mixed = sum(1 for i, row in enumerate(table.rows) for j, x in enumerate(row)
                if 0 < x < n and (rows[i] or cols[j]))
    return n - 1 if mixed == sum(rows) + sum(cols) else None


def possible(table, rule, k):
    """A test for an exact count, not a simultaneous choice of three counts."""
    if rule not in ("same", "varying", "extra") or type(k) is not int:
        raise ValueError("expected a rule and an integer count")
    lo, hi = table.bounds()[rule]
    return lo <= k <= hi and (rule != "extra" or k != table.n - 1 or gap(table) is None)
