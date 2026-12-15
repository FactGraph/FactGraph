"""Build a numeric fixture. Strip text and the original question IDs before the leased tests."""
from prepare import cases
from households import glossary
from pathlib import Path

def records():
    blocks=Path('study/effects').read_text().strip().split('\n\n')
    assert len(blocks)==30
    for i,(block,row) in enumerate(zip(blocks,cases())):
        title,*lines=block.splitlines()
        assert title=='#'+row[0]
        yield i,row,[line.split('|') for line in lines]

def build():
    sources={l.split('\t')[0] for l in Path('study/sources.tsv').read_text().splitlines()}
    missing=set()
    values={}
    with open('study/claims','w') as out:
        shared={'precision'}
        print('&',file=out)
        for rule,_ in glossary():
            print(rule,file=out)
            shared.add(rule.split()[0][1:])
        for i,row,lines in records():
            print('#',i,file=out)
            names=shared.copy()
            for rule,desc in lines:
                assert desc.strip()
                op,*args=rule.split()
                if op[0] in '$:':
                    assert op[1:] not in names
                    if op[0]=='$':
                        ref,n,v=args
                        k=ref+'.'+op[1:]
                        assert values.setdefault(k,n)==n
                        if ref not in sources:missing.add(ref)
                    else:
                        for a in args:
                            if a not in names and a not in '+-/*<>' and a not in ['min','max','sqrt','ln']:float(a)
                    names.add(op[1:])
                else:
                    assert op[0] in '+-' and op[1] in 'HSCWF' and op[2] in '!~?'
                    for a in args:
                        if a not in names and a not in sources:missing.add(a)
                print(rule,file=out)
    print('Missing',sorted(missing))
    assert not missing
if __name__=='__main__':build()

def extra(file):
    for l in Path('study/'+file).read_text().splitlines():
        rule,desc=l.split('|')
        yield rule.split(),desc

if __name__=='__main__':
    with open('study/perturb','w') as out:
        for kind in ['joint','experiments']:
            for rule,desc in extra(kind):
                assert desc.strip()
                print(*rule,file=out)
