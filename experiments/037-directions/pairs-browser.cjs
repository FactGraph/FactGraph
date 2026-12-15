// See the README. Check printed results with the teams from the paper.
// This check uses the page through the DOM and imports no site code.
"use strict";
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/the-missing-pair/";

function inspect(fault) {
  const team = ["CDEF", "BDGH", "BCIJ", "ADKL", "ACMN", "ABOP"];
  const pair = ["AB", "AC", "AD", "BC", "BD", "CD"];
  const names = "ABCDEFGHIJKLMNOP";
  const nodes = selector => [...document.querySelectorAll(selector)];
  const rows = nodes(".team");
  const people = nodes("button.player");
  const picks = nodes("#picks button");
  const results = nodes("#orders > div");
  const reset = document.querySelector("#reset");
  const restore = document.querySelector("#restore");
  const need = (pass, msg) => { if (!pass) throw Error(msg); };
  const pressed = el => el.getAttribute("aria-pressed") === "true";
  const visible = el => el.getBoundingClientRect().height > 0 &&
    el.getBoundingClientRect().width > 0 && getComputedStyle(el).visibility === "visible" &&
    getComputedStyle(el).opacity !== "0";
  const update = document.querySelector('a[href="../which-arrow-can-you-spare/#team-bound"]');
  const bound = update?.parentElement.querySelector("strong");
  if (fault === "bound") bound.textContent = "92 through 171";
  need(update && visible(update) && bound && visible(bound) &&
    bound.textContent === "92 through 119", "stale arrow bound");
  const byName = x => people.find(p => p.textContent === x);
  need(rows.length === 6 && people.length === 24 && picks.length === 6 && results.length === 24, "missing choice");
  need(people.every(visible) && picks.every(visible) && results.every(visible), "hidden element");
  need(document.body.scrollWidth <= innerWidth && document.querySelector("#teams").getBoundingClientRect().right <= innerWidth,
    "horizontal overflow");
  need(new Set(results.map(el => el.firstChild.textContent)).size === 24, "repeated order");
  need(document.querySelector(".total").innerText === "4,741,274,118,520", "wrong large example");

  function check(out) {
    const survivors = [];
    rows.forEach((row, i) => {
      const here = [...row.querySelectorAll("button")];
      need(here.map(x => x.innerText).join("") === team[i], "wrong roster");
      need(row.querySelector(".team-id").innerText === String(i + 1), "wrong number");
      const hit = [...team[i]].some(x => out.includes(x));
      if (!hit) survivors.push(i + 1);
      need(row.classList.contains("short") === hit, "wrong surviving team");
      need(row.getAttribute("aria-label") === "Team " + (i+1) + (hit ? ", short" : ", full"), "wrong group label");
      const bar = getComputedStyle(row.querySelector(".team-id"), "::before");
      need((bar.display !== "none") === !hit, "wrong survivor mark");
      here.forEach(player => {
        const selected = out.includes(player.innerText);
        need(pressed(player) === selected && player.classList.contains("out") === selected, "wrong player");
        need(getComputedStyle(player).textDecorationLine.includes("line-through") === selected, "missing strike");
      });
    });
    const head = out.length === 2 ? out.join(" and ") + " sit out. " :
      out.length ? out[0] + " sits out. " : "Everyone plays. ";
    const expected = survivors.length === 1 ? "Only team " + survivors[0] + " is full." :
      survivors.length + " full teams.";
    need(document.querySelector("#left").innerText === head + expected, "wrong roster result");
    need(reset.disabled === !out.length, "reset state");
  }

  function shuffled(missing) {
    let count = 0;
    const lost = [];
    picks.forEach((button, j) => {
      need(pressed(button) === (j === missing), "wrong omission");
      need(button.querySelector("strong").innerText === pair[j], "wrong short side");
    });
    results.forEach(cell => {
      const seq = cell.firstChild.innerText;
      need([...seq].sort().join("") === "ABCD", "bad order");
      const index = pair.indexOf([...seq.slice(0, 2)].sort().join(""));
      const win = cell.querySelector(".win");
      need(visible(win) && visible(cell), "hidden winner");
      need(win.innerText === (index === missing ? "–" : String(index+1)), "wrong winner");
      need(cell.classList.contains("unused") === (index === missing), "wrong order mark");
      if (index !== missing) count++;
      else lost.push([...seq].join(" "));
    });
    const claim = document.querySelector("#claim");
    need(visible(claim) && claim.querySelector("strong").innerText === count + " of 24 orders have a winner.", "wrong order count");
    need((claim.querySelector(".sr")?.textContent || "") === (lost.length ? " No winner for " + lost.join(", ") + "." : ""),
      "wrong unused orders");
    need(restore.disabled === (missing < 0), "restore state");
  }

  if (fault === "roster") rows[0].querySelector(".player").textContent = "A";
  if (fault === "short") rows[0].classList.toggle("short");
  if (fault === "tally") document.querySelector("#left strong").textContent = "2 full teams.";
  if (fault === "win") results[0].querySelector(".win").textContent = "1";
  if (fault === "hide") results[0].querySelector(".win").style.visibility = "hidden";
  if (fault === "count") document.querySelector("#claim strong").textContent = "24 of 24 orders have a winner.";
  check(["A"]);
  shuffled(0);
  reset.click();
  check([]);
  let trials = 0;
  for (let i = 0; i < names.length; ++i) {
    reset.click();
    byName(names[i]).click();
    check([names[i]]);
    for (const b of names.slice(i+1)) {
      byName(b).click();
      check([names[i], b]);
      byName(b).click();
      trials++;
    }
  }
  reset.click();
  for (const p of people) {
    p.click();
    check([p.innerText]);
    p.click();
    check([]);
  }
  for (const x of "ABC") byName(x).click();
  check(["B", "C"]);
  reset.click();
  restore.click();
  shuffled(-1);
  picks.forEach((pick, i) => {
    pick.click();
    shuffled(i);
    pick.click();
    shuffled(-1);
  });
  return trials;
}

(async () => {
  const browser = await driver.launch({headless:true});
  try {
    for (const width of [320, 1280]) {
      const page = await browser.newPage({viewport:{width, height:900}, reducedMotion:"reduce"});
      const errors = [];
      page.on("pageerror", e => errors.push(e.message));
      await page.goto(url);
      await page.evaluate(() => document.fonts.ready);
      assert.equal(await page.evaluate(inspect), 120);
      const b = page.getByRole("button", {name:"Sit out B", exact:true}).first();
      await b.focus();
      await page.keyboard.press("Space");
      await page.getByRole("button", {name:"Sit out A", exact:true}).last().click();
      assert.equal(await page.locator("#left").innerText(), "B and A sit out. Only team 1 is full.");
      await page.getByRole("button", {name:/Leave out team 5/}).press("Enter");
      assert.equal(await page.locator("#orders .unused").count(), 4);
      assert.deepEqual(errors, []);
      await page.close();
      console.log(engine, width, "120 removals, 7 × 24 orders and keyboard actions passed");
    }
    const plain = await browser.newPage({javaScriptEnabled:false, viewport:{width:320, height:900}});
    await plain.goto(url);
    assert.equal(await plain.locator(".team .player:visible").count(), 24);
    assert.equal(await plain.locator(".team .out:visible").count(), 3);
    assert.equal(await plain.locator("button:visible").count(), 0);
    assert.ok(await plain.locator(".byline a").isVisible());
    await plain.close();
    if (process.argv.includes("--faults")) {
      const page = await browser.newPage({reducedMotion:"reduce"});
      for (const [fault, message] of [
        ["roster", /wrong roster/], ["short", /wrong surviving team/], ["tally", /wrong roster result/],
        ["win", /wrong winner/], ["hide", /hidden winner/], ["count", /wrong order count/],
        ["bound", /stale arrow bound/],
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
