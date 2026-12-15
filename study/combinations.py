"""Exhaust the report subsets relevant to each central judgement in the exported DAG."""
from collections import Counter
from itertools import combinations
from check import answer, read, derive, families
from compile import records
from report import root, as_table, write, cite

def build(file):
    nodes, _, runs, _ = read(file)
    ancestors, kinds = {}, {}
    for line in file.read_text().splitlines():
        if line.startswith("N\t"):
            _, key, kind, _, up = line.split("\t")
            ancestors[key] = {key}.union(*(ancestors[k] for k in up.split(",") if k))
            kinds[key] = kind
    rows = []
    tests = 0
    outcomes = Counter()
    raw = ['id\tremoved\tanswer\tactive\tminimal_change']
    for i, (q, scale, *_), lines in records():
        central, active = runs["central"][i]
        reasons, _ = derive(i, lines)
        ancestry = [ancestors[f"case{i}.argument{j}"] for j in range(len(reasons))]
        report_sets = [{k for k in path if kinds[k]=="report"} for path in ancestry]
        used = [int(j) for j in active.split(",") if j]
        supports = sorted(set().union(*(report_sets[j] for j in used)))
        assert all(report_sets[j] for j in used)

        def rerun(dropped, mode="central"):
            surviving = [None if dropped & needed else r for r, needed in zip(reasons, report_sets)]
            return answer(surviving, scale, mode)
        for name, members in families.items():
            assert rerun(set(members.split())) == runs["family."+name][i]
        for k in supports:
            assert rerun({k}) == runs["drop."+k][i]
        assert rerun(set()) == runs["central"][i]
        assert rerun(set(supports)) == ("X","")
        assert rerun(set(), "rival") == runs["rival"][i]
        minimal = []
        for size in range(len(supports)+1):
            for group in combinations(supports, size):
                answer_now, basis = rerun(set(group))
                assert (answer_now,basis) == answer(derive(i,lines,drop=group)[0],scale,"central")
                tests += 1
                change = answer_now != central and not any(set(g).issubset(group) for g,_ in minimal)
                if change:
                    minimal.append((group, answer_now))
                raw.append('\t'.join((q, ','.join(group) or '-',answer_now,basis or '-',str(int(change)))))
        witness, first = minimal[0]
        outcomes['min'+str(len(witness))] += 1
        # Test how much of the answer is supplied by report interpretation alone.
        numeric = {j for j in used if any(kinds[k] in ('datum','effect','screen') for k in ancestry[j])}
        qualitative = answer([None if j in numeric else r for j,r in enumerate(reasons)],scale,"central")[0]
        # Permit the challengers to coexist with the central arguments. No new evidence is assumed.
        combined = answer([r.replace('?','~') if r else None for r in reasons],scale,"central")[0]
        outcomes['qualitative'] += int(qualitative!=central)
        outcomes['combined'] += int(combined!=central)
        outcomes['combinedX'] += int(combined=='X')
        outcomes['qualitativeX'] += int(qualitative=='X')
        outcomes['numeric'] += len(numeric)
        outcomes['all'] += len(used)
        rows.append([f'[{q}](traces/{q}.md)',central,str(len(supports)),str(len(minimal)),
                     ' + '.join(cite(k) for k in witness)+' → '+first,
                     str(len(numeric))+'/'+str(len(used)),qualitative,combined,runs['rival'][i][0]])
    print(tests, outcomes)
    write("subsets.tsv",raw)
    body = ['# How much support can disappear?', '',
            f'I tested all {tests:,} combinations of retained and missing report handles across the 30 cases. Each question uses only the reports that support its centrally active reasons. The empty withdrawal and the loss of all those reports are included. I do not assign chances to these combinations.', '',
            'I started from the exported native parent links. For each case, removing a set of report handles disables every reason with at least one of those ancestors. I applied the decision rule again in Python. As a check I also derived support directly from the case records for every combination. All central, relevant single-report and named family results agree with Rust. These additional combinations are an audit of the graph export. They are excluded from the native replay counts.', '',
            'A minimal loss changes the letter or its strength, and no proper subset of that loss does. The table gives a shortest example per question, breaking ties by source name. The count includes all minimal losses. Removing an additional source can reverse the effect. A source can support both sides. Two handles can also describe one study. Treat correlated losses together where appropriate. Losing evidence for a claim never proves its converse.', '',
            f'In {outcomes["min1"]} cases losing one report suffices. In {30-outcomes["min1"]} cases every single withdrawal leaves the grade intact. The [complete register](subsets.tsv) preserves all unchanged results. The references in the example column give the reports removed together.', '',
            '## Two different challenges', '',
            f'**Without numerical conditions** removes all centrally active reasons whose support includes a datum, effect or income screen. That removes {outcomes["numeric"]} of {outcomes["all"]} active reasons. The result changes on {outcomes["qualitative"]} questions. The column also removes logical coverage tests such as the existence of an applicant. Some surviving interpretations still draw on quantitative findings in prose. It measures reliance on the coded arithmetic and gates. Empirical evidence matters in both columns.', '',
            f'**Both** admits all supported rival reasons as tentative alongside the central ones. It changes {outcomes["combined"]} grades. **Rival** uses the native test that replaces the tentative central arguments. Keeping both sides visible can yield X. Some accounts are logically incompatible. I use this to test how I resolve disputes. It would be a mistake to forecast this combination.', '']
    body += as_table(["ID","Final","Reports","Minimal losses","Shortest example","Numerical / active","Without numerical conditions","Both","Rival"],rows)
    body += ["""## Where the single losses mislead

For [the income floor](traces/083.md), loss of the corrected NZ figures leaves a separate care argument intact. Loss of the Finnish trial leaves the hardship argument intact. Removing both changes D to B. Losing the US transfer estimate alongside the Finnish trial does the same. These are the only two minimal sets for this question.

For [school meals](traces/019.md), withdrawing the meal records alone can still leave the case against relying on an income screen. That safeguard disappears with the household evidence. For [assessments](traces/017.md), removing both the Norwegian comparison and the pooled classroom evidence gives B. Removing the Norwegian comparison and the teacher development trial instead gives X because the cost objection also loses support.

For [Te Tiriti](traces/067.md) the concession example and the separate argument for collective redress can each support more explicit duties. Losing the case and the Tribunal record together gives B. For [youth sanctions](traces/064.md) a defence of individual proportionality survives loss of the overseas studies. Taking away that reason and the evidence on later harm together leaves the claim for immediate protection. That B becomes D. It still does not establish the marginal value of harsher sentences.

## Why two strong answers can reverse

[Work visas](traces/054.md) and [move-on orders](traces/059.md) both go from A to D under the combined test. That is a warning about the meaning of strong. In the former case the challenger promotes a serious risk in some jobs to an argument for compulsory examination of every applicant. It has to show why equivalent evidence fails even for someone already educated in English. In the latter the challenger assumes safe placement for every affected sleeper in acute danger. The wording and current conditions give no such assurance. I retain the strong objections given the actual scope. The rule would overstate my confidence if read as a prediction across possible designs.

In [dentistry](traces/041.md) the displacement of urgent treatment is possible under the intended design. Accepting a severe version of it alongside the clinical benefit changes D to X. I would check urgent wait times and completion before scaling up. In [climate policy](traces/022.md) the result stays D when I merely add the leakage risk at the care level. If leakage really cancels the reductions, the higher-level harm argument also fails. Replacing the central assumptions in the rival test then gives B. These are different challenges.""", '']
    body += ['[Decisions](guide.md) · [Audit](audit.md) · [Full local register](subsets.tsv)']
    write("combinations.md",body)

if __name__ == "__main__":
    assert __debug__
    build(root / "replay.tsv")
