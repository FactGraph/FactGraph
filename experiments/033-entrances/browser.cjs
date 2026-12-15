// Optional. Serve docs/ locally, or pass the full note URL.
"use strict";
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/the-third-entrance/";

async function check(page, expected) {
  const invitation = page.locator('aside a[href*="/issues/new"]');
  assert(await invitation.isVisible());
  assert.equal(await invitation.getAttribute("href"),
    "https://github.com/FactGraph/FactGraph/issues/new?template=check.yml&claim=" +
    encodeURIComponent("https://factgraph.org/blog/the-third-entrance/"),
    "Expected just the public note in the feedback link");
  const actual = await page.evaluate(() => {
    const visible = el => el.getBoundingClientRect().width > 0 &&
      el.getBoundingClientRect().height > 0 && getComputedStyle(el).visibility === "visible" &&
      Number(getComputedStyle(el).opacity) > 0;
    const value = id => {
      const el = document.getElementById(id);
      return visible(el) ? el.textContent.trim() : "hidden";
    };
    return {
      lost: ["EL611", "EL612", "EL615", "EL609", "EL610"].map(value),
      values: ["both-value", "all-value", "east", "alone", "none", "available"].map(value),
      marks: ["east", "alone", "none"].map(kind =>
        [...document.querySelectorAll("#strip ." + kind)].filter(visible).length),
      overflow: document.documentElement.scrollWidth > innerWidth
    };
  });
  assert.deepEqual(actual.lost, ["96", "37", "20", "0", "0"], "source figures");
  assert.deepEqual(actual.marks, expected.slice(2, 5), "minute marks");
  assert.deepEqual(actual.values, expected.map(String), "visible counts");
  assert.equal(actual.overflow, false);
}

async function run(page) {
  const errors = [];
  page.on("pageerror", e => errors.push(e.message));
  await page.goto(url);
  await page.waitForSelector("#try:visible");
  await page.evaluate(() => document.fonts.ready);
  const start = [20, 20, 17, 0, 20, 17];
  const only = [37, 20, 0, 17, 20, 17];
  await check(page, start);
  await page.locator("#both").press("End");
  await check(page, only);
  await page.locator("#access").press("Space");
  await check(page, [37, 20, 0, 17, 20, 0]);
  await page.locator("#access").check();
  await page.locator("#all").press("Home");
  await check(page, [37, 0, 0, 37, 0, 37]);
  await page.locator("#all").press("End");
  await page.locator("#both").fill("7");
  await check(page, [7, 7, 30, 0, 7, 30]);
  await page.locator("#both").press("Home");
  await check(page, [0, 0, 37, 0, 0, 37]);
  assert(await page.locator("#all").isDisabled());
  await page.locator("#reset").click();
  await check(page, start);
  assert(await page.locator("#all").isEnabled());

  // Preserve the totals while permuting the marks, then break two displays.
  await page.locator("#both").press("End");
  await page.locator("#strip").evaluate(el => el.append(el.firstChild));
  await check(page, only);
  const mark = page.locator("#strip .alone").first();
  await mark.evaluate(el => { el.style.visibility = "hidden"; });
  await assert.rejects(check(page, only), /minute marks/);
  await mark.evaluate(el => { el.style.visibility = ""; });
  await check(page, only);
  await page.locator("#EL612").evaluate(el => { el.textContent = "38"; });
  await assert.rejects(check(page, only), /source figures/);
  assert.deepEqual(errors, []);
}

(async () => {
  const browser = await driver.launch();
  try {
    for (const width of [360, 1280]) {
      const page = await browser.newPage({ viewport: { width, height: 810 } });
      page.setDefaultTimeout(10000);
      await run(page);
      await page.close();
      console.log(engine, width, "passed including two display faults");
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
