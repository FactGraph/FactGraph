"""Independent stdlib table baseline for the river-basin package packet."""

import argparse
from itertools import combinations, product
import json
from math import prod

CHOICE = ("included", "omitted")
DOMAINS = {
    "M": ("mandated", "omitted", "prohibited"),
    "Q": CHOICE,
    "R": CHOICE,
    "V": CHOICE,
    "D": ("Day 30", "Day 60", "omitted"),
}
SLOTS = tuple(DOMAINS)
PARTIES = ("Arden", "Breva", "Corva", "Dalen")
RESERVATION_MODES = ("allowed", "unavailable")


def is_coherent(whole_text):
    """R cites Q, so R cannot be included while Q is omitted."""
    return not (whole_text["R"] == "included" and whole_text["Q"] == "omitted")


def coherent_menu():
    """Return every coherent whole text defined by the five clause slots."""
    menu = []
    for values in product(*DOMAINS.values()):
        whole_text = dict(zip(SLOTS, values))
        if is_coherent(whole_text):
            menu.append(whole_text)
    return menu


def party_passes(party, whole_text, reservation="allowed"):
    """Use each delegation's complete rule for the whole draft."""
    if reservation not in RESERVATION_MODES:
        raise ValueError(f"Unknown reservation mode: {reservation}")
    if party == "Arden":
        return (
            (whole_text["V"] != "included" or whole_text["R"] == "included")
            and whole_text["D"] != "Day 60"
        )
    if party == "Breva":
        return whole_text["M"] != "mandated" and whole_text["D"] != "Day 30"
    if party == "Corva":
        return (
            whole_text["M"] == "mandated"
            or (whole_text["Q"] == "included" and whole_text["V"] == "included")
        )
    if party == "Dalen":
        return (
            whole_text["M"] != "prohibited"
            and (whole_text["R"] != "included" or reservation == "allowed")
            and (whole_text["Q"] != "included" or whole_text["V"] == "included")
        )
    raise ValueError(f"Unknown party: {party}")


def surviving_texts(parties=PARTIES, reservation="allowed", menu=None):
    """Return all coherent whole texts that pass every listed party."""
    menu = coherent_menu() if menu is None else menu
    return [
        text
        for text in menu
        if all(party_passes(party, text, reservation) for party in parties)
    ]


def minimal_blocking_groups(reservation="allowed", parties=PARTIES, menu=None):
    """Return all inclusion-minimal subsets of parties leaving zero whole texts."""
    menu = coherent_menu() if menu is None else menu
    minimal = []
    for size in range(len(parties) + 1):
        for group in combinations(parties, size):
            group_set = set(group)
            if any(set(prev).issubset(group_set) for prev in minimal):
                continue
            if not surviving_texts(group, reservation, menu):
                minimal.append(group)
    return minimal


def separate_statements(whole_text):
    """Include only positions stated explicitly in the packet."""
    facts = {}
    if whole_text["R"] == "included":
        facts["R"] = "Dalen records a reservation if it lets the draft pass."
    if whole_text["Q"] == "included":
        facts["Q"] = "Dalen would vote no on the quarterly summary alone."
    return facts


def day25_overlap(whole_text, a1, a2, portal_open):
    """Evaluate Day 25 operational overlap from the three independent premises."""
    if whole_text["D"] != "omitted":
        return "not_applicable"
    premises = (a1, a2, portal_open)
    if any(value is not None and type(value) is not bool for value in premises):
        raise ValueError("Each premise must be True, False or None")
    if any(value is False for value in premises):
        return "false"
    if any(value is None for value in premises):
        return "open"
    return "holds"


def summary(blank=True):
    """Enumerate the two procedures for this choice of menu."""
    menu = coherent_menu()
    if not blank:
        menu = [t for t in menu if any(v != "omitted" for v in t.values())]
    by_reservation = {}
    for mode in RESERVATION_MODES:
        surviving = surviving_texts(PARTIES, mode, menu)
        blocking = minimal_blocking_groups(mode, PARTIES, menu)
        drop_one = {
            party: len(
                surviving_texts(
                    tuple(p for p in PARTIES if p != party), mode, menu
                )
            )
            for party in PARTIES
        }
        by_reservation[mode] = {
            "surviving_count": len(surviving),
            "surviving_texts": surviving,
            "minimal_blocking_groups": [list(g) for g in blocking],
            "drop_one_counts": drop_one,
            "separate_statements": [separate_statements(t) for t in surviving],
        }

    base_texts = by_reservation["allowed"]["surviving_texts"]
    day25_cases = {
        "all_three_confirmed": [day25_overlap(t, True, True, True) for t in base_texts],
        "portal_opens_on_Day_31": [
            day25_overlap(t, True, True, False) for t in base_texts
        ],
        "Breva_unstated": [day25_overlap(t, True, None, True) for t in base_texts],
    }

    return {
        "blank": blank,
        "total_combinations": prod(map(len, DOMAINS.values())),
        "coherent_menu_size": len(menu),
        "by_reservation": by_reservation,
        "day25_cases": day25_cases,
    }


def format_text(whole_text):
    return ", ".join(f"{slot}={whole_text[slot]}" for slot in SLOTS)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--nonempty", action="store_true", help="Require at least one clause")
    args = parser.parse_args()
    report = summary(not args.nonempty)
    if args.json:
        print(json.dumps(report, indent=2))
        return
    print(f"Drafts under consideration    {report['coherent_menu_size']}")
    for mode, entry in report["by_reservation"].items():
        count = entry["surviving_count"]
        unit = "draft" if count == 1 else "drafts"
        print(f"\nReservations {mode}    {count} {unit} left")
        for text in entry["surviving_texts"]:
            print("  " + format_text(text))
            for fact in separate_statements(text).values():
                print("  " + fact)
        for group in entry["minimal_blocking_groups"]:
            print("  Refusals suffice from " + ", ".join(group))
    print("\nDay 25 when reservations are allowed")
    for case, statuses in report["day25_cases"].items():
        print("  " + case.replace("_", " ") + "    " + ", ".join(statuses))


if __name__ == "__main__":
    main()
