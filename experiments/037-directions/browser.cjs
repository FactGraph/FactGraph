// See README.md. Read the visible claims against the Python rows, not page state.
"use strict";
const { execFileSync } = require("node:child_process");
const { join } = require("node:path");
const assert = require("node:assert/strict");
const engine = process.env.BROWSER || "chromium";
const driver = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = process.argv[2] || "http://127.0.0.1:8000/blog/which-arrow-can-you-spare/";
const printed = execFileSync("python3", ["-B", join(__dirname, "vectors.py"), "9", "8", "3", "--list"],
  {encoding: "utf8"});
const vectors = printed.trim().split("\n").map(line => line.split(" ").map(Number));
assert.equal(vectors.length, 92);

function check({vectors, fault}) {
  const one = selector => document.querySelector(selector);
  const all = selector => [...document.querySelectorAll(selector)];
  const expect = (yes, message) => { if (!yes) throw Error(message); };
  function visible(element) {
    if (!element || !element.getClientRects().length) return false;
    for (let e = element; e; e = e.parentElement) {
      const css = getComputedStyle(e);
      if (css.visibility !== "visible" || +css.opacity === 0) return false;
    }
    return true;
  }
  const text = element => visible(element) ? element.textContent.trim() : "";
  const value = s => s.trim().replaceAll("−", "-");
  const buttons = all(".letters button");
  const rays = all(".ray");
  const angle = element => Number(element.getAttribute("transform").match(/rotate\(([^)]+)\)/)[1]);
  const radians = Math.PI / 180;
  expect(buttons.length === 7 && rays.length === 7, "seven letters");
  for (const [i, button] of buttons.entries()) {
    button.click();
    if (i === 4 && fault === "line") one("#cut").setAttribute("transform", "rotate(0)");
    const gold = [];
    for (const [j, ray] of rays.entries()) {
      expect(Math.abs(angle(ray) - angle(rays[0]) - j * 360 / 7) < .0001, "unequal arcs");
      const inGold = Math.cos((angle(ray) - angle(one("#cut"))) * radians) > 0 && j !== i;
      expect(visible(ray.querySelector('use[href="#shaft"]')) === (j !== i), "wrong gap");
      expect(inGold === ray.classList.contains("hit"), "line and colours disagree");
      if (inGold) gold.push(text(buttons[j]));
    }
    expect(gold.length === 2 && text(one("#seven")).includes(gold.join(" and ")), "wrong caption");
  }
  one("#restore").click();
  expect(all(".ray.hit").length === 3 && all(".ray.removed").length === 0, "restore all");

  const choices = all(".grid input");
  expect(choices.length === 92 && choices[10].checked, "start on arrow 11");
  one("#experiment summary").click();
  const table = all("#products tr");
  expect(table.length === 92 && visible(one("#products")), "product table");
  expect(one(".sums").scrollWidth <= one(".sums").clientWidth + 1, "table overflows");
  const number = s => value(s).split(", ").map(Number);
  for (const [i, choice] of choices.entries()) {
    choice.click();
    if (i === 54 && fault === "hide") one("#vector").style.visibility = "hidden";
    if (i === 78 && fault === "score") table[78].cells[2].textContent = "5";
    if (i === 91 && fault === "claim") one("#conclusion").textContent = "Three hits.";
    const w = text(one("#vector"));
    expect(/^\([012](, [012]){8}\)$/.test(w), "missing direction");
    expect(text(one("#prompt")).includes("arrow " + (i+1) + ","), "wrong number");
    const z = number(w.slice(1, -1));
    expect(z.reduce((a,b) => a+b) === 4, "outside plane");
    const scores = vectors.map(row => row.reduce((s, a, j) => s + a*z[j], 0));
    const hits = scores.flatMap((s, j) => j !== i && s > 0 ? [j+1] : []);
    expect(scores[i] > 0 && hits.length === 2, "deletion does not work");
    const [x, y] = hits;
    expect(text(one("#conclusion")) === "Only two hits. Arrow " + x + " scores " + scores[x-1] +
      " and arrow " + y + " scores " + scores[y-1] + ".", "wrong claim");
    expect(text(one("#sample")) === "Arrow " + (i+1) + " would score " + scores[i] +
      ". Of the 91 left, " + scores.filter(s => s === 0).length + " score zero and " +
      scores.filter(s => s < 0).length + " score below zero.", "wrong sign counts");
    for (const [j, row] of table.entries()) {
      const id = String(j+1);
      const marked = choices[j].parentElement;
      expect(text(marked) === id && choices[j].checked === (i === j), "wrong selection");
      expect(marked.classList.contains("positive") === hits.includes(j+1), "wrong highlight");
      expect(text(row.cells[0]) === id + (j === i ? " out" : ""), "row label");
      expect(value(text(row.cells[1])) === vectors[j].join(" "), "wrong coordinates");
      expect(value(text(row.cells[2])) === String(scores[j]), "wrong product");
    }
  }
  one("#challenge summary").click();
  expect(text(one("#answer")) === "3 positive, 20 zero and 69 negative.", "all 92 restored");
  one("[data-direction]:last-child").click();
  expect(text(one("#answer")) === "56 positive, 8 zero and 28 negative.", "negative ninth axis");
  const field = one("#try-vector");
  field.value = "0 0 0 0 0 0 0 0 1";
  field.dispatchEvent(new Event("input"));
  expect(text(one("#answer")) === "28 positive, 8 zero and 56 negative.", "positive ninth axis");
  field.value = "0 0 0 0 0 0 0 0 0";
  field.dispatchEvent(new Event("input"));
  expect(text(one("#answer")).includes("zero vector") && !text(one("#positive")), "stale hit list");
  field.value = "1, 1, 1, 0, 0, 0, 0, 0, 0";
  field.dispatchEvent(new Event("input"));
  expect(text(one("#answer")) === "3 positive, 5 zero and 84 negative." &&
    text(one("#positive")).endsWith("1, 2, 3"), "custom direction");
  expect(document.documentElement.scrollWidth <= innerWidth, "page overflows");
  const update = one("#team-bound");
  const bounds = one("#team-bound strong:last-of-type");
  if (fault === "bound") bounds.textContent = "92 and 171";
  expect(text(bounds) === "92 and 119", "stale bound");
  const ceiling = one("#team-bound strong:nth-of-type(2)");
  if (fault === "ceiling") ceiling.textContent = "118";
  expect(text(ceiling) === "119" && text(update).includes("144 arrows") &&
    text(update).includes("27 for witnesses"), "wrong update");
  const issue = new URL(one('a[href*="issues/new"]').href);
  expect(issue.searchParams.get("claim") === "https://factgraph.org/blog/which-arrow-can-you-spare/" &&
    [...issue.searchParams.keys()].join() === "template,claim", "unexpected data in issue link");
}

(async () => {
  const browser = await driver.launch({headless:true});
  try {
    for (const width of [1280, 320]) {
      const page = await browser.newPage({viewport:{width, height:900}});
      const errors = [];
      page.on("pageerror", e => errors.push(String(e)));
      await page.goto(url);
      await page.evaluate(() => document.fonts.ready);
      await page.evaluate(check, {vectors});
      await page.locator('.grid input:checked').focus();
      await page.keyboard.press("ArrowLeft");
      assert.equal(await page.locator(".grid input:checked").inputValue(), "91");
      assert.match(await page.locator("#prompt").textContent(), /arrow 91,/);
      assert.deepEqual(errors, []);
      await page.close();
      console.log(engine, width, "7 gaps, 92 choices, 8464 displayed products and keyboard selection passed");
    }
    const plain = await browser.newPage({javaScriptEnabled:false, viewport:{width:320, height:860}});
    await plain.goto(url);
    assert.ok(await plain.locator(".math").isVisible());
    assert.ok(await plain.locator("#experiment").isHidden());
    assert.equal(await plain.locator(".dial text:visible").count(), 7);
    assert.ok(await plain.locator(".byline a").isVisible());
    await plain.close();

    if (process.argv.includes("--faults")) {
      const page = await browser.newPage();
      for (const [fault, message] of [
        ["line", /line and colours disagree/], ["hide", /missing direction/],
        ["score", /wrong product/], ["claim", /wrong claim/], ["bound", /stale bound/],
        ["ceiling", /wrong update/],
      ]) {
        await page.goto(url);
        await page.evaluate(() => document.fonts.ready);
        await assert.rejects(page.evaluate(check, {vectors, fault}), message);
        console.log(engine, "rejected", fault);
      }
    }
  } finally {
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
