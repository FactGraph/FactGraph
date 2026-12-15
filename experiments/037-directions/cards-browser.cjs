// Check what the page actually shows against the six rows on page 11.
// This check only uses the DOM. It imports no code from the article.
"use strict";
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/take-away-any-two/";

function inspect(fault) {
  const el = id => document.getElementById(id);
  const all = selector => [...document.querySelectorAll(selector)];
  const need = (ok, reason) => { if (!ok) throw Error(reason); };
  const visible = node => node.getClientRects().length && getComputedStyle(node).visibility === "visible" &&
    getComputedStyle(node).opacity !== "0";
  const name = s => s.replace(/[₁₂₃₄]/g, x => String("₀₁₂₃₄".indexOf(x)));
  const integer = s => Number(s.replace("−","-"));
  const rows = ["A3 A4 B12 B21","A2 A4 B13 B31","A2 A3 B14 B41",
    "A1 A4 B23 B32","A1 A3 B24 B42","A1 A2 B34 B43"];
  const weights = ["×9","×9","×1","×1"];
  const printed = all(".rows tbody tr").map(row => [...row.cells].map(c => name(c.innerText)).join(" "));
  need(printed.join() === rows.join(), "wrong pencil table");
  need(all(".rows thead th").map(c => c.innerText).join() === weights.join(), "wrong printed weights");
  need(all(".answers td").map(c => c.innerText).join() === "1,2,3,4,5,6,6,9,12,16,25,36", "wrong answer table");
  const tiles = all("#cards .tile");
  const keys = tiles.map(tile => tile.dataset.name);
  const pick = key => tiles[keys.indexOf(key)].querySelector("button").click();
  const vectors = {};
  need(keys.length === 16 && new Set(keys).size === 16, "missing card");
  if (fault === "vector") tiles[1].querySelector(".numbers").textContent = "2 −1 −4 −3";
  for (const tile of tiles) {
    const key = tile.dataset.name;
    need(name(tile.querySelector(".symbol").innerText) === key, "wrong card label");
    const a = tile.querySelector(".numbers");
    need(visible(a) && a.scrollWidth <= a.clientWidth + 1, "clipped vector");
    const v = a.innerText.split(" ").map(integer);
    const pattern = Array(4).fill(key[0] === "A" ? 0 : -4);
    pattern[Number(key[1])-1] = key[0] === "A" ? 1 : 2;
    if (key[2]) pattern[Number(key[2])-1] = -1;
    need(v.join() === pattern.join(), "wrong card number");
    vectors[key] = v;
  }

  function check(out, pos = 0) {
    const left = rows.filter(row => row.split(" ").every(k => !out.includes(k)));
    const used = left.length ? left[pos].split(" ") : [];
    const msg = !left.length ? "No average works." : left.length === 1 ?
      "One combination still works." : left.length + " of 6 combinations work.";
    need(visible(el("verdict")) && el("verdict").innerText === msg, "wrong verdict");
    need(el("progress").textContent === out.length + " of 3 out", "wrong number removed");
    need(el("next").disabled === (left.length < 2), "cycle button");
    need(el("clear").disabled === !out.length, "clear button");
    need(visible(el("live")), "hidden reason");
    for (const tile of tiles) {
      const key = tile.dataset.name;
      const button = tile.querySelector("button");
      const factor = tile.querySelector(".factor");
      need(button.getAttribute("aria-pressed") === String(out.includes(key)), "wrong pressed state");
      need(tile.classList.contains("out") === out.includes(key), "wrong removal");
      need(tile.classList.contains("used") === used.includes(key), "wrong highlight");
      need(factor.textContent === (weights[used.indexOf(key)] || ""), "wrong multiplier");
      need(!used.includes(key) || visible(factor), "hidden multiplier");
    }
    if (left.length) {
      need(visible(el("survival")) && !visible(el("separation")), "wrong explanation");
      const tr = [...el("terms").rows];
      for (let i = 0; i < 4; i++) {
        const numbers = [...tr[i].cells].map(c => c.innerText);
        need(name(numbers.shift()) === used[i], "wrong term");
        need(numbers.pop() === weights[i], "wrong copies");
        need(numbers.map(integer).join() === vectors[used[i]].join(), "wrong term numbers");
      }
      const line = name(el("live").innerText);
      need(line === "Use " + used.slice(0,2).join(" and ") + " nine times each and " +
        used.slice(2).join(" and ") + " once each.", "wrong caption");
      need([...el("sum").cells].map(c => c.innerText).join() === "Total,1,1,1,1,20", "wrong sum");
      return;
    }
    need(!visible(el("survival")) && visible(el("separation")), "wrong failure view");
    const terms = name(el("formula").innerText).split(" + ");
    const score = v => terms.reduce((total, t) => {
      const [factor, i] = t.split("v");
      return total + Number(factor || 1) * v[Number(i)-1];
    }, 0);
    const values = all("#scores span");
    need(values.length === 16, "missing score");
    for (const [i, cell] of values.entries()) {
      const key = keys[i];
      need(visible(cell) && visible(cell.lastChild), "hidden score");
      need(name(cell.firstChild.nodeValue.trim()) === key && integer(cell.lastChild.innerText) === score(vectors[key]),
        "wrong score");
      need(cell.classList.contains("removed") === out.includes(key), "wrong score removed");
      need((score(vectors[key]) > 0) === out.includes(key), "invalid separation");
    }
    const best = Math.max(...keys.filter(k => !out.includes(k)).map(k => score(vectors[k])));
    need(el("largest").innerText === String(best) && best === 0, "wrong maximum");
    need(el("target").innerText === score([1,1,1,1]) + "/20" && el("target").innerText === "3/20", "wrong target");
    need(el("live").innerText.includes(el("formula").innerText) && el("live").innerText.endsWith("3/20."), "wrong score caption");
  }
  if (fault === "sum") el("sum").cells[3].textContent = "2";
  if (fault === "count") el("verdict").textContent = "4 of 6 combinations work.";
  if (fault === "hide") el("live").style.visibility = "hidden";
  if (fault === "factor") document.querySelector(".tile.used .factor").textContent = "×2";
  check(["A1"]);
  el("break").click();
  if (fault === "score") el("scores").lastChild.lastChild.textContent = "4";
  if (fault === "hidescore") el("scores").children[0].style.display = "none";
  if (fault === "target") el("target").textContent = "1/20";
  check(["A1","A2","B12"]);
  if (fault) return;
  pick("A3");
  check(["A2","B12","A3"]);
  el("clear").click();
  check([]);
  for (let i = 1; i <= 6; ++i) {
    el("next").click();
    check([],i % 6);
  }
  const counts = [0,0,0,0];
  function visit(out, start) {
    counts[out.length]++;
    check(out);
    if (out.length === 3) return;
    for (let i = start; i < keys.length; i++) {
      pick(keys[i]);
      visit([...out,keys[i]],i+1);
      pick(keys[i]);
    }
  }
  visit([],0);
  check([]);
  need(document.documentElement.scrollWidth <= innerWidth, "page overflows");
  return counts;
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
      assert.deepEqual(await page.evaluate(inspect), [1,16,120,560]);
      await page.getByRole("button", {name:/Cross out A2\./}).press("Space");
      await page.getByRole("button", {name:/Cross out A1\./}).press("Enter");
      await page.getByRole("button", {name:/Cross out B21\./}).press("Space");
      assert.equal(await page.locator("#verdict").innerText(),"No average works.");
      await page.getByRole("link", {name:/Check the proof/}).click();
      assert.ok(await page.locator("#scores").isVisible());
      assert.deepEqual(errors, []);
      await page.close();
      console.log(engine, width, "697 cases, cycling and keyboard passed");
    }
    const plain = await browser.newPage({javaScriptEnabled:false, viewport:{width:320,height:900}});
    await plain.goto(url);
    assert.equal(await plain.locator(".tile:visible").count(), 16);
    assert.equal(await plain.locator(".rows tbody tr:visible").count(), 6);
    assert.equal(await plain.locator("button:visible").count(), 0);
    assert.equal(await plain.locator("#sum td:visible").count(), 5);
    await plain.close();
    if (process.argv.includes("--faults")) {
      const page = await browser.newPage({reducedMotion:"reduce"});
      for (const [fault, message] of [
        ["vector", /wrong card number/], ["sum", /wrong sum/], ["count", /wrong verdict/],
        ["hide", /hidden reason/], ["factor", /wrong multiplier/], ["score", /wrong score/],
        ["hidescore", /hidden score/], ["target", /wrong target/],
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
