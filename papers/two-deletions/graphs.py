"""Two finite cross-checks on simple graphs with no isolated vertices."""

from itertools import combinations, permutations
from math import comb


def bits(mask):
    while mask:
        b = mask & -mask
        yield b
        mask ^= b


def graph_rows(v):
    """Enumerate labelled graphs. A vertex is one bit, an edge is two."""
    pairs = [2**i + 2**j for i, j in combinations(range(v), 2)]
    for index in range(1 << len(pairs)):
        edges = tuple(e for i, e in enumerate(pairs) if index >> i & 1)
        neighbours = {1 << i: 0 for i in range(v)}
        for e in edges:
            a = e & -e
            b = e ^ a
            neighbours[a] |= b
            neighbours[b] |= a
        if all(neighbours.values()):
            yield edges, neighbours


def supports(v, edges):
    """Search all subsets, without using the degree or probability bounds."""
    by_size = sorted(range(1 << v), key=int.bit_count)
    result = {}
    for edge in edges:
        for block in by_size:
            if not block & edge and all(f & block for f in edges if f != edge):
                result[edge] = edge | block
                break
    return result


def triples(s, neighbours):
    """For each failed swap give the restricted order and the vertex that finishes."""
    for e, support in s.items():
        for v in bits(e):
            u = v ^ e
            for w in bits(support & ~e & ~neighbours[u]):
                common = bool(w & neighbours[v])
                if common:
                    restrict = s[v | w] | neighbours[u]
                else:
                    restrict = support | neighbours[w]
                yield restrict, u | w, v, common


def audit(orders, s, neighbours):
    """Work with the actual orders independently of the estimates on their counts."""
    events = list(triples(s, neighbours))
    hits = [0] * len(events)
    shared = 0
    for order in orders:
        first, seen = [], 0
        for v in order:
            earlier = neighbours[v] & seen
            if earlier:
                first = [v | u for u in bits(earlier)]
                break
            seen |= v
        won = len(first) == 1 and seen & s[first[0]] == first[0] ^ v
        charged = 0
        for j, (restrict, pair, last, common) in enumerate(events):
            # Look at the first three entries within restrict, even if there
            # was an earlier completed edge outside restrict.
            prefix = 0
            for x in order:
                if x == last:
                    break
                prefix |= x
            if prefix & restrict == pair:
                hits[j] += 1
                assert not won and v == last
                assert len(first) == (2 if common else 1)
                charged += 1 if common else 2
        assert charged <= 2
        if charged == 2 and len(first) == 2:
            shared += 1
    for (restrict, _, _, _), count in zip(events, hits):
        assert count * 3 * comb(restrict.bit_count(), 3) == len(orders)
    return shared


def main():
    best = {N: 0 for N in range(3, 10)}
    graphs = checked = double = 0
    for v in range(2, 7):
        orders = list(permutations(1 << i for i in range(v)))
        for edges, neighbours in graph_rows(v):
            graphs += 1
            s = supports(v, edges)
            sizes = [r.bit_count() for r in s.values()]
            for N in range(max(3, max(sizes)), 10):
                best[N] = max(best[N], v + len(s) * N - sum(sizes))
            degrees = [x.bit_count() for x in neighbours.values()]
            if degrees == sorted(degrees):
                checked += len(orders)
                double += audit(orders, s, neighbours)
    assert best == {3: 4, 4: 6, 5: 10, 6: 16, 7: 25, 8: 36, 9: 51}
    assert double
    print("Labelled graphs", graphs)
    print("Largest counts by N", best)
    print("Graph and order combinations after sorting by degree", checked)
    print("Orders charged twice at a simultaneous finish", double)


if __name__ == "__main__":
    main()
