"""Bounds from cell totals on one population, and synthetic endpoint witnesses.

A cell records a set of people. A person qualifies under "same" if some
row contains them in every column, and under "varying" if every column
contains them somewhere. "extra" means varying but not same.
"""

from collections import defaultdict, deque
from dataclasses import dataclass


def _transpose_complement(n, rows):
    return tuple(tuple(n - x for x in col) for col in zip(*rows))


def _common(n, rows):
    """Bounds on the union of the within-row intersections."""
    return (max(0, max(sum(row) - (len(row) - 1) * n for row in rows)),
            min(n, sum(min(row) for row in rows)))


def _miss_bound(n, rows):
    """Miss a cell in a given row and hit its column elsewhere."""
    totals = tuple(map(sum, zip(*rows)))
    return min(sum(min(n - x, total - x) for x, total in zip(row, totals))
               for row in rows)


def _fill(n, count, required, forbidden):
    """Complete one cell to its required size, respecting prior commitments."""
    free = sorted(set(range(n)) - required - forbidden)
    return required | set(free[:count - len(required)])


def _common_witness(n, rows, high):
    result = []
    offset = 0
    for row in rows:
        if high:
            # Spread the nested row cores as widely as possible.
            result.append([{p % n for p in range(offset, offset + x)} for x in row])
            offset += min(row)
        else:
            # Spread misses around each row. The remaining cores are nested.
            offset = 0
            cells = []
            for x in row:
                misses = {p % n for p in range(offset, offset + n - x)}
                cells.append(set(range(n)) - misses)
                offset += n - x
            result.append(cells)
    return result


def _fewest_extra(n, rows):
    # Disjoint blocks of people with a full row or an entirely empty column.
    offset = 0

    def reserve(count):
        nonlocal offset
        block = set(range(offset, min(n, offset + count)))
        offset += len(block)
        return block

    full = [reserve(min(row)) for row in rows]
    empty = [reserve(n - max(col)) for col in zip(*rows)]
    return [[_fill(n, x, full[i], empty[j]) for j, x in enumerate(row)]
            for i, row in enumerate(rows)]


def _demands(n, rows, k):
    """Pack k misses per row and k hits per column into cells of capacity k.

    Use an integral flow. Nodes for rows and columns are consecutive integers.
    Cell nodes are pairs. One unit will certify one requirement for one person.
    """
    r, c = len(rows), len(rows[0])
    source, sink = "source", "sink"
    residual = defaultdict(dict)

    def add(u, v, capacity):
        residual[u][v] = capacity
        residual[v][u] = 0

    for u in range(r + c):
        add(source, u, k)
    for i, row in enumerate(rows):
        for j, x in enumerate(row):
            add(i, (i, j), n - x)
            add(r + j, (i, j), x)
            add((i, j), sink, k)

    # Shortest augmenting paths. Each unit crossing back undoes a reservation.
    left = k * (r + c)
    while left:
        parent = {source: None}
        todo = deque([source])
        while todo and sink not in parent:
            u = todo.popleft()
            for v, room in residual[u].items():
                if room and v not in parent:
                    parent[v] = u
                    todo.append(v)
        if sink not in parent:
            raise ArithmeticError("claimed endpoint failed the cut test")
        path = []
        v = sink
        while v != source:
            u = parent[v]
            path.append((u, v))
            v = u
        amount = min(residual[u][v] for u, v in path)
        for u, v in path:
            residual[u][v] -= amount
            residual[v][u] += amount
        left -= amount

    for u in range(r + c):
        for cell in residual[u]:
            if cell != source:
                for _ in range(residual[cell][u]):
                    yield u, cell


def _assign_people(k, demands):
    """Properly colour the bipartite multigraph of demands with k people."""
    partner = defaultdict(dict)
    for need, cell in demands:
        # a is free at the requirement, b at the cell. Exchanging a and b
        # along the alternating path from need frees b there. That path
        # cannot reach cell: it would enter on a b edge, which cell lacks.
        a = next(i for i in range(k) if i not in partner[need])
        b = next(i for i in range(k) if i not in partner[cell])
        u = need
        old, new = b, a
        changes = []
        while old in partner[u]:
            v = partner[u].pop(old)
            del partner[v][old]
            changes.append((u, v, new))
            u = v
            old, new = new, old
        for u, v, colour in changes:
            partner[u][colour] = v
            partner[v][colour] = u
        partner[need][b] = cell
        partner[cell][b] = need
    return partner


def _most_extra(n, rows, k):
    allocation = _assign_people(k, _demands(n, rows, k))
    result = []
    for i, row in enumerate(rows):
        cells = []
        for j, count in enumerate(row):
            assigned = allocation[i, j]
            miss = {p for p, u in assigned.items() if u == i}
            hit = set(assigned) - miss
            cells.append(_fill(n, count, hit, miss))
        result.append(cells)
    return result


@dataclass(frozen=True)
class Table:
    n: int
    rows: tuple[tuple[int, ...], ...]

    def __post_init__(self):
        rows = tuple(tuple(row) for row in self.rows)
        if not rows or not rows[0] or any(len(row) != len(rows[0]) for row in rows):
            raise ValueError("expected a nonempty rectangular table")
        if type(self.n) is not int or self.n < 0:
            raise ValueError("expected a nonnegative integer population")
        if any(type(x) is not int or not 0 <= x <= self.n for row in rows for x in row):
            raise ValueError("each count must be a whole number between 0 and n")
        object.__setattr__(self, "rows", rows)

    def bounds(self):
        """Sharp endpoints. Some intermediate integers may be impossible."""
        n, rows = self.n, self.rows
        dual = _transpose_complement(n, rows)
        same = _common(n, rows)
        low, high = _common(n, dual)
        varying = (n - high, n - low)
        extra = (max(0, varying[0] - same[1]),
                 min(n, _miss_bound(n, rows), _miss_bound(n, dual)))
        return {"same": same, "varying": varying, "extra": extra}

    def evaluate(self, cells):
        """Check the marginals, then return the people satisfying each rule."""
        if tuple(tuple(map(len, row)) for row in cells) != self.rows:
            raise ValueError("wrong cell counts")
        people = set(range(self.n))
        if any(not isinstance(s, set) or not s <= people for row in cells for s in row):
            raise ValueError("members must be sets of people from the population")
        same = set.union(*(set.intersection(*row) for row in cells))
        varying = set.intersection(*(set.union(*col) for col in zip(*cells)))
        return {"same": same, "varying": varying, "extra": varying - same}

    def witness(self, rule, high):
        """Return a matrix of sets of zero-based synthetic person numbers."""
        if type(high) is not bool or rule not in ("same", "varying", "extra"):
            raise ValueError("choose same, varying or extra and a boolean high")
        n, rows = self.n, self.rows
        goal = self.bounds()[rule][high]
        if rule == "same":
            cells = _common_witness(n, rows, high)
        elif rule == "varying":
            comp = _common_witness(n, _transpose_complement(n, rows), not high)
            cells = [[set(range(n)) - s for s in col] for col in zip(*comp)]
        elif high:
            cells = _most_extra(n, rows, goal)
        else:
            cells = _fewest_extra(n, rows)
        if len(self.evaluate(cells)[rule]) != goal:
            raise ArithmeticError("witness failed to attain the bound")
        return cells
