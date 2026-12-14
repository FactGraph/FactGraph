// Optional independent render check. See README.md for the Playwright command.
const assert = require("node:assert/strict");
const {pathToFileURL} = require("node:url");
const path = require("node:path");
const pw = require(process.env.PLAYWRIGHT_PACKAGE || "playwright");

const url = process.argv[2] || pathToFileURL(path.join(__dirname, "../../docs/check/index.html")).href;

// Same half-open intervals as tests/page91.rs, in hundredths above 8080.
// Test one point in each interval and one beyond each end.
function answers(cap, mask) {
  const ranges = [
    [447, 549], [497, mask & 32 ? 549 : 599], [mask & 64 ? 500 : 450, 554],
    [550, 650], [446, 550],
  ];
  let clash = true, wrong = !!(mask & 8), digits = true, bare = true, fits = false;
  for (let y = 445; y <= 650; y++) {
    const misses = ranges.filter(([a, b], i) => (mask & (1 << i)) && (y < a || y >= b)).length;
    if (!misses) clash = false;
    if (cap && misses <= cap) {
      fits = true;
      wrong = wrong && (y < 550 || y >= 650);
      digits = digits && y >= 450 && y < 550;
      bare = bare && y >= 500 && y < 550;
    }
  }
  assert.ok(!cap || fits);
  return [
    cap && digits ? "8085" : "Open",
    cap && bare ? "No dot" : "Mark open",
    clash ? "Yes" : "Open",
    cap && wrong ? "Wrong" : mask & 8 ? "Open" : "Hidden",
  ];
}

async function check(name) {
  const browser = await pw[name].launch({headless: true});
  try {
    const page = await browser.newPage();
    await page.goto(url);
    const cases = await page.evaluate(() => {
      const rows = [], ids = ["n22", "n31", "n42", "n43", "n44", "dot31", "dot42"];
      function visible(kind) {
        return [...document.querySelectorAll(".answer ." + kind)]
          .filter(node => node.getClientRects().length)
          .map(node => node.innerText.trim());
      }
      for (const [cap, id] of ["any", "one", "two"].entries()) {
        document.getElementById(id).checked = true;
        for (let mask = 0; mask < 128; mask++) {
          ids.forEach((key, i) => { document.getElementById(key).checked = !!(mask & (1 << i)); });
          const seen = ["digit", "mark", "clash", "wrong"].map(visible);
          rows.push({cap, mask, seen});
        }
      }
      return rows;
    });
    assert.equal(cases.length, 384);
    for (const {cap, mask, seen} of cases) {
      const expected = answers(cap, mask).map(label => [label]);
      assert.deepEqual(seen, expected, JSON.stringify({name, cap, mask, seen, expected}));
    }
    console.log(name, "matched all four labels in", cases.length, "settings.");
  } finally {
    await browser.close();
  }
}

async function main() {
  for (const name of (process.env.BROWSERS || "chromium webkit").split(" ")) await check(name);
}
main().catch(error => { console.error(error); process.exitCode = 1; });
