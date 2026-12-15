"""Bounds and minute-by-minute examples for the three pairs in minutes.csv."""

from hours import Block, CODES, saved

# Each pair is (platform, street). Both west routes use the same EL610.
SIXTH = ((0, 2), (1, 3))
ALL = SIXTH + ((1, 4),)


def pool(blocks):
    return Block(
        sum(b.minutes for b in blocks),
        tuple(sum(times) for times in zip(*(b.down for b in blocks))),
    )


def periods(rows):
    months = [pool([b for (m, _), b in rows.items() if m == i]) for i in range(1, 13)]
    yield "Year", [pool(months)]
    yield "Months", months
    yield "Split", list(rows.values())
    yield "AM only", [b for (_, period), b in rows.items() if period == "AM"]


def limits(block, pairs):
    """For each pair, least and most time lost while some pair works."""
    d = block.down
    common = min(block.minutes, min(d[p] + d[s] for p, s in pairs))
    low = tuple(max(0, max(d[p], d[s]) - common) for p, s in pairs)
    high = tuple(d[p] + d[s] for p, s in pairs)
    return low, high


def prefix(n):
    return (1 << n) - 1


def together(block, pairs):
    """Attain all the lower bounds together. Bit t records a loss at minute t."""
    d = block.down
    h = min(block.minutes, min(d[p] + d[s] for p, s in pairs))
    # Inside the first h minutes, platforms fail from the left and street
    # lifts from the right. Every pair fails throughout this interval.
    # Outside it, nest the extra failures for each pair. Put east extras
    # first and west extras last. With enough space this keeps the first
    # two routes from failing together again, even when pairs includes C.
    masks = []
    for i, n in enumerate(d):
        count = min(h, n)
        inside = prefix(count) if i < 2 else prefix(count) << (h - count)
        rest = n - count
        start = h if i in (0, 2) else block.minutes - rest
        masks.append(inside | (prefix(rest) << start))
    return tuple(masks)


def apart(block):
    """Attain all the upper bounds with every lift failure at a different time."""
    if sum(block.down) > block.minutes:
        raise ValueError("Disjoint failures need more minutes than this block has")
    offset, masks = 0, []
    for count in block.down:
        masks.append(prefix(count) << offset)
        offset += count
    return tuple(masks)


def check(block, masks):
    if (
        len(masks) != len(CODES)
        or any(x < 0 or x.bit_length() > block.minutes for x in masks)
        or tuple(x.bit_count() for x in masks) != block.down
    ):
        raise ValueError("Example does not reproduce the equipment minutes")


def losses(masks, pairs):
    """Minutes each fixed pair loses while at least one pair is working."""
    unavailable = [masks[p] | masks[s] for p, s in pairs]
    common = unavailable[0]
    for other in unavailable[1:]:
        common &= other
    return tuple((mask & ~common).bit_count() for mask in unavailable)


def bounds(blocks, pairs):
    if not blocks or pairs not in (SIXTH, ALL):
        raise ValueError("Use the two Sixth Avenue pairs or all three routes")
    low, high = [0] * len(pairs), [0] * len(pairs)
    for block in blocks:
        lower, upper = limits(block, pairs)
        for masks, expected in ((together(block, pairs), lower), (apart(block), upper)):
            check(block, masks)
            if losses(masks, pairs) != expected:
                raise ValueError("The history missed an endpoint")
        for j in range(len(pairs)):
            low[j] += lower[j]
            high[j] += upper[j]
    # Compare with the best single corner for the entire period.
    return tuple(low), tuple(high)


def extra(blocks):
    """Range of the third route alone over instant choice between the first two."""
    total = 0
    for block in blocks:
        a, b, c, d, e = block.down
        # For Seventh alone to work, EL612 and at least one east lift must
        # fail. Align 612 with consecutive east losses and keep 610,615 away.
        end = max(a + c, d)
        masks = (prefix(a), prefix(b) << end, prefix(c) << a, prefix(d), prefix(e) << (end + b))
        n = min(a + c, d)
        for schedule, target in ((apart(block), 0), (masks, n)):
            check(block, schedule)
            two = losses(schedule, SIXTH)
            three = losses(schedule, ALL)
            if any(after - before != target for before, after in zip(two, three)):
                raise ValueError("The third-route comparison missed an endpoint")
        total += n
    return 0, total


if __name__ == "__main__":
    for name, blocks in periods(saved()):
        print(name)
        for pairs in (SIXTH, ALL):
            lo, hi = bounds(blocks, pairs)
            print(f"  {lo} to {hi}. Over the best fixed route: {min(lo)} to {min(hi)}")
        print("  Seventh alone over the first two:", extra(blocks))
