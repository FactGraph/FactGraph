// Exercise the proof map in the public reader, including the reasons it shows.
"use strict";
const assert = require("node:assert/strict");
const { claims, premises, expected } = require("./bounds.cjs");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = new URL("?case=arrows", process.argv[2] || "http://127.0.0.1:8000/try/");

async function exercise({ claims, premises, settings, fault }) {
  const byId = id => document.getElementById(id);
  const check = (ok, msg) => { if (!ok) throw Error(msg); };
  function shown(el) {
    if (!el?.getClientRects().length) return "";
    for (let e = el; e; e = e.parentElement) {
      const css = getComputedStyle(e);
      if (css.visibility !== "visible" || +css.opacity === 0) return "";
    }
    return el.textContent.trim();
  }
  const update = byId("first-paper");
  if (fault === "date") update.hidden = true;
  const link = update?.querySelector("a");
  check(shown(update).includes("first paper") && shown(link).includes("upper bound to 119") &&
    link.getAttribute("href") === "../blog/which-arrow-can-you-spare/#team-bound", "missing later bound");
  const boxes = Array.from(document.querySelectorAll("#switches input"));
  const terms = el => Array.from(el.querySelectorAll("span:not(.and)"), shown).filter(Boolean);
  const paths = byId("paths");
  check(boxes.length === premises.length, "missing premise");
  let prev = settings.length - 1;
  for (let step = 0; step < settings.length; step++) {
    const mask = (settings.length - 1) ^ step ^ (step >> 1);
    const want = settings[mask];
    if (step) {
      boxes[Math.log2(prev ^ mask)].click();
      const end = performance.now() + 12000;
      while (byId("working").inert) {
        check(performance.now() < end, "reader timeout");
        await new Promise(done => requestAnimationFrame(done));
      }
    }
    prev = mask;
    if (step === 1 && fault === "tilt") byId("upper").textContent = "171";
    check(shown(byId("upper")) === String(want.upper ?? "–") &&
      shown(byId("lower")) === String(want.lower ?? "–"), "wrong bounds");
    boxes.forEach((box, i) => check(box.checked === want.on[i] &&
      shown(box.nextElementSibling) === premises[i], "wrong switch"));
    for (const [i, claim] of claims.entries()) {
      const verdict = want.routes[i].length ? "Supported" : "Open";
      if (fault === "answer" && i === 4) byId("judgement").querySelector(".badge").textContent = "Supported";
      check(shown(byId("judgement").querySelector("h3")) === claim &&
        shown(byId("judgement").querySelector(".badge")) === verdict, "wrong verdict");
      if (fault === "coverage" && i === 2) paths.querySelector(".joint strong").hidden = true;
      const common = paths.querySelector(".joint strong");
      const shared = common ? terms(common) : [];
      const actual = Array.from(paths.querySelectorAll(".pro li"), el =>
        [...shared, ...terms(el)].sort().join("|")).sort();
      check(JSON.stringify(actual) === JSON.stringify(want.routes[i]), "wrong reasons");
      check(document.documentElement.scrollWidth <= innerWidth, "horizontal overflow");
      byId("next").click();
    }
  }
}

(async () => {
  const settings = Array.from({length: 1 << premises.length}, (_, i) => expected(i));
  const browser = await driver.launch();
  try {
    for (const width of [1280, 320]) {
      const page = await browser.newPage({viewport: {width, height: 880}});
      const errors = [];
      page.on("pageerror", e => errors.push(e.message));
      const attempts = process.argv.includes("--faults") ?
        [["date", /missing later bound/], ["tilt", /wrong bounds/], ["coverage", /wrong reasons/], ["answer", /wrong verdict/]] : [];
      for (const [fault, pattern] of [...attempts, [null, null]]) {
        await page.goto(url.href);
        await page.waitForSelector("#board:visible", {timeout: 10000});
        const checked = page.evaluate(exercise, {claims, premises, settings, fault});
        if (fault) await assert.rejects(checked, pattern);
        else await checked;
      }
      await page.click("#edit");
      assert.ok(await page.locator("#range").isHidden());
      await page.fill("#source", "assumption | A\nclaim | B\nsupport | B | A");
      await page.click("#apply");
      await page.waitForSelector("#board:visible");
      assert.ok(await page.locator("#range").isHidden());
      assert.deepEqual(errors, []);
      console.log(engine, width, settings.length, "settings, five claims, custom edit and", attempts.length, "faults passed");
      await page.close();
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
