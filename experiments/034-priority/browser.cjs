// Check what a reader sees. Use the six inequalities on paper, independently
// of the route coefficients in the page and the lists of terms in five.py.
"use strict";
const assert = require("node:assert/strict");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const engine = process.env.BROWSER || "chromium";
const launch = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = new URL("?case=five", process.argv[2] || "http://127.0.0.1:8000/try/");

async function walk(page, firstOnly = false) {
  return page.evaluate(async firstOnly => {
    const at = selector => document.querySelector(selector);
    const shown = el => el && el.getClientRects().length && getComputedStyle(el).visibility === "visible";
    const verify = (ok, why) => { if (!ok) throw new Error(why); };
    const model = "Each type keeps one positive value and values add across people";
    const names = ["A. XX beats HL", "B. XY beats H", "C. YL beats X",
                   "D. XL beats YY", "E. LL beats Y", "F. H beats LL", model];
    // Surplus of H, X, Y and L on the winning side, in that order.
    const surplus = { A:[-1,2,0,-1], B:[-1,1,1,0], C:[0,-1,1,1],
                      D:[0,1,-2,1], E:[0,0,-1,2], F:[1,0,0,-2] };
    const covered = {ACD:0, ACE:0, BCD:0, BCE:0};
    const boxes = ["o1","o2","o3","o4","o5","o6","a1"].map(id => at("#premise-" + id));
    let supported = 0;
    function inspect(li, common) {
      const terms = common.concat([...li.querySelectorAll(":scope > span:not(.and)")].filter(shown).map(s => s.innerText));
      verify(terms.length === 4 && terms.includes(model) && terms.every(t => names.includes(t)), "Wrong premises");
      const key = terms.filter(t => t !== model).map(t => t[0]).sort().join("");
      const sum = li.querySelector("details");
      verify(shown(sum), "Missing calculation");
      sum.open = true;
      const rows = [...sum.querySelectorAll("tr")].filter(shown).map(row =>
        [...row.cells].filter(shown).map(td => td.innerText));
      verify(rows.length === 5 && rows[0].join() === "Reply,H,X,Y,L", "Wrong table");
      const labels = rows.slice(1,4).map(row => row[0]);
      verify(sum.querySelector("summary").innerText === "Add " + labels.join(" + "), "Wrong heading");
      const total = [0,0,0,0];
      for (const [i, label] of labels.entries()) {
        const id = label.slice(-1);
        const n = Number(label.slice(0,-1) || 1);
        verify(id === key[i] && Number.isSafeInteger(n) && n > 0, "Wrong term");
        const values = surplus[id].map((v,j) => {
          total[j] += n*v;
          return n*v;
        });
        verify(rows[i+1].slice(1).join() === values.join(), "Wrong row");
      }
      verify(total.join() === "-1,0,0,5" && rows[4].join() === "Sum," + total, "Wrong sum");
      sum.open = false;
      return key;
    }

    // Each step flips one switch. Finish with the closing step back to 127.
    let previous = 127;
    for (let i = 0; i <= (firstOnly ? 0 : 128); i++) {
      const step = i % 128;
      const mask = 127 ^ step ^ (step >> 1);
      if (mask !== previous) {
        boxes[Math.log2(mask ^ previous)].click();
        while (at("#working").inert) await new Promise(resolve => requestAnimationFrame(resolve));
      }
      previous = mask;
      boxes.forEach((box,j) => verify(box.checked === Boolean(mask & (1 << j)) &&
        box.nextElementSibling.innerText === names[j], "Wrong switch"));
      const expected = Object.keys(covered).filter(key => boxes[6].checked &&
        [...key].every(id => boxes["ABCDEF".indexOf(id)].checked));
      const verdict = expected.length ? "Supported" : "Open";
      verify(shown(at("#five")) && shown(at("#board")) &&
        at("#judgement h3").innerText === "Five L beat H" && at("#position").innerText === "3 of 6" &&
        at("#judgement .badge").textContent === verdict && at("#compact .badge").textContent === verdict, "Wrong claim");
      const common = [...document.querySelectorAll("#paths .joint strong span:not(.and)")].filter(shown).map(s => s.innerText);
      const actual = [...document.querySelectorAll("#paths li")].filter(shown).map(li => inspect(li, common));
      verify(actual.sort().join() === expected.join(), "Wrong routes");
      if (i < 128 && actual.length) {
        supported++;
        for (const key of actual) covered[key]++;
      }
    }
    return {supported, covered};
  }, firstOnly);
}

async function open(page) {
  await page.goto(url.href);
  await page.waitForSelector("#judgement :text('Five L beat H')");
  assert.equal(await page.locator("#original").getAttribute("href"), "./five.graph");
}

async function exercise(page) {
  await open(page);
  await page.locator(".addition summary").first().click();
  await page.waitForSelector(".addition table:visible");
  assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
  assert.deepEqual(await walk(page), {supported:18, covered:{ACD:8, ACE:8, BCD:8, BCE:8}});
  // A bad display can survive correct arithmetic upstream.
  const cell = page.locator(".addition tbody tr:nth-child(2) td").first();
  const prior = await cell.textContent();
  assert.equal(prior, "0");
  await cell.evaluate(el => { el.textContent = "99"; });
  await assert.rejects(walk(page, true), /Wrong row/);
  await cell.evaluate((el, text) => { el.textContent = text; }, prior);
  await walk(page, true);
  await page.click("#next");
  assert.equal(await page.locator(".addition").count(), 0);
  await page.click("#reset");
  await page.waitForSelector(".addition");

  const edit = async update => {
    await page.click("#edit");
    assert(!await page.isVisible("#shared"));
    const file = await page.inputValue("#source");
    const next = update(file);
    assert.notEqual(next, file);
    await page.fill("#source", next);
    await page.click("#apply");
    await page.waitForSelector("#board:visible");
  };
  await edit(file => "# Note\n" + file);
  await walk(page, true);
  await edit(file => file.replace(/^support \| Five L beat H \| B\..*$/m, ""));
  assert(await page.isVisible("#custom"));
  await page.click("#next");
  await page.click("#next");
  assert.equal(await page.innerText("#judgement h3"), "Five L beat H");
  assert.equal(await page.locator("#paths li").count(), 2);
  assert.equal(await page.locator(".addition").count(), 0);
}

// Serve a bad coefficient only in this tab. All four supports still exist.
async function challenge(page) {
  const script = readFileSync(join(__dirname, "../../docs/try/five.js"), "utf8");
  const body = script.replace("ACD: [1, 4, 2]", "ACD: [1, 3, 2]");
  assert.notEqual(body, script);
  await page.route("**/try/five.js?*", route => route.fulfill({body, contentType:"text/javascript"}));
  await open(page);
  assert.equal(await page.textContent("#judgement .badge"), "Supported");
  assert.equal(await page.locator("#paths li").count(), 4);
  assert.equal(await page.locator(".addition").count(), 3);
  assert.match(await page.innerText("#paths"), /Couldn’t verify this sum/);
  await assert.rejects(walk(page,true), /Missing calculation/);
}

async function run() {
  const browser = await launch.launch();
  try {
    for (const width of [1280, 360]) {
      const page = await browser.newPage({viewport:{width, height:840}});
      page.setDefaultTimeout(8000);
      const errors = [];
      page.on("pageerror", e => errors.push(e.message));
      page.on("request", r => {
        const u = new URL(r.url());
        if (u.origin !== url.origin || r.method() !== "GET" ||
            (u.search && u.search !== "?case=five" && !/^\?v=\d+$/.test(u.search))) errors.push(u.href);
      });
      await exercise(page);
      await challenge(page);
      assert.deepEqual(errors, []);
      await page.close();
      console.log(engine, width, "all 128 settings, edited text and incorrect coefficient checked");
    }
  } finally {
    await browser.close();
  }
}
run().catch(e => {console.error(e); process.exitCode = 1;});
