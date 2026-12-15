// Run against a local HTTP server with Playwright. No survey files are needed.
"use strict";

const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const browserType = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/the-question-we-skipped/";

const totals = require("./audits.json").even;
const endings = require("./orders.json").totals.endings;

async function check({totals, endings}) {
  const get = id => document.getElementById(id);
  function expect(ok, message) {
    if (!ok) throw new Error(message);
  }
  function visible(e) {
    if (!e || !e.getClientRects().length) return false;
    for (let p = e; p; p = p.parentElement) {
      const css = getComputedStyle(p);
      if (css.visibility !== "visible" || +css.opacity === 0) return false;
    }
    return true;
  }
  function fits(selector) {
    for (const item of document.querySelectorAll(selector)) {
      if (!visible(item)) continue;
      const rect = item.getBoundingClientRect();
      expect(rect.left >= -1 && rect.right <= document.documentElement.clientWidth + 1,
        "Overflow in " + selector + " at " + rect.right);
    }
  }
  const prices = [1, 2, 3, 4, 5, 6];
  const mira = ["No", "Yes", "Yes", "Yes", "Yes", "Yes"];
  const ben = ["No", "No", "No", "No", "No", "Yes"];
  const probes = [...document.querySelectorAll(".fares button")];
  const initial = (j) => document.querySelector('[data-first="' + j + '"]');
  function compare(first, second) {
    expect(visible(get("heard")), "Invisible first reply");
    expect(visible(get("compare")) && visible(get("reply")) && visible(get("difference")),
      "Missing comparison");
    expect(initial(first).getAttribute("aria-pressed") === "true", "Wrong first price");
    expect(probes[second-1].getAttribute("aria-pressed") === "true", "Wrong check");
    const form = Array(6).fill(first === 1 ? "No" : "Yes");
    expect(get("heard").innerText.startsWith("Mira says " + form[0].toLowerCase() + "."),
      "Wrong first reply");
    const check = get("reply").innerText;
    expect(check.includes("Mira says " + mira[second-1].toLowerCase() + ".") &&
      check.includes(mira[second-1] === form[0] ? "fits the rule" : "breaks the rule"),
    "Wrong second reply");
    for (const [id, who, want] of [["filled", "Form", form], ["mira", "Mira", mira], ["ben", "Ben", ben]]) {
      const cells = [...get(id).cells].filter(visible);
      expect(cells.map(c => c.innerText).join() === [who, ...want].join(), "Wrong answers on " + id);
      for (let i = 0; i < 6; i++) {
        const under = getComputedStyle(cells[i+1]).textDecorationLine.includes("underline");
        expect(under === (want[i] !== form[i]), "Wrong error marks on " + id);
      }
    }
    const message = get("difference").innerText;
    expect(message.includes(first === 1 ? "five answers for Mira and one for Ben" :
      "one answer for Mira and five for Ben"), "Wrong number of misses");
  }
  expect(!visible(get("second")) && !visible(get("compare")), "Revealed too early");
  for (const j of [1, 6]) {
    initial(j).click();
    expect(visible(get("second")) && !visible(get("compare")), "Missing choice of a check");
    for (const k of prices) {
      expect(visible(probes[k-1]) === (k !== j), "Offered the wrong prices");
      if (k === j) continue;
      probes[k-1].click();
      compare(j, k);
      get("reverse").click();
      compare(7 - j, k === 7 - j ? j : k);
      get("reverse").click();
      compare(j, k);
      fits("button, th, td, legend, summary, .poster img");
    }
  }
  const amount = s => {
    const [num, den = 1] = s.split("/").map(Number);
    return String(num/den);
  };
  const stat = totals.skipped.toLocaleString("en-US");
  const summaries = [...document.querySelectorAll(".prose > p > strong")].filter(visible);
  expect(summaries.map(b => b.innerText).join("|") ===
    [totals["people with errors"] + " people", stat, totals.wrong, amount(totals["errors seen directly"])].join("|"),
    "Wrong survey totals");
  const result = summaries[1].parentElement.innerText;
  expect(result.includes("finished all " + totals.people + " interviews") &&
    result.includes("filled in " + stat + " choices") &&
    result.includes("got " + totals.wrong + " of those guesses wrong"), "Swapped numbers");
  expect(document.querySelector("aside").innerText.includes(endings + " ways those " +
    totals["people with errors"] + " interviews could end"), "Wrong number of endings");
  const ledger = [...document.querySelectorAll(".ledger tbody tr")].map(r =>
    [...r.cells].filter(visible).map(td => td.innerText).join());
  const payment = group => [amount(group["asked again"]), amount(group.contradictions)].join();
  expect(ledger.length === 2 && ledger[0] === "All or none," + payment(totals.sheet) &&
    ledger[1] === "Half for each," + payment(totals.half), "Wrong check counts");
  get("workbench").open = true;
  const edits = [...document.querySelectorAll(".edit button")];
  const presets = [...document.querySelectorAll(".presets button")];
  const output = get("explain");
  const wait = async () => {
    const end = performance.now() + 9000;
    while (!output.textContent || output.textContent.startsWith("Checking")) {
      expect(performance.now() < end, "No reader response");
      await new Promise(resolve => setTimeout(resolve, 8));
    }
    expect(visible(output), "Missing explanation");
  };
  await wait();
  // Compare with all seven monotone price cutoffs, independently of the
  // graph construction and the reader. A cutoff can explain a tie either way.
  async function verify(bits) {
    await wait();
    const invitation = document.querySelector('aside a[href*="/issues/new"]');
    const note = "https://factgraph.org/blog/the-question-we-skipped/";
    expect(visible(invitation) && invitation.href ===
      "https://github.com/FactGraph/FactGraph/issues/new?template=check.yml&claim=" +
      encodeURIComponent(note), "Expected just the public note in the feedback link");
    const replies = prices.map((_,i) => bits >> i & 1 ? "Yes" : "No");
    expect(edits.filter(visible).map(b => b.lastChild.textContent).join() === replies.join(),
      "Lost edited replies for " + bits);
    const differences = Array.from({length: 7}, (_,k) => ((1 << k) - 1) ^ bits);
    const minimal = differences.filter(x => !differences.some(y => y !== x && (x & y) === y));
    if (minimal[0] === 0) {
      expect(output.innerText === "One price for a minute could explain all six answers.",
        "Unexpected conflict for " + bits);
    } else {
      const mismatches = prices.flatMap(i => prices.filter(j =>
        j > i && replies[i-1] === "No" && replies[j-1] === "Yes")).length;
      expect(output.innerText.startsWith(mismatches === 1 ? "One conflicting pair." :
        mismatches + " conflicting pairs."), "Wrong number of conflicts for " + bits);
      const expected = minimal.map(x => prices.filter((_,i) => x >> i & 1).join(", ")).sort();
      const seen = [...output.querySelectorAll("li")].filter(visible).map(li => li.innerText).sort();
      expect(seen.join(";") === expected.join(";"), "Wrong repair list for " + bits);
    }
    fits(".edit button, .presets button, #explain li");
  }
  await verify(62);
  presets[1].click();
  await verify(32);
  for (let i = 0; i < 64; i++) {
    for (const [j,b] of edits.entries()) {
      if ((b.lastChild.textContent === "Yes") !== Boolean(i >> j & 1)) b.click();
    }
    await verify(i);
  }
  presets[0].click();
  await verify(62);
  return "10 follow-ups, both first prices and 64 reply sheets";
}

// Each variant changes the page in this tab only. Match the intended
// failure, so a timeout or unrelated exception doesn't count as success.
async function faults(browser) {
  for (const [change, message] of [
    [() => { document.querySelector('aside a[href*="/issues/new"]').href += "&sheet=62"; },
      /Expected just the public note/],
    [() => { document.querySelector("#heard").style.display = "none"; }, /Invisible first reply/],
    [() => { document.querySelector(".ledger tbody td:last-child").textContent = "40"; }, /Wrong check counts/],
    [() => { document.querySelector(".prose > p:nth-of-type(1)").textContent += " "; }, null],
    [() => { document.querySelectorAll(".prose > p > strong")[1].textContent = "1,328"; }, /Wrong survey totals/],
    [() => { document.querySelectorAll(".prose > p > strong")[2].textContent = "91"; }, /Wrong survey totals/],
    [() => { document.styleSheets[1].insertRule(".responses .wrong {text-decoration:none!important}"); },
      /Wrong error marks/],
    [() => { document.styleSheets[1].insertRule("#explain li:nth-child(2) {display:none}"); },
      /Wrong repair list/],
  ]) {
    const page = await browser.newPage();
    try {
      await page.goto(url);
      await page.evaluate(change);
      const run = () => page.evaluate(check, {totals, endings});
      if (message) await assert.rejects(run, message);
      else await run();
    } finally {
      await page.close();
    }
  }
  console.log(engine, "rejected seven faults and accepted a harmless change");
}

(async () => {
  const browser = await browserType.launch({headless:true});
  try {
    if (process.argv.includes("--faults")) await faults(browser);
    for (const width of [1280, 320]) {
      const page = await browser.newPage({viewport:{width, height:900}});
      const errors = [];
      page.on("pageerror", e => errors.push(String(e)));
      await page.goto(url);
      await page.evaluate(() => document.fonts.ready);
      const result = await page.evaluate(check, {totals, endings});
      assert.deepEqual(errors, []);
      await page.close();
      console.log(engine, width, result);
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
