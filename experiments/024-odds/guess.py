"""How often can a listener guess Thursday from a choice of meeting day?"""

from fractions import Fraction


def messages(q):
    """Conditional distributions of the offer on free and busy Thursdays."""
    if not isinstance(q, Fraction) or not 0 <= q <= 1:
        raise ValueError("give an exact probability of choosing Monday on AB")
    return {"A": (Fraction(1, 2), q/4),
            "B": (Fraction(1, 4), (1-q)/4),
            "C": (Fraction(1, 4), Fraction(3, 4))}


def guess(q, prior):
    if not isinstance(prior, Fraction) or not 0 <= prior <= 1:
        raise ValueError("give an exact prior probability")
    # Say free only on strictly stronger evidence. At a tie either guess works.
    event = []
    correct = 0
    for day, (yes, no) in messages(q).items():
        if prior * yes > (1-prior) * no:
            event.append(day)
        correct += max(prior * yes, (1-prior) * no)
    return "".join(event) or "none", correct


def main():
    print("What chance does the observer give a free Thursday?")
    for p in (Fraction(1, 2), Fraction(1, 5), Fraction(4, 5)):
        print(f"\nStarting chance {p}. Without a reply they get {float(max(p, 1-p)):.0%} right.")
        print("P(Monday on AB)   Days prompting a guess of free    Correct guesses")
        for q in (Fraction(1, 10), Fraction(1, 4), Fraction(2, 3)):
            event, success = guess(q, p)
            print(f"{str(q):17} {event:33} {success} ({float(success):.0%})")


if __name__ == "__main__":
    main()
