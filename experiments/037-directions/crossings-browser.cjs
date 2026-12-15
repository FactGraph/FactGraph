// Read the displayed weights and all the tests back from a real browser.
// No imports from the article. See the experiment guide for the command.
"use strict";
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/forty-points/";

function inspect(fault) {
  const el = id => document.getElementById(id);
  const all = selector => [...document.querySelectorAll(selector)];
  const need = (ok, reason) => { if (!ok) throw Error(reason); };
  const visible = n => n.getClientRects().length && getComputedStyle(n).visibility === "visible" &&
    getComputedStyle(n).opacity !== "0";
  const text = id => el(id).textContent;
  const hit = id => el(id).click();
  const keys = all(".ray-key");
  const beads = all(".ray").map(g => [...g.querySelectorAll(".bead")]);
  need(keys.map(k=>k.textContent).join("") === "ABCD" && keys.every(visible), "missing ray");
  need(beads.length === 4 && beads.every(b => b.length === 10 && b.every(visible)), "missing point");
  if (fault === "weight") el("multipliers").rows[0].cells[2].textContent = "2";
  if (fault === "reason") el("measure-reason").hidden = true;
  if (fault === "label") el("balance-result").textContent = "You broke the balance.";
  const counts = [9,0,0,0];
  function checkBalance(removed, paint) {
    need(text("gone") === removed+" of 40 erased", "wrong count");
    const bad = counts.includes(10);
    need(text("balance-result") === (bad ? "You broke the balance." : "Still in balance."), "wrong label");
    const rows = [...el("multipliers").rows];
    if (paint) {
      need(visible(el("measure-reason")), "hidden reason");
      need(visible(el("balance-result")), "hidden label");
      need(!!visible(el("multipliers").closest("table")) === !bad, "wrong table visibility");
      need(document.documentElement.scrollWidth <= innerWidth, "page overflows");
    }
    for (let i = 0; i < 4; i++) {
      need(keys[i].getAttribute("aria-disabled") === String(removed === 10), "wrong key");
      const circles = beads[i];
      circles.forEach((c,j) => {
        need(c.classList.contains("erased") === (j < counts[i]), "wrong erasure");
        need(c.classList.contains("chosen") === (!bad && j === counts[i]), "wrong selection");
      });
    }
    if (bad) {
      need(!rows.length && text("measure-title") === "Ray "+"ABCD"[counts.indexOf(10)]+" is empty", "wrong empty ray");
      return;
    }
    const numbers = rows.map(r => [...r.cells].map(c=>c.textContent));
    need(numbers.map(r=>r[0]).join("") === "ABCD", "missing balance row");
    const terms = numbers.map(([name,s,w,p], i) => {
      need(+s === counts[i]+1 && +w > 0 && s*w === +p && p === numbers[0][3], "wrong weight");
      return w+" × "+(+s === 1 ? "" : s)+name;
    });
    need(text("equation") === terms.join(" + "), "wrong equation");
    const sum = numbers.reduce((s,r)=>s+Number(r[2]),0);
    need(text("measure-reason").includes("Divide the weights by "+sum+" "), "wrong sum");
  }
  checkBalance(9,true);
  need(text("equation") === "1 × 10A + 10 × B + 10 × C + 10 × D", "wrong initial weights");

  el("all-tests").open = true;
  if (fault === "pass") el("passes").textContent = "60 of 79";
  if (fault === "diagonal") el("diagonal1").setAttribute("x2","0");
  if (fault === "ledger") all("#count td")[3].textContent = "790";
  if (fault === "spare") el("spare").style.visibility = "hidden";
  if (fault === "code") all("#test-list button")[0].textContent = "0126";
  const buttons = all("#test-list button");
  const y = all(".extras b").map(b=>Number(b.innerText));
  const vertices = all("#vertices > g");
  const digits = "0123456789ABCDE";
  need(vertices.map(v=>v.textContent).join("") === digits, "wrong vertices");
  need(buttons.length === 63 && buttons.every(visible), "missing test");
  const costs = buttons.map((b,i) => i < 49 ? 1 : i < 61 ? 2 : 3);
  const ledger = all("#count td");
  need(ledger.every(visible) && ledger.map(n=>n.innerText).join() === "654,+ 144,− 9,789,790", "wrong ledger");
  need(y.join("") === "212111121201010", "wrong bonuses");
  function check(start, length, expectedCode, paint) {
    const arc = (digits+digits).slice(start,start+length);
    need(text("start") === digits[start] && Number(text("size")) === length, "wrong position");
    const included = v => arc.includes(v);
    vertices.forEach(v=>need(v.classList.contains("inside") === included(v.textContent), "wrong arc"));
    const hits = code => [...code].filter(included).length >= 2;
    const drawn = buttons.filter(b=>b.getAttribute("aria-pressed") === "true");
    need(drawn.length === 1 && drawn[0].textContent === expectedCode, "wrong crossing");
    need(text("test-label") === "Test "+expectedCode+(costs[buttons.indexOf(drawn[0])] > 1 ?
      " × "+costs[buttons.indexOf(drawn[0])] : ""), "wrong multiplicity");
    need(text("tested") === (hits(expectedCode) ? "Pass":"Miss"), "wrong test verdict");
    for (let i = 0; i < 2; i++) {
      const line = el("diagonal"+(i+1));
      for (const j of [0,1]) {
        const circle = vertices[digits.indexOf(expectedCode[i+j*2])].querySelector(".dot");
        for (const axis of "xy") {
          need(circle.getAttribute("c"+axis) === line.getAttribute(axis+(1+j)), "wrong diagonal");
        }
      }
      need(line.classList.contains("miss") === (!included(expectedCode[i]) && !included(expectedCode[i+2])),
        "wrong dashed diagonal");
    }
    let passed = 0;
    buttons.forEach((b,i) => {
      const yes = hits(b.textContent);
      need(b.classList.contains("miss") !== yes, "wrong crossed-out test");
      if (yes) passed += costs[i];
    });
    const extra = length === 1 ? 0 : [...arc].reduce((n,c) => n+y[digits.indexOf(c)],0);
    const base = 6*(length-1);
    const bill = base+extra;
    need(text("allowance") === base+" + "+extra+" = "+bill, "wrong allowance");
    need(text("passes") === passed+" of 79", "wrong passes");
    need(text("missed") === (79-passed)+" missed out of 79, counting repeats.", "wrong misses");
    need(Number(text("spare")) === bill-passed && bill >= passed, "wrong saving");
    if (paint) {
      for (const id of ["diagonal1","diagonal2","why-test","why-spare","spare","passes","allowance"]) {
        need(visible(el(id)), "hidden "+id);
      }
      need(document.documentElement.scrollWidth <= innerWidth, "page overflows");
    }
    return bill-passed;
  }
  need(check(0,10,"0ABC",true) === 9 && text("passes") === "59 of 79", "wrong anchor");
  hit("next-start");
  need(check(1,10,"0ABC",true) === 1, "wrong adjacent saving");
  hit("original");
  let tight = 0;
  for (let start = 0; start < 15; start++) {
    for (let length = 1; length <= 15; length++) {
      el("length").value = length;
      el("length").dispatchEvent(new Event("input"));
      const saving = check(start,length,"0ABC",length === 1 || length === 15);
      if (saving === (start === 0 && length === 10 ? 9 : 0)) tight++;
    }
    hit("next-start");
  }
  need(tight === 137, "wrong tight count");
  hit("original");
  for (const b of buttons) {
    b.click();
    check(0,10,b.textContent,true);
  }
  hit("next-test");
  check(0,10,"0127",true);
  hit("previous-test");
  check(0,10,"9ABE",true);
  el("all-tests").open = false;

  hit("clear");
  counts.fill(0);
  let cases = 0;
  function visit(removed, min) {
    cases++;
    checkBalance(removed, counts.includes(10) || !removed);
    if (removed === 10) return;
    for (let i = min; i < 4; i++) {
      counts[i]++;
      keys[i].click();
      visit(removed+1,i);
      hit("undo");
      counts[i]--;
    }
  }
  visit(0,0);
  checkBalance(0,true);
  hit("nine");
  counts[0] = 9;
  checkBalance(9,true);
  return [cases, tight];
}

(async () => {
  const browser = await driver.launch({headless:true});
  try {
    for (const width of [320,1280]) {
      const page = await browser.newPage({viewport:{width,height:900}, reducedMotion:"reduce"});
      const errors = [];
      page.on("pageerror", e => errors.push(e.message));
      await page.goto(url);
      await page.evaluate(() => document.fonts.ready);
      assert.deepEqual(await page.evaluate(inspect), [1001,137]);
      await page.getByRole("button", {name:/Erase nearest on A/}).press("Space");
      assert.equal(await page.locator("#balance-result").innerText(), "You broke the balance.");
      await page.getByRole("button", {name:"Undo"}).press("Enter");
      await page.getByRole("button", {name:/Erase nearest on D/}).click();
      assert.equal(await page.locator("#balance-result").innerText(), "Still in balance.");
      await page.getByRole("link", {name:/Check the weights/}).click();
      assert.ok(await page.locator("#measure-reason").isVisible());
      await page.getByRole("button", {name:/Move start forward/}).click();
      assert.equal(await page.locator("#spare").innerText(), "1");
      await page.locator("#length").press("Home");
      assert.equal(await page.locator("#allowance").innerText(), "0 + 0 = 0");
      assert.deepEqual(errors, []);
      await page.close();
      console.log(engine,width,"1001 distributions, 225 arcs, 63 distinct tests and keyboard passed");
    }
    const plain = await browser.newPage({javaScriptEnabled:false, viewport:{width:320,height:900}});
    await plain.goto(url);
    assert.equal(await plain.locator(".bead:visible").count(),40);
    assert.equal(await plain.locator(".chosen:visible").count(),4);
    assert.equal(await plain.locator(".erased:visible").count(),9);
    assert.equal(await plain.locator("#count td:visible").count(),5);
    assert.equal(await plain.locator("#arc:visible").count(),0);
    assert.equal(await plain.locator("button:enabled:visible").count(),0);
    await plain.close();
    if (process.argv.includes("--faults")) {
      const page = await browser.newPage({reducedMotion:"reduce"});
      for (const [fault, message] of [
        ["weight", /wrong weight/], ["reason", /hidden reason/], ["label", /wrong label/],
        ["pass", /wrong passes/], ["diagonal", /wrong diagonal/], ["ledger", /wrong ledger/],
        ["spare", /hidden spare/], ["code", /wrong crossed-out test/],
      ]) {
        await page.goto(url);
        await page.evaluate(() => document.fonts.ready);
        await assert.rejects(page.evaluate(inspect, fault), message);
        console.log(engine, "rejected", fault);
      }
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
