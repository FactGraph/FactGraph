"""Compare the inputs with the journal archive. Read only fields 1 through 11."""
from collections import defaultdict, Counter
from hashlib import sha256
from pathlib import Path

URL = ("https://journaldata.zbw.eu/dataset/0486bb9b-607f-42a1-8572-f0d17b5831c0/"
       "resource/b5f96395-6c6f-4921-9cc5-4042cbdb1c8d/download/mr-data.txt")
ARCHIVE = "2196f0cee1415fb376748901d26ce2b792956e5a229c7f84ae15a0e4d9daa317"


def journal(path):
    raw = Path(path).read_bytes()
    if sha256(raw).hexdigest() != ARCHIVE:
        raise ValueError(f"Check release at {URL}")
    return [tuple(map(int, line.split(maxsplit=11)[:11]))
            for line in raw.splitlines() if line.strip()]


def compare(records, published):
    groups = defaultdict(set)
    for record, row in zip(records, published, strict=True):
        person, question, choice, *levels = record
        if question < 1 or question in groups[person]:
            raise ValueError("Bad journal question index")
        groups[person].add(question)
        if (person, {3: "A", 4: "B"}[choice], *levels) != tuple(row):
            raise ValueError("Disagreement with journal record")
    return Counter(max(index) - len(index) for index in groups.values())


def check(release, source):
    import rdata
    from dutch import SHA256

    if sha256(Path(release).read_bytes()).hexdigest() != SHA256:
        raise ValueError("Wrong Train file")
    table = rdata.read_rda(release)["Train"]
    fields = ["id", "choice", "price_A", "time_A", "change_A", "comfort_A",
              "price_B", "time_B", "change_B", "comfort_B"]
    rows = table[fields].itertuples(index=False, name=None)
    gaps = compare(journal(source), rows)
    print(f"All {len(table)} rows agree on the ten common fields.")
    print("Missing indices up to the last observed index, people")
    for k in sorted(gaps):
        print(k, gaps[k])


if __name__ == "__main__":
    import sys
    check(*sys.argv[1:])
