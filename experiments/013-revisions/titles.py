"""Ask which title pages could settle two claims about a known list of books."""

from collections import Counter

import revisions as r

NONEMPTY = "There is a listed 1827 book and all listed 1827 books match both errors"
NONE = "No listed 1827 book matches both errors"


def answer(book, yes):
    return book + (" reads 1827" if yes else " reads a different year")


def belongs(book):
    return "The title page belongs to this copy of " + book


def masked():
    books = r.read_list("6193f03")
    for b in books:
        del b["year"]
    return books


def question(books, supplied=()):
    """Only title readings in supplied will stand. The rest are potential observations."""
    p = r.Paragraph(books, None, False)
    dates = {}
    supplied = set(supplied)
    for b in books:
        if "year" in b:
            raise ValueError("remove title years before building the graph")
        r.add_book(p, b, False)
        book = b["volume"]
        p.add("assumption", belongs(book))
        dates[book] = p.pair(book + " bears 1827")
        for yes, claim in zip((True, False), dates[book]):
            reading = answer(book, yes)
            p.add("observation", reading)
            p.rule(claim, reading, belongs(book))
            if reading not in supplied:
                p.withdrawn.append(reading)
            else:
                supplied.remove(reading)
    if supplied:
        raise ValueError(f"unknown title readings: {sorted(supplied)}")

    # Universal and existential claims have different counterexamples.
    def membership(b):
        return dates[b["volume"]]

    all_match, exception = p.universal(
        r.EARLY, membership, lambda b, yes: r.matches(b, 2, yes))
    none, witness = p.universal(
        NONE, membership, lambda b, yes: r.matches(b, 2, not yes))
    yes, no = p.pair(NONEMPTY)
    p.rule(yes, all_match, witness)
    p.rule(no, exception)
    p.rule(no, none)
    return p


def show():
    p = question(masked())
    counts = Counter(b["holding"] for b in p.books)
    names = {b["volume"]: b["holding"] + (f' ({b["volume"]})' if counts[b["holding"]] > 1 else "")
             for b in p.books}
    for claim in (r.EARLY, NONEMPTY):
        result = p.missing(claim, p.withdrawn)
        print(f"\n{claim} ({result['status']})")
        for key, label in (("support", "For"), ("opposite", "Against")):
            additions = result[key]["additions"]
            print(f"  {label} ({len(additions)})")
            for index, a in enumerate(additions, 1):
                if a["assumptions"] or a["conflicts"] or a["status"] == "contested":
                    raise ValueError("expected a consistent option needing only title readings")
                classes = {}
                for reply in a["observations"]:
                    book, rest = reply.split(" reads ", 1)
                    classes.setdefault(rest, []).append(names[book])
                print(f"    Option {index}")
                for category, holdings in classes.items():
                    print("      " + category + " at " + ", ".join(holdings))


if __name__ == "__main__":
    print("Hypothetical title readings. Each option requires all its readings.")
    show()
