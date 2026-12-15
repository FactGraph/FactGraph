// Optional check of the actual controls and the rendered numbers.
// Run on the files here or pass the URL of the published calculator.
const assert = require("node:assert/strict");
const { join } = require("node:path");
const { readFileSync } = require("node:fs");
const { pathToFileURL } = require("node:url");
const pw = require(process.env.PLAYWRIGHT_PACKAGE || "playwright");
const url = process.argv[2] || pathToFileURL(join(__dirname, "../../docs/overlap/index.html")).href;

// A wrong input can leave every output unchanged. Compare the actual fields
// with the extract, without importing the script that populates them.
const csv = readFileSync(join(__dirname, "counts.csv"), "utf8").trim().split(/\r?\n/)
  .slice(1).map(line => line.split(","));
const activation = row => row.slice(3, 7).join(" ");
const inputs = {
  library: ["6", ["1 1", "3 3"]],
  pair: ["73", ["G_and_S_cingul-Mid-Ant", "G_front_middle"]
    .map(label => activation(csv.find(row => row[1] === label)))],
  marked: ["73", csv.filter(row => row[2].includes("d")).map(activation)],
  ones: ["2", ["1 1", "1 1"]],
  corners: ["2", ["2 0", "0 2"]]
};

async function check(name) {
  const browser = await pw[name].launch({ headless: true });
  try {
    const page = await browser.newPage({ hasTouch: true });
    page.setDefaultTimeout(6000);
    const errors = [];
    page.on("pageerror", e => errors.push(e.message));
    await page.goto(url);
    await page.locator("#register").waitFor();
    await page.evaluate(() => document.fonts.ready);
    const requests = [];
    page.on("request", r => requests.push(r.url()));
    const button = sel => page.locator(sel);
    const total = async expected => {
      const read = await page.locator(".score strong:visible").allTextContents();
      assert.deepEqual(read.map(Number), expected);
      const rows = await page.locator("#visits tbody tr").evaluateAll(lines =>
        lines.map(row => row.querySelectorAll('[aria-pressed="true"]').length));
      assert.deepEqual(rows, [1, 1, 3, 3]);
    };
    const result = async expected => {
      const read = await page.locator("#results td:visible").allTextContents();
      assert.deepEqual(read, expected.map(String));
    };
    const fits = async () => {
      const overflow = await page.evaluate(() => {
        const nodes = document.querySelectorAll("nav, h1, h2, button, td, th, p, li, table, input, textarea");
        return [...nodes].filter(node => {
          const box = node.getBoundingClientRect();
          return box.left < -1 || box.right > innerWidth + 1;
        }).map(node => node.outerHTML.slice(0, 60));
      });
      assert.deepEqual(overflow, []);
    };

    for (const width of [320, 390, 540, 768, 820, 1024, 1440]) {
      await page.setViewportSize({ width, height: 844 });
      await total([3, 2, 1]);
      await fits();
      const cells = page.locator("#visits tbody button");
      await cells.nth(22).tap();
      await cells.nth(0).focus();
      await page.keyboard.press("Escape");
      await total([3, 2, 1]);
      await cells.nth(22).tap();
      await cells.nth(18).tap();
      await total([4, 2, 2]);
      await button("#undo").click();
      await total([3, 2, 1]);
      await cells.first().focus();
      await page.keyboard.press("Enter");
      await page.keyboard.press("ArrowRight");
      await page.keyboard.press("Space");
      await total([3, 3, 0]);
      await button("#reveal").click();
      await total([4, 2, 2]);
      await button("#four").click();
      await total([4, 4, 0]);
      await button("#none").click();
      await total([0, 0, 0]);
      await fits();
      await button("#reset").click();
      await total([3, 2, 1]);
      assert.ok(await button("#undo").isDisabled());
      for (const [key, numbers] of [
        ["library", [0, 4, 0, 4, 0, 2]],
        ["pair", [0, 11, 0, 11, 0, 7]],
        ["marked", [0, 50, 0, 65, 0, 65]],
        ["ones", [0, 2, 0, 2, 0, 2]],
        ["corners", [0, 0, 2, 2, 2, 2]],
      ]) {
        await button('[data-example="' + key + '"]').click();
        await result(numbers);
        const raw = await page.inputValue("#counts");
        const rows = raw.split("\n").map(row => row.trim().replace(/ +/g, " "));
        assert.deepEqual([await page.inputValue("#population"), rows], inputs[key],
          "Check the numbers shown in the " + key + " example.");
        await page.locator(".result details").evaluate(details => { details.open = true; });
        await fits();
      }
      await page.fill("#population", "73");
      await page.fill("#counts", "69\t69\t67\t69");
      await result([]);
      await button("button[type=submit]").click();
      await result([55, 67, 55, 67, 0, 0]);
      for (const bad of ["1,\n1,3", "0 2\n3", "1.5", "74", ""]) {
        await page.fill("#counts", bad);
        await button("button[type=submit]").click();
        await result([]);
        assert.ok((await page.innerText("#err")).length > 0);
      }
      await button('[data-example="library"]').click();
      await result([0, 4, 0, 4, 0, 2]);
    }
    assert.deepEqual(errors, []);
    assert.deepEqual(requests, []);
    console.log(name, "passed at seven widths. No requests during the exercise.");
  } finally {
    await browser.close();
  }
}

(async () => {
  for (const name of (process.env.BROWSERS || "chromium webkit").split(" ")) await check(name);
})().catch(err => { console.error(err); process.exitCode = 1; });
