"""Write the local guide and policy traces from the validated native run."""
from pathlib import Path
from collections import Counter
import re,sys
from decimal import Decimal as D
from compile import extra, records
from check import read,revised,derive,inputs,answer,families
from check_screen import screen
from robust import vintage,classes
from households import labels
root=Path('study')
refs={k:(url,t) for k,url,t in (l.split('\t') for l in (root/'sources.tsv').read_text().splitlines())}
def cite(k):return f'[{k}](<{refs[k][0]}>)'
def linked(s):return re.sub(r'\[([a-z0-9]+)\]',lambda m:cite(m[1]),s)
def fmt(v):
    if v==0:return '0'
    if abs(v)<D('0.0001'):return f'{float(v):.4g}'
    return f'{v:,.4f}'.rstrip('0').rstrip('.')
def write(name,rows):
    path=root/name
    path.parent.mkdir(exist_ok=True)
    path.write_text('\n'.join(rows).strip()+'\n')
names={'agree':'Strongly disagree|Somewhat disagree|Neutral|Somewhat agree|Strongly agree',
       'amount':'Much less|Somewhat less|About the same as now|Somewhat more|Much more',
       'number':'Many fewer|Somewhat fewer|About the same as now|Somewhat more|Many more',
       'level':'Much lower|Somewhat lower|About the same as now|Somewhat higher|Much higher'}
def label(a,scale):return "Don't know" if a=='X' else names[scale].split('|')['ABCDE'.index(a)]
priorities={'H':'Serious harm or deprivation','S':'Standing and proportionality','C':'Care and capabilities','W':'Other welfare','F':'Resources and delivery'}
def explain_vote(active,rs):
    log=[]
    for k,name in priorities.items():
        matched=[(n,r) for n,r in enumerate(rs) if r[1]==k and n in active]
        signs={r[0] for _,r in matched}
        if signs:
            line=name+(' (reason ' if len(matched)==1 else ' (reasons ')+', '.join(str(n) for n,_ in matched)+')'
            if len(signs)==1:
                return ' '.join(log+[line+(' favours the proposal.' if '+' in signs else ' weighs against it.')])
            if all(r[2]!='!' for _,r in matched):
                return ' '.join(log+[line+' is unresolved. Both sides depend on contested assumptions. I stop at X.'])
            log.append(line+' is split. I count the claims as a tie here.')
    return ' '.join(log+['No lower priority breaks the tie.']) if log else 'No active reason.'
def counts(c):return ', '.join(f'{k} × {c[k]}' for k in sorted(c))
def as_table(header,rows):
    return ['| '+' | '.join(header)+' |','|'+'---|'*len(header)]+['| '+' | '.join(row)+' |' for row in rows]+['']
def infix(args):
    stack=[]
    for t in args:
        if t in ['sqrt','ln']:stack.append(t+'('+stack.pop()+')')
        elif t in ['min','max']:
            b=stack.pop()
            stack.append(t+'('+stack.pop()+', '+b+')')
        elif t in ['>','<','+','-','*','/']:
            b=stack.pop()
            stack.append('('+stack.pop()+' '+t+' '+b+')')
        else:stack.append(t)
    assert len(stack)==1
    return stack[0]
def build(file):
    nodes,kinds,runs,edits=read(file)
    probes,bundles=inputs()
    revisions=revised(file)
    old=vintage(file)
    texts={k:tuple(map(linked,t)) for k,*t in (r.split('|') for r in (root/'interpretations').read_text().splitlines())}
    assert len(texts)==30
    tags={rule[1]:desc for rule,desc in extra('experiments')}
    home,home_nodes=screen()
    first={l.split()[0]:l.split()[1] for l in (root/'second-check.txt').read_text().splitlines() if l[:3].isdigit()}
    answer_rows=[]
    summary=['# Thirty decisions in Aotearoa New Zealand','',
             'My answers use the public evidence available at the supplied survey version on 3 November 2026 at 09:53 NZDT. The numbers at left are the private input IDs. Open a topic for the strongest objection, my test for changing course and the supporting calculation. The first column of letters preserves the initial scoring rule at `9270613`. The final choices use the [priority rule](README.md#how-i-decided). No party or survey comparison entered the study.','',
             'I could defend a hold on annual defence spending. I could not determine whether to increase or decrease total immigration or public service staffing. Those two Xs have different causes. One lacks a specified mix of people and places. The other lacks a measure of output per marginal employee.','']
    result=['id\tscale\tanswer\tlabel\tactive_argument_ids']
    for i,(q,scale,cats,h,sources,metric,paths),lines in records():
        title=h[1]
        takeaway,contra,account=texts[q]
        code,basis=runs['central'][i]
        word=label(code,scale)
        before,score,_,pressure,measure=old['base',i]
        answer_rows.append([f'[{q} · {title}](traces/{q}.md)',before,f'**{code}** {word}',takeaway])
        result.append(f'{q}\t{scale}\t{code}\t{word}\t{basis}')
        active=set(int(j) for j in basis.split(',') if j)
        reasons=[(rule.split(),desc) for rule,desc in lines if rule[0] in '+-']
        rules=[xs[0] for xs,_ in reasons]
        trail=explain_vote(active,rules)
        scale_rule=('The direction also survives the standing and care checks without tentative premises. A maintained standing or harm objection supports the strong grade.' if code in 'AE' else 'I can defend a direction at this margin. The evidence does not specify a large further change.' if scale!='agree' and code in 'BD' else 'I do not clear all the tests for strong agreement or disagreement.' if code in 'BD' else '')
        scope=h[2]
        if q=='009':scope='Hold the annual level in real terms while current commitments are assessed. Distinguish the current flow from every future year of the published plan.'
        article=[f'# {q} · {title}','',f'**{code} · {word}** on the {scale} scale. [All choices](../guide.md) · [Method](../README.md) · [Joint effects](../connections.md)','',
                 takeaway,'','## What the choice covers','',scope,'','**Alternative reading**','',h[3],'',
                 '## Strongest objection','',contra,'','## Why I chose this answer','',account,'',trail+' '+scale_rule if scale_rule else trail,'','**What would change my mind**','',h[4],'',
                 '## Observations and calculations','',
                 f'Native row `{i}`. Names below expand to `case{i}.name` for effects and `obs.source.name` for inputs. Source keys open the original records. Values are rounded for display. The edited values include counterfactuals and boundary tests. See [every edit](../edits.tsv) for a classification.','']
        observations=[]
        effects=[]
        scenarios=[]
        ids=set()
        keys=set()
        depkeys=set()
        for rule,desc in lines:
            k,*args=rule.split()
            token=k[1:]
            if k[0]=='$':
                source,x,y=args
                keys.add(token)
                ids.add(source)
                key='obs.'+source+'.'+token
                depkeys.add(key)
                observations.append([f'`{token}` · '+cite(source),fmt(D(x)),fmt(D(y)),desc])
                diffs=[n.split('.')[1]+' → '+fmt(v) for n,v in edits[key].items() if n.startswith(f'case{i}.')]
                scenarios.append([token,classes(key,D(y)),', '.join(diffs) or 'No further calculation in this case',runs['edit.'+key][i][0]])
            if k[0]==':':
                keys.add(token)
                name=f'case{i}.{token}'
                depkeys.add(name)
                effects.append([f'`{token}`',f'`{infix(args)}`',fmt(nodes[name]),desc])
        article+=as_table(['Input','Used','Edit','Meaning'],observations)
        article+=as_table(['Effect','Formula','Value','Interpretation'],effects)
        article+=['## Reasons and dependencies','',
                  'A plus favours the proposition or a higher level. A minus opposes it. Every source on a route must be available. Every numerical condition must be positive. A separate bridge assumption connects those observations to the judgement. The last column withdraws that bridge alone.','']
        argument_rows=[]
        home_used=set()
        for j,((k,*args),desc) in enumerate(reasons):
            links=[]
            for arg in args:
                if arg in keys:links.append(f'`{arg}`')
                elif arg in home:
                    links.append(f'[{arg}](../targeting.md) = {fmt(home[arg])}')
                    ids.add('annual0')
                    home_used.add(arg)
                else:
                    ids.add(arg)
                    links.append(cite(arg))
            role={'!':'maintained','~':'tentative','?':'rival only'}[k[2]]
            why=f'{j} · {k[0]}{k[1]} · '+role+(' · active' if j in active else ' · off')
            after=runs[f'without.case{i}.argument{j}.bridge'][i][0]
            argument_rows.append([why,' + '.join(links),desc,after])
        article+=as_table(['Reason','Depends on','Bridge to the decision','Without'],argument_rows)
        article+=['## Attempts to overturn the answer','']
        order='central direct rival standing care benefit fiscal'.split()
        article+=as_table(['Central','Maintained only','Rival','Standing first','Care first','Welfare first','Resources first'],[[runs[t][i][0] for t in order]])
        article+=['If every highest-tier conflict forced a decision of X I would get **'+runs['defer'][i][0]+'**. If even the tentative conflicts counted as balanced I would get **'+runs['offset'][i][0]+'**.','']
        article+=['Across all 120 strict priority orders the letters were '+counts(Counter(row[i][0] for k,row in runs.items() if k.startswith('rank.')))+'. I have no probability distribution over those orders. Removing each priority in turn gives '+', '.join(k+' → '+runs['without.principle.'+k][i][0] for k in priorities)+'.','']
        article+=as_table(['Edited input','Test','Recomputed values in this case','Letter'],scenarios)
        multi=[]
        for s in probes:
            new=[k.split('.')[1]+' → '+fmt(v) for k,v in revisions[s].items() if k.startswith(f'case{i}.')]
            if new or depkeys.intersection(probes[s]):
                multi.append([s,tags[s],', '.join(new) or 'Inputs only',runs['probe.'+s][i][0]])
        if multi:article+=as_table(['Probe','Purpose','Effects','Letter'],multi)
        article+=['**One report withdrawn at a time**','',', '.join(cite(k)+' → '+runs['drop.'+k][i][0] for k in sorted(ids))+'.','']
        coupled=[k+' → '+runs['family.'+k][i][0] for k,v in families.items() if ids.intersection(v.split())]
        coupled.extend(k+' → '+runs['bundle.'+k][i][0] for k,v in bundles.items() if any(x.startswith(f'case{i}.') for x in v))
        if coupled:article+=['The relevant joint withdrawals in the [audit](../audit.md) give '+', '.join(coupled)+'.','']
        article+=['## Evidence from the first replay','',
                  'These are the records and working hypotheses behind the initial score. Dates may denote the observation period. [Corrections and exclusions](../audit.md) take precedence. The final reasons above can reject these earlier judgements.','']
        firstids=[]
        for j,(info,txt) in enumerate(sources):
            src,when=info[1:].split(' ',1)
            firstids.append(src)
            article+=['* '+chr(97+j)+' · '+cite(src)+' · '+when+' · '+txt]
        a,op,x,y,cmp,z=metric[0][1:].split()
        article+=['',f'The initial discriminator used {a}. {metric[1]} came to {fmt(measure)} (`{op} {x} {y}`, gate `{cmp} {z}`). '+metric[2],'',
                  f'Initial grade **{before}** at score {fmt(score)}. The first ordinal run gave **{first[q]}**. The first model’s price stress was {fmt(pressure)} income points. See [threshold tests](../thresholds.tsv). Each row below shows the original signed judgements. An asterisk required the discriminator.','']
        rows=[]
        for j,(route,near,future,other) in enumerate(paths):
            k,x,y,z=route.split()
            rows.append([['Outcome','Agency','Distribution','Spillover','Budget','Delivery'][j]+' · `'+k+'`',x+' · '+near,y+' · '+future,z+' · '+other])
        article+=as_table(['First model','Near','Later','Rival'],rows)
        write('traces/'+q+'.md',article)
    summary+=as_table(['Topic','First','Final','Pivotal consideration'],answer_rows)
    summary+=['[Reproduction and decision rule](README.md) · [Household tests](targeting.md) · [Connections](connections.md) · [Evidence by question](coverage.md) · [Combined withdrawals](combinations.md) · [Verification and limits](audit.md) · [Machine-readable answers](answers.tsv)']
    write('guide.md',summary)
    write('answers.tsv',result)
if __name__=='__main__':build(sys.argv[1])
