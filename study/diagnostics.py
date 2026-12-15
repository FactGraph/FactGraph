"""Write selected sensitivity results using the frozen node values."""
from report import *
from collections import defaultdict

def tables(file):
    node,_,runs,ed=read(file)
    v=revised(file)
    def table(key):
        return as_table(['Indicator','1','2','3','4','5'],[[labels[d]]+[fmt(node[f'home.{d}{j}'+key]) for j in range(1,6)] for d in labels])
    rows=['# Who does an income screen reach?','',
          'The sample is from the year to June 2025. I used '+cite('annual0')+' Table 13 and its ZIP codebook. The unit is the household. Income is annual equivalised disposable income. The bands end below $33,600, $47,900, $63,500 and $85,100. The fifth band has no upper limit. Quintiles of the underlying income distribution need not contain equal numbers of households.','',
          'The '+cite('empirical0')+' notice of 29 September identified a weighting error involving qualifications. It supplied some corrections and advised against using qualification breakdowns. I use its corrected national child and income figures separately. There was no replacement breakdown here in the notice. These estimates use the released table with its own weights. The joint HILS withdrawal removes this family.','',
          '## Prevalence in each band, percent','',
          'In every cell I divide adverse responses by all reported categories for that question and band. I combine crowded and severely crowded. I count only major dampness or mould. I treat “only just enough” as distinct from “not enough”. These are judgement calls. The 0 to 6 item is the bottom published life satisfaction band.','']
    rows+=table('rate')
    rows+=['## Responding households in thousands','',
           'I do not impose one denominator across different questions. The count of responses can differ because of missing data. The checks compare each column of counts summed over income bands to the published total within rounding.','']
    rows+=table('n')
    rows+=['## What if a programme reached every household below a cutoff?','',
           'The screen is a thought experiment. It is not a test of actual benefit eligibility. “Per case” divides all households offered coverage by the households reporting that outcome. It is an exposure ratio under equal costs. It cannot tell us who would take up care, whether they could be reached more cheaply another way or whether their outcome would change. The final column compares the two adverse rates.','']
    limits=[]
    for d in labels:
        for j in range(1,5):
            limits.append([labels[d],str(j)]+[fmt(node[f'home.{d}{j}'+k]) for k in ['reach','miss','cover','inside','outside','relative']])
    rows+=as_table(['Indicator','Through band','Reached (000)','Missed (000)','Covered %','Per case inside','Per case outside','Inside / outside prevalence'],limits)
    rows+=['A common income gradient fits five outcomes, but a fixed ranking by hardship does not. Food bank use and crowding are both slightly higher in band two than band one. These are descriptive differences. With sampling error I cannot order the bottom two bands on those outcomes.','',
           'Consider a single threshold at the end of band two. A programme trying to find households using food banks would have to cover roughly 8 households per reported case inside the screen and 43 outside. For low life satisfaction the analogous figures are about 4 and 6. Even a perfectly administered income screen would miss close to half the households reporting lower satisfaction. A caregiver’s health, a long trip to see friends and a missing accessible route can matter above any poverty line. This table has no measure of their causal shares.','',
           '## Overlap is missing','',
           'In thousands, the sum reporting inadequate income is '+fmt(node['home.cashtotal'])+' and the sum reporting food bank use is '+fmt(node['home.foodtotal'])+'. In each band either report may be nested inside the other. The sum of the larger counts gives a lower bound of '+fmt(node['home.distinct'])+' distinct reporting households. The sum of both gives an upper bound of '+fmt(node['home.either'])+'. No positive overlap is forced by these margins. An individual history could show whether a family receives support from relatives instead of a food bank. The table cannot.','',
           '## Checks against overstating precision','',
           'I used each of the 85 lower 95% count limits in turn. A perturbed count also changes the denominator. These are local sensitivity checks. The counts share weights and constrained totals, so the collection is not a set of plausible independent new releases. No letter changed. The intervals below span all one-cell edits of the second cutoff. They are not joint confidence intervals.','']
    ranges=[]
    for d in labels:
        out=[labels[d]]
        for k in ('cover','relative'):
            name=f'home.{d}2{k}'
            vals=[x.get(name,node[name]) for e,x in ed.items() if e.startswith('obs.annual0.') and e!='obs.annual0.rent']
            out.append(fmt(min(vals))+' to '+fmt(max(vals)))
        ranges.append(out)
    rows+=as_table(['Indicator','Capture %','Inside / outside'],ranges)
    rows+=['[Back to the guide](guide.md) · [Source cells](households.tsv) · [Compiled equations](claims) · [Independent grouping check](check_screen.py)']
    write('targeting.md',rows)
    rows=['# What a change of prior can and cannot do','',
          'Each reported interval supplies a working likelihood for its own setting. The estimand is a study contrast. For the ratio measures I work on log scales. I orient the bullying coefficient so that a reduction is positive. I use the adjusted published contrast in the Canadian trial, separately from a crude standard error check.','',
          '## Working model','',
          'Let the estimate be y with standard error s inferred from interval width divided by 3.92. Assume y conditional on θ has law N(θ, s²). Use the centred prior θ ~ N(0, s² / λ). The shared convention in the central run is λ = 1. Multiplying the two densities and completing the square gives posterior mean y / (1 + λ) and variance s² / (1 + λ). The lower 95% endpoint crosses zero at a positive additive bias of y − 1.96s√(1 + λ). A negative entry means the endpoint already fails.','',
          'The central prior gives zero the precision of one equally noisy contrary expectation. Its scale depends on the design and reported width. This choice lets me vary scepticism consistently. I did not elicit an external prior. The other settings give the prior almost no precision, 1/25 of the design precision, or four times the precision. I use them to test whether a claim requires a generous reading of the report.','',
          'These likelihoods ignore skew, study selection, design effects beyond the reported interval and publication bias. In particular the housing review can include evidence from the Canadian trial. The dental endpoints use overlapping participants. I never multiply them as independent experiments. No tail area is a probability that the policy will work here.','']
    summary=[]
    samples=[(5,'school','NZ attendance, days','hunger0'),(7,'upper','Strength, SD','phys2'),(8,'secure','Canadian stable housing, points','rehouse0'),(10,'stable','Housing review, log RR','rehouse1'),(11,'safe','Bullying package, −log OR','primarysex14'),(17,'access','Visits, points','dent0'),(17,'teeth','Less untreated decay, points','dent0')]
    for i,t,title,k in samples:
        def val(tail,scenario=''):
            key=f'case{i}.{t}'+tail
            return fmt(v[scenario].get(key,node[key]))
        summary.append([title+' '+cite(k),val('Error'),val('Mean'),val('Low')+' to '+val('High'),val('Bias'),*[val('Low',s) for s in ('nearFlat','broad','sceptical')]])
    rows+=as_table(['Contrast','s','Mean','Central interval','Bias margin','Low, λ≈0','Low, λ=.04','Low, λ=4'],summary)
    rows+=['I ask a narrower question than whether the point estimate is positive. For the housing, dental and school climate claims I require a positive lower endpoint to count this particular direction as empirical support. Where the issue is the absence of a demonstrated gain, the calculation checks whether zero remains tenable. These are burden-of-proof choices. A failed check leaves other reasons available. It cannot prove a true null.','',
           'Under strong scepticism the pooled housing retention route drops out, as does the combined clinical route for dental care. Under the broad prior the school-climate route becomes available. No grade changes in these three prior runs. The visit estimate is particularly fragile to differential state trends. In the central model roughly half a point of such bias would suffice. A much larger change would be needed to erase the one-year stable housing result on this calculation. Transporting either finding requires separate assumptions about people, the intervention and the comparator.','',
           '## First model of household prices','',
           'Each of the 169 group and category series contributes ten binary observations of annual June price growth above 3% from 2017 through 2026. The threshold is a planning convention. Condition on 2017. Compare an exchangeable Bernoulli sequence against a first-order Markov sequence with separate probabilities after a miss and a hit. Uniform initial model odds and independent Beta(1,1) priors within the two-state model express no initial preference. For a row with h hits and m misses the posterior is Beta(1+h,1+m). The marginal probability of the ordered row is h!m!/(h+m+1)!. Multiply the two row likelihoods within the Markov model. Mix the next predictions by normalised model evidence.','',
           'The Rust engine updates sequentially in log space. The separate Python check uses integrated factorials. The fit through 2025 predicts 2026. Mean Brier loss is 0.20931 for the mixture, 0.25024 for the exchangeable predictor, 0.43195 for simply repeating last year and 0.25 for a fair coin. These are one-year retrospective checks using the available release. The historical series and target were already public when I chose the model. They do not constitute a prospective validation. Common category price movements and overlapping household groups make an independent 169-trial interval inappropriate.','',
           'After incorporating 2026 I vary symmetric Beta shape from 0.5 to 2. No first-model letter moves. I also set the entire price adjustment to zero. The fare grade moves from B to C. That sensitivity came from the assumed importance of motor costs. It did not demonstrate an effect of removing fares.','',
           '[First checker](verify.py) · [Second checker](check.py) · [Policy cases](guide.md)']
    write('uncertainty.md',rows)
if __name__=='__main__':tables(sys.argv[1])

def reference_index(file):
    records_by_key=defaultdict(list)
    uses=defaultdict(set)
    for _,(q,_,_,_,sources,_,_),clauses in records():
        for rule,text in sources:
            k,period=rule[1:].split(' ',1)
            records_by_key[k].append(period+' · '+text)
            uses[k].add(q)
        for rule,_ in clauses:
            for k in rule.split()[1:]:
                if k in refs:uses[k].add(q)
    for row in (root/'locators').read_text().splitlines():
        k,v=row.split('|')
        assert k not in records_by_key
        records_by_key[k]=[v]
    assert set(records_by_key)==set(refs)
    for k,more in {'annual0':'083 019 046 081','natpub0':'083','dfscope1':'009','immid0':'051','stafftiming0':'038'}.items():
        uses[k].update(more.split())
    out=['# Source register','',
         'Each key opens the public record. Entries give an observation period, edition, release date or a locator where I could establish one. A year beside a live page need not be its posting date. For additional figures, see the linked policy input table. URLs identify sources rather than independent observations.','',
         'Some descriptions preserve an earlier reading used in the initial score. In particular, follow empirical0 for updated national income and child estimates, pay5 for the published trial, socialage0 for the housing count and vote26 for the current vote. Cross-check the timing cautions in the [audit](audit.md). No post-cutoff development is used as an outcome.','']
    for k in sorted(refs):
        where=' · '.join(f'[{q}](traces/{q}.md)' for q in sorted(uses[k])) or 'Shared calibration'
        out+=['### '+cite(k)+' · '+where,'',*['* '+s for s in dict.fromkeys(records_by_key[k])],'']
    write('references.md',out)
if __name__=='__main__':reference_index(sys.argv[1])

def coverage(file):
    nodes,kinds,runs,ed=read(file)
    matrix={q:(effect,design,missing) for q,effect,design,missing in [s.split('|') for s in (root/'identification').read_text().splitlines()]}
    assert len(matrix)==30
    rows=['# Identification and challenge coverage','',
          'Each row gives the effect I need for a complete causal account, the evidence I could use and the obstacle to identifying that effect. Counts show the number of withdrawals or single edits that changed the letter, including strength. A zero does not mean the estimate never moved. The same report can appear in several rows. Open the ID for the actual direction changes and remaining value choices.','']
    cells=[]
    for i,(q,scale,*_),lines in records():
        change=[s for s,r in runs.items() if r[i][0]!=runs['central'][i][0]]
        counts=[sum(s.startswith(k) for s in change) for k in ['drop.','without.case','edit.','family.','bundle.']]
        assert all(not s.startswith('without.case') or s.startswith('without.case'+str(i)+'.') for s in change)
        cells.append([f'[{q}](traces/{q}.md) '+runs['central'][i][0],*matrix[q],*[str(n) for n in counts]])
    rows+=as_table(['ID','Target','Available design','What remains open','Report','Bridge','Edit','Family','Bundle'],cells)
    rows+=['[All answers](guide.md) · [Evidence register](references.md) · [Audit](audit.md)']
    write('coverage.md',rows)
if __name__=='__main__':coverage(sys.argv[1])
