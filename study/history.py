"""Run the original ordinal law on its own cases. No access to a second checkout."""
from decimal import Decimal
from pathlib import Path

version='5196a895206ed5048ce207c2b9a74ce51a4a0df0'

def prior(path):
    return (Path('study/second')/path).read_text()

old={'__name__':'prior'}
exec(compile(prior('check.py'),'5196a89:study/check.py','exec'),old)
before=prior('effects').strip().split('\n\n')
derive=old['derive']
answer=old['answer']

def probe(q,name,values):
    i=next(i for i,b in enumerate(before) if b.startswith('#'+q+'\n'))
    for v in values:
        lines=[]
        for line in before[i].splitlines()[1:]:
            rule,description=line.split('|')
            k,*args=rule.split()
            if k=='$'+name:
                args[1]=str(v)
            lines.append((' '.join([k]+args),description))
        reasons,metrics=derive(i,lines)
        print(q,name,v,answer(reasons,'agree','central'),{k.split('.')[1]:str(x) for k,x in metrics.items() if k.startswith('case')})

if __name__=='__main__':
    probe('053','grants',[0,1,2,100,49120])
    probe('081','rent',['463.80','505.50'])
    probe('048','rent',['463.80','505.50'])
    from robust import classes
    from collections import Counter
    from prepare import cases
    tally={}
    contrasts={}
    for i,b in enumerate(before):
        q=b[1:4]
        lines=[l.split('|') for l in b.splitlines()[1:]]
        scale=cases()[i][1]
        a=answer(derive(i,lines)[0],scale,'central')[0]
        for key in derive(i,lines)[1]:
            if key.startswith('obs.'):
                reasons,new=derive(i,lines,key)
                r=answer(reasons,scale,'central')[0]
                contrasts[key]=(key,classes(key,new[key]),str(derive(i,lines)[1][key]),str(new[key]))
                if r!=a:tally.setdefault(key,[]).append((q,a,r))
    print('Changed',sum(map(len,tally.values())),'questions',len({x[0] for v in tally.values() for x in v}),'max per edit',max(map(len,tally.values())))

    with open('study/history-edits.tsv','w') as out:
        print('input','class','value','edited','letter changes',sep='\t',file=out)
        for k,row in sorted(contrasts.items()):
            print(*row,','.join(q+a+'>'+r for q,a,r in tally.get(k,[])) or '-',sep='\t',file=out)
    assert len(contrasts)==88 and sum(map(len,tally.values()))==31
