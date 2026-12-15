// Serve docs/ over HTTP. Check each displayed comparison against the counts.
"use strict";
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const launch = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = new URL("?case=recovery", process.argv[2] || "http://127.0.0.1:8000/try/");

async function exercise(fault) {
  function check(ok, why) {
    if (!ok) throw Error(why);
  }
  const byId = id => document.getElementById(id);
  const visible = el => el && el.getClientRects().length && getComputedStyle(el).visibility === "visible";
  const table = byId("milestones");
  const leaves = ["a1", "a2", "a3", "a4", "o1", "o2"].map(id => byId("premise-" + id));
  const labels = ["Count approvals", "Count completions", "Use the earlier target of 420",
    "Use the revised target of 600", "415 grants approved", "229 works completed"];
  const claims = ["The count reached our halfway mark",
    "The count fell short of our halfway mark",
    "At least half the households that needed a waiver finished the work"];
  if (fault === "percentage") table.rows[3].cells[2].textContent = "69.2%";
  if (fault === "highlight") table.rows[3].cells[2].style.backgroundColor = "transparent";
  if (fault === "units") document.querySelector("#judgement .units").hidden = true;
  if (fault === "observation") byId("paths").querySelector(".con li span:last-child").hidden = true;
  check(visible(table) && table.caption.innerText.includes("30 November 2026"), "Missing date");
  check([...table.rows].map(r => r.cells[0].innerText).join("/") ===
    "Target/Halfway/415 grants approved/229 works completed", "Wrong milestone");
  function paths(side) {
    const section = document.querySelector("#paths ." + side);
    const terms = (where, selector) => [...where.querySelectorAll(selector)].filter(visible).map(e => e.innerText);
    const joint = terms(section, ".joint strong span:not(.and)");
    return [...section.querySelectorAll("li")].filter(visible)
      .map(el => [...joint, ...terms(el, "span:not(.and)")].sort().join("|")).sort().join(";");
  }
  function verdict(i, value) {
    const units = document.querySelector("#judgement .units");
    if (i < 2) check(visible(units) && units.innerText.includes("distinct homes"), "Missing units");
    for (const selector of ["#judgement", "#compact"]) {
      const root = document.querySelector(selector);
      check(root.querySelector(".badge").textContent === value &&
        root.querySelector("h3,.claim").textContent === claims[i], "Wrong verdict");
    }
  }
  const initial = 2 | 8 | 16 | 32;
  let prev = initial;
  for (let k = 0; k <= 64; k++) {
    const step = k % 64;
    const mask = initial ^ step ^ (step >> 1);
    if (k) {
      leaves[Math.log2(mask ^ prev)].click();
      while (byId("working").inert) await new Promise(r => requestAnimationFrame(r));
    }
    prev = mask;
    check(visible(byId("board")) && visible(byId("judgement")), "Missing reading");
    check(document.documentElement.scrollWidth <= innerWidth, "Horizontal overflow");
    const bits = leaves.map((box, i) => {
      check(visible(box) && box.checked === !!(mask & (1 << i)) &&
        box.nextElementSibling.innerText === labels[i], "Wrong premise");
      return box.checked;
    });
    const yes = [], no = [];
    for (const [j, goal] of [420, 600].entries()) {
      check(+table.rows[0].cells[1+j].innerText === goal &&
        +table.rows[1].cells[1+j].innerText === goal / 2, "Wrong target");
      for (const [i, count] of [415, 229].entries()) {
        const cell = table.rows[2+i].cells[1+j];
        const active = bits[i] && bits[2+j] && bits[4+i];
        check(visible(cell) && cell.innerText === (100 * count / goal).toFixed(1) + "%", "Wrong percentage");
        check((getComputedStyle(cell).backgroundColor !== "rgba(0, 0, 0, 0)") === active &&
          cell.ariaLabel === cell.innerText + (active ? ", in use" : ", set aside"), "Wrong highlight");
        if (active) (2 * count >= goal ? yes : no).push(
          [labels[i], labels[2+j], labels[4+i]].sort().join("|"));
      }
    }
    check(paths("pro") === yes.sort().join(";") && paths("con") === no.sort().join(";"), "Wrong grounds");
    const value = (a, b) => a.length ? (b.length ? "Contested" : "Supported") : (b.length ? "Refuted" : "Open");
    verdict(0, value(yes, no));
    byId("next").click();
    verdict(1, value(no, yes));
    byId("next").click();
    verdict(2, "Open");
    check(!paths("pro") && byId("hint").innerText.includes("waiver"), "Wrong explanation for missing evidence");
    byId("next").click();
  }
}

(async () => {
  const browser = await launch.launch();
  try {
    for (const width of [1280, 360]) {
      const page = await browser.newPage({ viewport:{width, height:840} });
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      page.on("request", r => {
        if (new URL(r.url()).origin !== url.origin || r.method() !== "GET") errors.push(r.url());
      });
      for (const [fault, pattern] of [["percentage", /Wrong percentage/],
          ["highlight", /Wrong highlight/], ["units", /Missing units/], ["observation", /Wrong grounds/], [null, null]]) {
        await page.goto(url.href);
        await page.waitForSelector("#board:visible", { timeout: 10000 });
        if (fault) await assert.rejects(page.evaluate(exercise, fault), pattern);
        else await page.evaluate(exercise, null);
      }
      await page.click("#edit");
      assert.equal(await page.isVisible("#milestones"), false);
      assert.match(await page.innerText("#syntax"), /Numbers inside names are just text/);
      const draft = page.locator("#source");
      await draft.fill((await draft.inputValue()).replaceAll("415 grants", "205 grants"));
      await page.click("#apply");
      await page.waitForSelector("#board:visible");
      assert.equal(await page.isVisible("#milestones"), false);
      assert.equal(await page.isVisible("#measures"), false);
      assert.deepEqual(errors, []);
      console.log(engine, width, "four faults caught, 64 settings, three claims and custom edit passed");
      await page.close();
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
