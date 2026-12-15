"""Validate the private scale key locally. Export only numeric rules and public source handles."""
from pathlib import Path
import hashlib,re

def cases():
    key=[tuple(line.split("\t")) for line in Path("study/scales.tsv").read_text().splitlines()[1:]]
    if Path("study-input/questions.txt").is_file():
        raw=Path('study-input/questions.txt').read_bytes()
        assert hashlib.sha256(raw).hexdigest()=='8e5415ec6fed809e7152b1ce05e354d0031522feddda0b63d3ec62581f1638a8'
        assert key==re.findall(r'^Q(\d+) \[(\w+)\]',raw.decode(),re.M)
    items=[]
    for block in Path('study/cases').read_text().strip().split('\n\n'):
        lines=[l.split('|') for l in block.splitlines()]
        h,*rest=lines
        number,scale,categories=h[0][1:].split()
        assert len(h)==5 and (number,scale)==key[len(items)]
        refs,metric,reasons=rest[:-7],rest[-7],rest[-6:]
        assert all(len(l)==2 and l[0].startswith('@') for l in refs)
        assert len(metric)==3 and metric[0].startswith('=')
        assert all(len(l)==4 for l in reasons)
        assert set(''.join(l[0].split()[0] for l in reasons).replace('*',''))==set('abcdef'[:len(refs)])
        items.append((number,scale,categories,h,refs,metric,reasons))
    assert len(key)==len(items)==30
    return items

# Shared capacity mechanisms. The same shock switches the linked channels together.
links={
 'teaching':'072 019 017 012 014',
 'recognition':'072 073 067 025',
 'screening':'053 054 051 038',
 'housing':'059 046 034 051 090 048 081',
 'care':'039 041 061 059',
 'earnings':'083 081 087 055 058 014',
 'transport':'022 095 025 090 009',
 'discretion':'010 059 064 017 053 025 067',
}
def prepare():
    src=dict((l.split('\t')[0],l.split('\t')[1]) for l in Path('study/sources.tsv').read_text().splitlines())
    with open('study/rules','w') as out:
        for i,(q,scale,cats,h,refs,m,rs) in enumerate(cases()):
            ids=[r[0][1:].split()[0] for r in refs]
            assert all(src[k].startswith('https://') for k in ids)
            print(i,scale,cats,','.join(ids),','.join(k for k,v in links.items() if q in v.split()),m[0][1:],*(r[0] for r in rs),file=out)
if __name__=='__main__':prepare()
