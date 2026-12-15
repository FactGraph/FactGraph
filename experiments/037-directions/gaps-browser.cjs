"use strict";
const assert = require("node:assert/strict");
const {readFileSync} = require("node:fs");
const {reference} = require("./gaps.cjs");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/between-the-marks/";
const faults = process.argv.includes("--faults");
const ref = reference();

function inspect({ref,fault,all}) {
  const get = id => document.getElementById(id);
  const text = id => get(id).textContent;
  const need = (ok,label) => { if (!ok) throw Error(label); };
  function visible(el) {
    if (!el.getClientRects().length) return false;
    for (; el; el=el.parentElement) {
      const style = getComputedStyle(el);
      if (style.visibility==="hidden" || !+style.opacity) return false;
    }
    return true;
  }
  const button = (name,n) => document.querySelector('button[data-'+name+'="'+n+'"]');
  const selected = (name,n) => need(button(name,n).getAttribute("aria-pressed")==="true","selection");
  const choose = (name,n) => button(name,n).click();
  const csv = () => decodeURIComponent(get("csv").getAttribute("href").split(",")[1]);
  const close = (a,b) => Math.abs(a-b)<1e-4;
  const moved = node => node.transform.baseVal.getItem(0).matrix;
  const number = x => Number(x);
  const displayed = id => Number(text(id));
  function checkLine(gap,stage) {
    const side = [...get("dots").children].map(dot =>
      [number(dot.getAttribute("cx")),number(dot.getAttribute("cy"))]);
    const line = moved(get("boundary")).e, x = moved(get("x"));
    const a = side[0], p = side[gap], q = side[gap+1], z = side[5];
    const at = (u,v) => u[1]+(v[1]-u[1])*(x.e-u[0])/(v[0]-u[0]);
    need(visible(get("x")) && visible(get("boundary")) && visible(get("chords")) &&
      visible(get("lit")),"missing crossing");
    need([...get("dots").children].every(visible) && side.length===6,"missing dot");
    need(get("chords").getAttribute("d")==="M"+a.join(" ")+"L"+q.join(" ")+"M"+p.join(" ")+"L"+z.join(" "),"wrong chords");
    need(p[0]<x.e && x.e<q[0] && close(at(a,q),x.f) && close(at(p,z),x.f),"missed intersection");
    need(close(number(get("lit").getAttribute("width")),line),"wrong shading");
    need(stage===0 ? close(line,q[0]) : stage===1 ? close(line,x.e) : p[0]<line && line<x.e,
      "wrong gap position");
    need([...get("dots").children].every((d,i) => d.classList.contains("in")===(i<=gap)),"dot colour");
    need(get("measure").dataset.stage===String(stage),"chart state");
  }

  function checkCSV(gap,stage) {
    const rows = csv().trim().split(/\r?\n/).map(row=>row.split(","));
    need(rows.length===45 && rows.every(row => row.length===158),"CSV dimensions");
    need(rows[0].slice(2).every((n,j) => +n===j+1),"CSV columns");
    for (let i=0; i<=21; i++) for (let j=0; j<2; j++) {
      const s = j ? stage : 0;
      const bits = i===21 ? ref.gaps[gap-1].variants[s] : ref.marks[i];
      const row = rows[2*i+j+1];
      need(row[0]===(i===21?"X":String(i+1)) && row[1]===["original","through","past"][s],"CSV labels");
      need(row.slice(2).join(",")===bits.join(","),"CSV values");
    }
  }

  get("audit").open = true;
  need(visible(get("csv")),"download");
  let tested = 0;
  for (const i of [2,1,3]) for (const stage of [1,2,0]) {
    choose("gap",i);
    choose("stage",stage);
    selected("gap",i);
    selected("stage",stage);
    if (i===2 && stage===1) {
      if (fault==="count") get("hits").textContent="48";
      if (fault==="mark") get("exact").textContent="20 of 21";
      if (fault==="hide") get("x").style.display="none";
      if (fault==="shade") get("lit").setAttribute("width","400");
      if (fault==="file") get("csv").href = "data:text/csv,"+
        encodeURIComponent(csv().replace(/through,([01])/, (_,b)=>"through,"+(1-Number(b))));
      if (fault==="copies") document.querySelector(".breakdown tbody tr:nth-child(3) td:last-child").textContent="10";
    }
    const {moved:j,variants} = ref.gaps[i-1];
    const expected = variants[stage].reduce((a,b)=>a+b);
    const w = i===2 ? 2 : 1;
    need(visible(get("hits")) && displayed("hits")===expected && displayed("after")===expected,"count at X");
    need(text("exact")==="21 of 21" && displayed("delta")===0 && visible(get("exact")) && visible(get("delta")),"marked answers");
    need(text("at")==="Gap "+i+"–"+(i+1)+" · rule "+(j+1)+" of 156","gap and rule");
    need(text("verdict").includes(["scores one","on the line","outside the shading"][stage]),"tie explanation");
    const table = [...document.querySelectorAll(".breakdown tbody tr")].map(tr => {
      need(visible(tr.cells[2]),"hidden breakdown");
      return [tr.cells[1],tr.cells[2]].map(c=>+c.textContent);
    });
    need(table.flat().join()===[8-w,8-w,16,16,8+w,8+w-(stage?1:0),16,16,0,0].join(),"breakdown");
    checkLine(i,stage);
    checkCSV(i,stage);
    tested++;
  }
  choose("stage",2);
  get("reset").click();
  selected("stage",0);
  selected("gap",2);
  checkLine(2,0);
  checkCSV(2,0);
  need(displayed("hits")===48 && displayed("after")===48,"reset");

  const levels = all ? Array.from({length:128},(_,i)=>i+1) : [1,8,32,33,65,128];
  for (const i of levels) {
    get("levels").value=i;
    get("levels").dispatchEvent(new Event("input",{bubbles:true}));
    if (i===33 && fault==="budget") get("ratio").textContent="4.995";
    selected("extra",0);
    for (const more of [0,2,3]) {
      const l=BigInt(i), b=l+BigInt(more);
      const div=b*(l+14n)+2n*l+4n, num=3n*(div+b*l), mul=2n**(l-1n);
      if (more) choose("extra",more);
      selected("extra",more);
      need(+button("extra",more).textContent===i+more,"group count");
      const rounded = (Number((num*2000n+div)/(div*2n))/1000).toFixed(3);
      need(displayed("level")===i && text("depth")===(div*mul).toLocaleString("en-US") &&
        text("forced")===(num*mul).toLocaleString("en-US"),"large counts");
      need(text("ratio")===rounded && visible(get("ratio")) &&
        text("budget").includes(num>5n*div ? "more than five" : num===5n*div ? "exactly five" : "open"),"budget");
      need(Math.abs(parseFloat(get("needle").style.left)-100*i*(i+more)/Number(div))<.0001,"ratio marker");
      if (i===128 || i===33) {
        const right = document.documentElement.clientWidth;
        for (const id of ["measure","sketch","scale","forced","depth","audit","verdict"]) {
          const el=get(id), rect=el.getBoundingClientRect();
          need(rect.left>=-1 && rect.right<=right+1 && el.scrollWidth<=el.clientWidth+1,"overflow "+id);
        }
      }
    }
  }
  return [tested,levels.length*3];
}

const errors = [];
(async()=>{
  const browser = await driver.launch({headless:true});
  try {
    for (const width of [320,390,834,1280]) {
      const page = await browser.newPage({viewport:{width,height:900}});
      page.on("pageerror",e=>errors.push(e.message));
      await page.goto(url);
      await page.evaluate(()=>document.fonts.ready);
      assert.equal(await page.title(),"Between the marks · FactGraph");
      const press=async label=>page.getByRole("button",{name:label,exact:true}).click({timeout:5000});
      await press("Through X");
      assert.equal(await page.locator("#hits").textContent(),"47");
      await page.locator("#audit summary").click();
      await press("32");
      assert.equal(await page.locator("#ratio").textContent(),"4.995");
      await press("34 groups");
      assert.equal(await page.locator("#ratio").textContent(),"5.000");
      await press("35 groups");
      assert.equal(await page.locator("#ratio").textContent(),"5.002");
      await page.locator("#levels").press("ArrowRight");
      assert.equal(await page.locator("#ratio").textContent(),"5.015");
      if (width===1280) {
        const event = page.waitForEvent("download",{timeout:6000});
        await page.click("#csv");
        const download = await event;
        assert.equal(download.suggestedFilename(),"gap-2-3-through.csv");
        const actual=readFileSync(await download.path(),"utf8");
        assert.equal(actual,await page.locator("#csv").evaluate(el=>decodeURIComponent(el.href.split(",")[1])));
      }
      const result=await page.evaluate(inspect,{ref,all:width===1280});
      console.log(engine,width,"checked",result[0],"states and",result[1],"parameter pairs");
      if (faults && width===1280) {
        const cases={count:"count at X",mark:"marked answers",hide:"missing crossing",shade:"wrong shading",
          file:"CSV values",copies:"breakdown",budget:"budget"};
        for (const [fault,reason] of Object.entries(cases)) {
          await page.reload();
          await assert.rejects(page.evaluate(inspect,{ref,fault}),new RegExp(reason));
        }
        console.log("Rejected",Object.keys(cases).length,"display and download changes");
      }
      await page.close();
    }
    const page=await browser.newPage({javaScriptEnabled:false,viewport:{width:320,height:870}});
    await page.goto(url);
    assert.ok(await page.locator("#sketch").isVisible());
    assert.ok(!await page.locator("#controls").isVisible());
    assert.ok(!await page.locator("#levels").isVisible());
    assert.ok((await page.locator("#measure noscript").textContent()).includes("47"));
    assert.deepEqual(errors,[]);
  } finally { await browser.close(); }
})().catch(e=>{ console.error(e); process.exitCode=1; });
