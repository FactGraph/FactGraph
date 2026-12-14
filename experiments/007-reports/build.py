"""Render a self-contained reading exercise, with no browser code or telemetry."""
from pathlib import Path
from decimal import Decimal
from html import escape
import sys
from model import SOURCES,RATES,answers,check
from replay import check_rust,RUNNER,INF
here=Path(__file__).resolve().parent
names={'copy':'One guard', 'apart':'Independent', 'clock':'One clock', 'unknown':'Unknown'}
descriptions={
 'copy':'One guard made the judgment. Three clerks copied it faithfully.',
 'apart':'Three witnesses judged the time separately. Assume their errors are independent for both early and late arrivals.',
 'clock':'Three people copied the same gate clock. If the clock was slow, it could fool all three.',
 'unknown':'The reports could share a source. We can try a rate for each report, but we don’t know how their errors overlap.',
}
prompts={
 'copy':'Could we check the guard’s account against a separate record?',
 'apart':'What tells us they didn’t share a clock or compare notes?',
 'clock':'Who checked the gate clock against the clock that timed the alarm?',
 'unknown':'Where did each writer get the time?',
}
def control(name,key,label,on):
    return (f'<label><input type="radio" name="{name}" id="{name}-{key}" value="{key}"'
        +(' checked' if on else '')+f'><span>{escape(label)}</span></label>')
def draw(mode):
    # Three paths in every view. Written reports stay fixed as the origins change.
    independent=mode=='apart'
    color=(' class="uncertain"' if mode=='unknown' else '')
    separate=mode in ('apart','unknown')
    if separate:tops=['Witness A','Witness B','Witness C'] if independent else ['?','?','?']
    else:tops=['One guard' if mode=='copy' else 'Gate clock']
    def pin(x,label,kind='root'):
        return f'<span class="{kind}" style="left:{100*x/600:.4f}%">{escape(label)}</span>'
    paths=[]
    for x in (100,300,500):
        start=x if separate else 300
        paths.append(f'<path d="M{start} 20 C {start} 42 {x} 37 {x} 61 L {x} 102"/>')
    src=''.join(pin(x,name) for x,name in zip((100,300,500) if separate else [300],tops))
    if mode=='clock':
        src+=''.join(pin(x,'Reader '+label,'mid') for x,label in zip((100,300,500),'ABC'))
    return (f'<div class="variant {mode}"><div class="map" aria-hidden="true">'
            +f'<svg viewBox="0 0 600 102" preserveAspectRatio="none"{color}>'
            +''.join(paths)+'</svg>'+src+'</div>'
            +'<div class="records">'+''.join(f'<div><small>Report {k}</small>Before</div>' for k in 'ABC')
            +'</div><p class="caption">'+descriptions[mode]+'</p></div>')
def per_thousand(x):
    y=1000*x
    assert y.denominator==1
    return y.numerator
def line(title,counts):
    if isinstance(counts,tuple):
        lo,hi=map(per_thousand,counts)
        n=f'{lo}–{hi}'
        text=f'{lo} to {hi}'
    else:
        lo=hi=per_thousand(counts)
        n=text=str(lo)
    return (f'<div class="frequency"><span>{title}</span><div class="meter" aria-hidden="true">'
        +f'<div class="extent" style="width:{hi/10}%"></div><div class="sure" style="width:{lo/10}%"></div></div>'
        +f'<b aria-label="{text} of 1,000">{n}</b></div>')
def show(source,rate,status):
    kind,left,right,ratio=answers(source,rate)
    id=f'{source}-{rate or "na"}'
    assert (status[INF]=='Supported')==(kind=='point')
    a=f'<section class="reading" id="out-{id}" data-kind="{kind}">'
    if kind=='point':
        number=format(Decimal(ratio.numerator)/Decimal(ratio.denominator),'f')
        a+=(f'<div class="headline"><strong>{number}×</strong>'
           +'<p>Three “before” reports are <b>'+number+' times as likely</b> for an early arrival as for a late one.</p></div>')
    if kind=='range':
        low=left[0]/right[1]
        if low>1:
            times='twice' if low==2 else f'{low} times'
            detail=('Three “before” reports are <b>at least '+times+' as likely</b> for an early arrival as for a late one. The late count could be zero.')
        else:
            detail='These reports could favour <b>either timeline</b>. Each witness could be right 60% of the time and still share the same mistakes on late arrivals.'
        a+='<div class="headline"><h3>No single answer</h3><p>'+detail+'</p></div>'
    if kind=='no-rate':
        a+=('<div class="headline"><h3>No estimate</h3><p>All three reports say “before”. Nothing in those words tells us how often a source gets the timing wrong.</p></div>'
        +'<p class="blank">What would give us a defensible error rate for a case like this?</p>')
    else:
        a+='<div class="evidence"><h3>How often would we get these three reports?</h3>'
        a+='<p>Expected matches per 1,000 cases in each row</p>'
        a+=line('Van came before',left)+line('Van came after',right)
        if kind=='range':
            a+='<p class="formula">The pale part of each bar shows the range the missing information leaves open.</p>'
        else:
            leftn,rightn=map(per_thousand,(left,right))
            a+=f'<p class="formula">{leftn} ÷ {rightn} = {number}</p>'
        a+='</div>'
    a+=f'<p class="probe"><small>A useful question</small>{prompts[source]}</p></section>'
    return a
def workbook(destination, states):
    """Supply the exact arithmetic and inputs without shipping a native binary."""
    import csv, io, zipfile
    from replay import materialize
    from model import reversal
    table=io.StringIO(newline='')
    out=csv.writer(table)
    out.writerow(('source','accuracy_percent','result',
              'early_low_per_1000','early_high_per_1000',
              'late_low_per_1000','late_high_per_1000','likelihood_ratio'))
    report=[]
    for (source,rate),state in states.items():
        kind,left,right,ratio=answers(source,rate)
        def pair(value):
            if value is None: return ('','')
            if isinstance(value,tuple): return tuple(map(per_thousand,value))
            return (per_thousand(value),)*2
        out.writerow((names[source],rate,kind,*pair(left),*pair(right),
              str(Decimal(ratio.numerator)/Decimal(ratio.denominator)) if ratio else ''))
        report.append(f'{names[source]} / {str(rate)+"%" if rate else "No estimate"}')
        report.extend(f'  {k}   [{v}]' for k,v in state.items())
        report.append('')
    files={filename:(here/filename).read_bytes()
           for filename in ('README.md','replay.py','model.py','reports.graph')}
    files['answers.csv']=table.getvalue().encode()
    files['checks.txt']='\n'.join(report).encode()
    examples=io.StringIO(newline='')
    report_rows=csv.writer(examples)
    report_rows.writerow(('actual','report_a','report_b','report_c'))
    for truth,group in zip(('before','after'),reversal()):
        for row in group:
            report_rows.writerow((truth,*('before' if x else 'after' for x in row)))
    files['reversal.csv']=examples.getvalue().encode()
    for source in SOURCES:
        files[f'records/{source}.graph']=materialize(source).encode()
    with zipfile.ZipFile(destination/'three-reports.zip','w') as z:
        for filename,content in sorted(files.items()):
            z.writestr(zipfile.ZipInfo('three-reports/'+filename),content,zipfile.ZIP_DEFLATED)

def build(destination):
    check()
    states=check_rust(RUNNER)
    page=(here/'page.html').read_text()
    css=[]
    panels=[]
    for source in SOURCES:
        css.append(f'#case:has(#src-{source}:checked) .variant.{source}{{display:block}}')
        for r in RATES:
            selector=f'#case:has(#src-{source}:checked):has(#rate-{r or "na"}:checked) #out-{source}-{r or "na"}'
            css.append(selector+'{display:block}')
            panels.append(show(source,r,states[source,r]))
    parts={
        '@STYLE@':(here/'page.css').read_text(),
        '@SWITCH@':'\n'.join(css),
        '@SOURCES@':''.join(control('src',s,names[s],s=='copy') for s in SOURCES),
        '@RATES@':''.join(control('rate',r or 'na',str(r)+'%' if r else 'No estimate',r==80) for r in (60,80,90,None)),
        '@DIAGRAMS@':''.join(draw(s) for s in SOURCES),
        '@RESULTS@':''.join(panels),
    }
    for key,value in parts.items():
        assert page.count(key)==1,key
        page=page.replace(key,value)
    assert '<script' not in page.lower() and 'javascript:' not in page.lower()
    destination.mkdir(exist_ok=True,parents=True)
    (destination/'index.html').write_text(page)
    workbook(destination,states)
if __name__=='__main__':
    build(Path(sys.argv[1]))
