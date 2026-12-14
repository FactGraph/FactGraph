"""Check the structural preconditions for all screens with FactGraph.

The model has no file or network dependencies. The optional Rust check uses
the project's existing example reader, which prints the status of each claim.
"""
from pathlib import Path
import re, subprocess, tempfile,sys
from model import SOURCES, RATES, answers, check

DIR=Path(__file__).resolve().parent
RUNNER=DIR.parents[1]/'target/debug/examples/rehearsal_graph'
ORG='A model for how the reports depend on one another is specified'
INF='A single likelihood ratio is licensed by this model'
RATE='The rate applies separately before and after'
PRIOR='The van actually arrived before the alarm'
KEEP='All reports were kept regardless of the answer'
ERROR='No copy or transcription errors'
SPLIT='Exclude exact ties with the alarm'
AGREE='The three reports agree'
FACTS='Marginal error rates are available'
LINK='Check the relationship between the reports'
TEST='Check the proposed error rate'
CHOICES={
    'copy':('All three entries come from one guard',),
    'clock':('All three use the gate clock alone', 'All compare against the same fixed alarm time'),
    'apart':('Three people made their own judgments',
             'Their errors are mutually independent given either arrival time'),
    'unknown':(),
}
def materialize(source):
    # The stated assumption about the rate is separate from its numerical value.
    # The reader uses withdrawals to toggle the assumption and any other input.
    desc=['claim | '+ORG]
    for a in CHOICES[source]:
        desc.append('assumption | '+a)
    if CHOICES[source]:
        desc.append('support | '+ORG+' | '+' ; '.join(CHOICES[source]))
    return (DIR/'reports.graph').read_text().replace('{{ORIGIN}}','\n'.join(desc))

def read(runner,record,without=()):
    flags=[word for name in without for word in ('--without',name)]
    result=subprocess.check_output([runner,record,*flags],text=True)
    if without:result=result.split('\nWithout: ',1)[1]
    d={k:v for v,k in re.findall(r'^  \[(\w+)\] (.+)$',result,re.MULTILINE)}
    assert d[PRIOR]==d['A verdict follows']=='Open'
    return d

def check_rust(runner):
    states={}
    withdrawals=0
    with tempfile.TemporaryDirectory() as td:
        for source in SOURCES:
            record=Path(td)/(source+'.graph')
            record.write_text(materialize(source))
            known=bool(CHOICES[source])
            for r in RATES:
                d=read(runner,record,[] if r else [RATE])
                kind,a,b,ratio=answers(source,r)
                assert d[AGREE]=='Supported'
                assert (d[LINK]=='Closed')==known
                assert (d[TEST]=='Closed')==(r is not None)
                assert (d[FACTS]=='Supported')==(kind in ('range','point'))
                assert (d[INF]=='Supported')==(ratio is not None)==(kind=='point')
                states[(source,r)]=d
            for attack in [*CHOICES[source],RATE,KEEP,ERROR,SPLIT,
                           *('Report '+c+' says before' for c in 'ABC')]:
                d=read(runner,record,[attack])
                assert d[INF]=='Open', (source,attack,d)
                assert (d[AGREE]=='Open')==attack.startswith('Report ')
                if attack in CHOICES[source]:
                    assert d[LINK]=='Open' and d[TEST]=='Closed' and d[FACTS]=='Supported'
                if attack==RATE:
                    assert d[TEST]=='Open' and d[FACTS]=='Open'
                withdrawals+=1
    print(f'{len(states)} screen states. {withdrawals} single-premise withdrawals. No arrival finding or verdict.')
    return states

if __name__=='__main__':
    check()
    check_rust(Path(sys.argv[1]).resolve() if len(sys.argv)>1 else RUNNER)
