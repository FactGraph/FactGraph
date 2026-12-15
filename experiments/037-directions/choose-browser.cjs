"use strict";
// Use the paper CSVs as an independent reference, even against the deployed note.
const {readFileSync} = require("node:fs");
const {join} = require("node:path");
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/beyond-four-rays/";
const faults = process.argv.includes("--faults");

function reference(name) {
  return readFileSync(join(__dirname,"../../papers/beyond-four/"+name+".csv"),"ascii")
    .trim().split("\n").slice(1).map(row=>row.split(","));
}

function inspect({points,tests,fault,all}) {
  const get = id => document.getElementById(id);
  const text = id => get(id).textContent;
  const press = id => get(id).click();
  const need = (condition, reason) => { if (!condition) throw Error(reason); };
  const visible = id => {
    let el = get(id);
    if (!el.getClientRects().length || getComputedStyle(el).visibility !== "visible") return false;
    for (;el;el=el.parentElement) if (!+getComputedStyle(el).opacity) return false;
    return true;
  };
  const change = id => {
    get("choose").value = id;
    get("choose").dispatchEvent(new Event("input",{bubbles:true}));
  };
  const marks = ids => ids.map(i=>"M"+((i%46+.5)*15)+" "+((Math.floor(i/46)+.5)*15)+"h.01").join("");
  const place = i => "translate("+((i%46+.5)*15)+" "+((Math.floor(i/46)+.5)*15)+")";

  get("working").open = true;
  get("indexes").parentElement.open = true;
  const triples = points.map(row=>row.map(BigInt));
  const wanted = new Map();
  tests.forEach(([x,y,z],j)=>{
    const a = BigInt(x), b = BigInt(y), c = BigInt(z);
    const positive = [], negative = [];
    let best;
    const scores = triples.map(([u,v,w],i)=>{
      const s = a*u+b*v+c*w;
      if (s>0n) positive.push(i);
      else {
        need(s<0n,"zero at test");
        if (best===undefined || best<s) best=s;
        negative.push(i);
      }
      return s;
    });
    need(positive.length===310 && negative.length===932,"bad paper test");
    for (const i of positive) if (!wanted.has(i)) wanted.set(i,{j,positive,negative,best,s:scores[i]});
  });
  need(wanted.size===1242,"no witness");
  for (const i of (all ? [...wanted.keys()] : [1,26,23,45,895,1241,0])) {
    change(i+1);
    const {j,positive,negative,best,s} = wanted.get(i);
    const others = positive.filter(id=>id!==i);
    if (fault==="best") get("best").textContent = "0";
    if (fault==="count") get("indexes").textContent = others.slice(1).join(", ");
    if (fault==="ring") get("ring").setAttribute("transform","translate(0 0)");
    if (fault==="dot") get("selected").setAttribute("d",marks(others.slice(1)));
    need(text("row-id") === (i+1).toLocaleString("en-US") && text("chosen")===text("row-id"),"wrong choice");
    need(text("test-id")===String(j+1) && text("direction")==="("+tests[j].join(", ")+")","wrong direction");
    need(text("best")===best.toString() && text("this-score")===s.toString(),"wrong score");
    need(text("indexes")===others.map(id=>id+1).join(", "),"wrong deletion list");
    need(get("ring").getAttribute("transform")===place(i),"wrong ring");
    need(get("remaining").getAttribute("d")===marks(negative),"wrong survivors");
    need(get("selected").getAttribute("d")===marks(others),"wrong dots");
    need(text("verdict").includes("309") && text("outcome").includes(text("chosen")),"wrong preview");
    // Force a layout on representative choices. Check the class and caption on every choice.
    const paint = !all || i%101===0 || i===1241;
    if (paint) {
      need(["dots","ring","remaining","selected","take","best","direction","indexes","verdict","outcome"].every(visible),
        "missing explanation");
      need(document.documentElement.scrollWidth<=innerWidth,"overflow");
    }
    press("take");
    if (fault==="survivors") get("verdict").textContent="All 933 survivors score below zero.";
    if (fault==="lie") get("verdict").textContent="All 932 survivors score above zero.";
    if (fault==="visible") get("selected").style.visibility="visible";
    need(text("verdict").includes("932 survivors score below zero"),"wrong result");
    need(get("field").classList.contains("gone") && text("take")==="Restore the 309","wrong state");
    if (paint) need(!visible("selected") && visible("remaining") && visible("verdict"),"erasure failed");
    press("take");
    need(!get("field").classList.contains("gone") && text("take")==="Remove the 309","restore failed");
  }

  const bars = [...document.querySelectorAll("#horizontals line")];
  const icons = [...document.querySelectorAll("#bands span")];
  const pivot = document.querySelector(".pivot");
  need(bars.length===13 && icons.length===13 && visible("bands"),"missing chords");
  for (const even of [true,false,true]) {
    press(even?"even":"cluster");
    if (fault==="chord") bars[7].setAttribute("y1","120");
    if (fault==="sum") get("total").textContent="309";
    if (fault==="explain") get("explain").style.opacity="0";
    if (fault==="position") pivot.setAttribute("cy","155");
    need(visible("explain") && visible("count") && visible("total"),"missing count");
    need(text("count")===(even?"5":"13")+" of 13" && text("total")===(even?"302":"310"),"wrong crossing");
    need(get("cluster").getAttribute("aria-pressed")===String(!even) &&
      get("even").getAttribute("aria-pressed")===String(even),"wrong switch");
    need(pivot.cx.baseVal.value===330 && pivot.cy.baseVal.value===180,"wrong pivot");
    bars.forEach((line,i)=>{
      const u = even ? (i+1)/14 : 1-4**(-i-1);
      const y = 340-80*u*(4-u);
      const match = (name,n) => Math.abs(+line.getAttribute(name)-n)<1e-8;
      need(match("x1",30+150*u) && match("x2",630-150*u) && match("y1",y) && match("y2",y),
        "wrong horizontal");
      need(line.classList.contains("loss")===(y>180) && icons[i].textContent===(y>180?"×":"✓"),"wrong hit");
    });
  }
  return wanted.size;
}

(async()=>{
  const cases = {best:"wrong score",count:"wrong deletion list",ring:"wrong ring",dot:"wrong dots",
    survivors:"wrong result",lie:"wrong result",visible:"erasure failed",chord:"wrong horizontal",sum:"wrong crossing",
    explain:"missing count",position:"wrong pivot"};
  const browser = await driver.launch();
  const args = {points:reference("points"),tests:reference("tests")};
  const errors = [];
  try {
    for (const width of [1280,375,320]) {
      const page = await browser.newPage({viewport:{width,height:850}});
      page.on("pageerror",e=>errors.push(e.message));
      await page.goto(url);
      await page.waitForSelector("#field[data-ready]");
      await page.evaluate(()=>document.fonts.ready);
      const use = id=>page.locator("#"+id);
      assert.equal(await use("chosen").textContent(),"2");
      assert.equal(await use("best").textContent(),"-27");
      await use("choose").fill("1242");
      await use("next").focus();
      await page.keyboard.press("Enter");
      assert.equal(await use("chosen").textContent(),"1");
      await use("prev").click();
      assert.equal(await use("test-id").textContent(),"137");
      const rect = await use("dots").boundingBox();
      await use("dots").click({position:{x:rect.width*26.5/46,y:rect.height*.5/27}});
      assert.equal(await use("chosen").textContent(),"27");
      await use("reset").click();
      assert.equal(await use("chosen").textContent(),"2");
      const n = await page.evaluate(inspect,{...args,all:width===1280});
      console.log(engine,width,"verified",width===1280?n:7,"choices and both spacings");
      if (faults && width===1280) {
        for (const [fault,reason] of Object.entries(cases)) {
          await page.reload();
          await page.waitForSelector("#field[data-ready]");
          await assert.rejects(page.evaluate(inspect,{...args,fault}),new RegExp(reason));
        }
        console.log("Rejected",Object.keys(cases).length,"display changes");
      }
      await page.close();
    }
    const page = await browser.newPage({javaScriptEnabled:false,viewport:{width:320,height:700}});
    await page.goto(url);
    assert.ok(await page.locator("#dots").isVisible());
    assert.ok(!await page.locator("#take").isVisible());
    assert.ok(await page.locator("#crossing svg").isVisible());
    assert.deepEqual(errors,[]);
  } finally { await browser.close(); }
})().catch(e=>{ console.error(e); process.exitCode=1; });
