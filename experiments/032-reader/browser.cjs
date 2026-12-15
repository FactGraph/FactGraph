// Optional end-to-end check. Use a static copy of docs/ served over HTTP.
"use strict";

const assert = require("node:assert/strict");
const { readFileSync, mkdtempSync, rmSync } = require("node:fs");
const { join } = require("node:path");
const { tmpdir } = require("node:os");
const engine = process.env.BROWSER || "chromium";
const launch = require(process.env.PLAYWRIGHT_PACKAGE || "playwright")[engine];
const url = new URL(process.argv[2] || "http://127.0.0.1:8000/try/");
const scratch = mkdtempSync(join(tmpdir(), "reader-"));

async function ready(page) {
  await page.waitForSelector("#board:visible");
  await page.waitForFunction(() => !document.querySelector("#working").inert);
  assert.equal(await page.isVisible("#problem"), false);
}

async function fits(page) {
  const good = await page.evaluate(() => {
    const width = document.documentElement.clientWidth;
    return document.documentElement.scrollWidth <= width &&
      Array.from(document.querySelectorAll("button, #switches label, #source")).every(el => {
        const r = el.getBoundingClientRect();
        return r.left >= -1 && r.right <= width + 1;
      });
  });
  assert(good, "a control extends beyond the viewport");
}

async function verdict(page, value) {
  await ready(page);
  assert.equal(await page.textContent("#judgement .badge"), value);
  assert.equal(await page.textContent("#compact .badge"), value);
}

// Walk a Gray code starting from the published settings. Each step
// flips one checkbox. Predict the result directly from those boxes.
async function allSettings(page, shared = false, firstOnly = false) {
  await page.evaluate(async ([linked, limit]) => {
    const byId = id => document.getElementById(id);
    const ids = ["o1","o2","o3","o4","a1","a2","a3"];
    const names = [
      "Courier report", "Herald report", "Wire report", "Gate log at 21:04",
      "The guard identified the right van", "The log uses UTC", "The log uses local time"
    ];
    // Recover each visible explanation. A list with three papers is
    // insufficient if the text naming their shared premise has vanished.
    const visible = el => el.getClientRects().length && getComputedStyle(el).visibility === "visible";
    function explanations(selector) {
      const group = document.querySelector("#paths " + selector);
      const terms = (el, query) => Array.from(el.querySelectorAll(query))
        .filter(visible).map(x => x.innerText);
      const common = terms(group, ".joint strong > span:not(.and)");
      const paths = Array.from(group.querySelectorAll("li")).filter(visible)
        .map(li => common.concat(terms(li, "span:not(.and)")));
      // A caption can disagree with a perfectly good list.
      if (common.length) {
        const count = terms(group, ".joint .qual")[0];
        const expected = paths.length === 2 ? "Both routes need" : "All " + paths.length + " routes need";
        if (count !== expected) throw Error("Wrong route count");
      }
      return paths;
    }
    const key = sets => JSON.stringify(sets.map(row => row.slice().sort()).sort());
    const start = linked ? 47 : 63;
    let prev = start;
    // One final step closes the cycle and restores the starting file.
    for (let i = 0; i <= limit; i++) {
      const code = i % 128;
      const mask = start ^ code ^ (code >> 1);
      if (prev !== mask) {
        byId("premise-" + ids[Math.log2(prev ^ mask)]).click();
        while (byId("working").inert) await new Promise(resolve => requestAnimationFrame(resolve));
      }
      prev = mask;
      const bits = ids.map((id,j) => {
        const box = byId("premise-" + id);
        if (box.checked !== Boolean(mask & (1 << j))) throw Error("Wrong switch " + id);
        const label = box.nextElementSibling;
        if (!visible(label) || label.innerText !== names[j]) throw Error("Wrong label " + id);
        return box.checked;
      });
      const [a,b,c,log,guard,utc,local] = bits;
      const counted = log && (!linked || guard);
      const early = ((a || b || c) && guard) || (counted && local);
      const late = counted && utc;
      const papers = guard ? names.slice(0,3).filter((_,n) => bits[n]) : [];
      const forEarly = papers.map(name => [name, names[4]]);
      const logNeeds = linked ? [names[3], names[4]] : [names[3]];
      if (counted && local) forEarly.push([...logNeeds, names[6]]);
      const forLate = late ? [[...logNeeds, names[5]]] : [];
      if (key(explanations(".pro")) !== key(forEarly) || key(explanations(".con")) !== key(forLate)) {
        throw Error("Wrong explanation at setting " + mask);
      }
      const expected = early ? (late ? "Contested" : "Supported") : (late ? "Refuted" : "Open");
      const name = "The van arrived before the bell";
      if (byId("judgement").querySelector("h3").innerText !== name ||
          byId("compact").querySelector(".claim").textContent !== name ||
          byId("position").innerText !== "1 of 3") throw Error("Wrong claim");
      if (byId("board").hidden || byId("judgement").querySelector(".badge").textContent !== expected ||
          byId("compact").querySelector(".badge").textContent !== expected ||
          byId("clashes").textContent.includes("Two clock settings") !== (utc && local)) {
        throw Error("Wrong conclusion at setting " + mask);
      }
    }
  }, [shared, firstOnly ? 0 : 128]);
  await verdict(page, shared ? "Open" : "Contested");
}

// Negative controls. Change one displayed fact in this tab, run the
// same check on the opening state and require the intended failure.
async function challenge(page) {
  const cases = [
    ["#paths .pro .joint", "hidden", true, /Wrong explanation/],
    ["#premise-a2", "checked", false, /Wrong switch a2/],
    ["#premise-a2 + span", "textContent", "The log uses local time", /Wrong label a2/],
    ["#paths .pro .joint .qual", "textContent", "All 4 routes need", /Wrong route count/],
    ["#judgement h3", "textContent", "The van arrived after the bell", /Wrong claim/]
  ];
  for (const [selector, key, wrong, error] of cases) {
    const change = value => page.locator(selector).evaluate((el, [field, val]) => {
      const before = el[field];
      el[field] = val;
      return before;
    }, [key, value]);
    const actual = await change(wrong);
    try {
      await assert.rejects(allSettings(page, false, true), error);
    } finally {
      await change(actual);
    }
  }
}

async function exercise(page) {
  await page.goto(url.href);
  await verdict(page, "Contested");
  await fits(page);
  assert.match(await page.textContent("#hint"), /assuming UTC/);
  assert.equal(await page.locator("#paths .pro li").count(), 3);
  await challenge(page);
  await allSettings(page);
  await page.click("#reset");
  await verdict(page, "Contested");

  await page.click("#premise-a1");
  await verdict(page, "Refuted");
  await page.click(".opposite");
  await verdict(page, "Supported");
  await page.click("#next");
  assert.match(await page.textContent("#judgement h3"), /guard said/);
  await page.click("#next");
  await page.click("#premise-a2");
  await verdict(page, "Open");
  assert.match(await page.textContent("#hint"), /Neither/);
  await page.click("#premise-a2");
  await verdict(page, "Refuted");
  await page.click("#change");
  assert(!await page.isVisible("#board"));
  await fits(page);
  const edited = await page.inputValue("#source");
  assert.equal(edited.match(/Gate log at 21:04 ; The guard/g).length, 2);
  await page.click("#apply");
  await verdict(page, "Open");
  await fits(page);
  await allSettings(page, true);
  const download = page.waitForEvent("download");
  await page.click("#save");
  const copy = await download;
  assert.equal(copy.suggestedFilename(), "argument.graph");
  const path = join(scratch, copy.suggestedFilename());
  await copy.saveAs(path);
  const saved = readFileSync(path, "utf8");
  // Toggling a switch may move its line to the end of the file.
  const normalize = s => s.split("\n").filter(Boolean).sort();
  assert.deepEqual(normalize(saved), normalize(edited));
  assert.match(edited, /without \| The guard identified/);
  page.once("dialog", dialog => dialog.accept());
  await page.click("#reset");
  await verdict(page, "Contested");

  await page.click("#edit");
  const action = page.waitForEvent("filechooser");
  await page.click("#open");
  await (await action).setFiles(path);
  await page.waitForFunction(text => document.getElementById("source").value === text, saved);
  await page.click("#apply");
  await verdict(page, "Open");
  assert(!await page.isChecked("#premise-a1"));
  await page.click("#edit");
  await page.fill("#source", "claim | 道\n# comment\nsupport | 道 | missing");
  await page.click("#apply");
  await page.waitForSelector("#problem:visible");
  assert(!await page.isVisible("#board"));
  assert.match(await page.textContent("#problem"), /Line 3 .*missing/);
  assert.equal(await page.locator("#source").evaluate(t =>
    t.value.slice(t.selectionStart, t.selectionEnd)), "support | 道 | missing");
  await page.fill("#source", "猫".repeat(6000));
  await page.click("#apply");
  await page.waitForSelector("#problem:visible");
  assert.match(await page.textContent("#problem"), /16 KiB/);
  await page.click("#cancel");
  await verdict(page, "Open");
  await page.click("#edit");
  const custom = [
    "observation | <b>店</b>", "claim | " + "路".repeat(180),
    "task | Visit", "support | Visit | <b>店</b>"
  ].join("\n");
  await page.fill("#source", custom);
  await page.press("#source", "Control+Enter");
  await verdict(page, "Open");
  assert(!await page.isVisible("#depot"));
  assert.equal(await page.textContent("#switches label"), "<b>店</b>");
  await fits(page);
  await page.click("#back");
  await verdict(page, "Closed");
  await page.click("#premise-o1");
  await verdict(page, "Open");
  if (await page.isVisible(".peek")) {
    await page.click(".peek");
    await page.waitForSelector("#conclusion:focus");
  }
}

async function records(page) {
  await page.goto(new URL("?case=checks", url).href);
  await verdict(page, "Supported");
  await fits(page);
  assert(await page.isVisible("#checks"));
  assert(!await page.isVisible("#challenge"));
  assert.equal(await page.locator("#paths .pro li").count(), 2);
  const display = page.locator("#switches label").filter({ hasText:"The page and display test" });
  await display.click();
  await verdict(page, "Supported");
  assert.equal(await page.locator("#paths .pro li").count(), 1);
  await page.click("#next");
  await verdict(page, "Open");
  await page.click("#next");
  await verdict(page, "Supported");
  await page.click("#next");
  await verdict(page, "Open");
  await page.click("#reset");
  await verdict(page, "Supported");
  await page.click("#premise-o1");
  await verdict(page, "Open");
  await page.click("#edit");
  assert(!await page.isVisible("#shared"));
  await fits(page);
}

// Delay the second request inside the worker. The page should stop the
// worker, show the pending text and allow another check in a new worker.
async function timeout(page) {
  let first = true;
  await page.route("**/reader.js?*", route => {
    if (!first) return route.continue();
    first = false;
    const js = readFileSync(join(__dirname, "../../docs/try/reader.js"), "utf8");
    return route.fulfill({ contentType: "text/javascript", body: js +
      "\nconst answer = self.onmessage; let called = false;\n" +
      "self.onmessage = e => { if (called) postMessage({started:true});" +
      "else { called = true; answer(e); } };"
    });
  });
  await page.goto(url.href);
  await verdict(page, "Contested");
  await page.click("#premise-a1");
  await page.waitForSelector("#problem:visible");
  assert.match(await page.textContent("#problem"), /took too long/);
  assert(!await page.isVisible("#board"));
  await page.click("#apply");
  await verdict(page, "Refuted");
}

async function run() {
  const browser = await launch.launch();
  try {
    for (const width of [1280, 360]) {
      const page = await browser.newPage({ viewport:{width, height:810} });
      page.setDefaultTimeout(10000);
      const errors = [];
      page.on("pageerror", e => errors.push(e.message));
      page.on("request", r => {
        if (r.url().startsWith("blob:")) return;
        const location = new URL(r.url());
        if (location.origin !== url.origin || r.method() !== "GET" ||
            (location.search && location.search !== "?case=checks" && !/^\?v=\d+$/.test(location.search))) errors.push(r.url());
      });
      await exercise(page);
      await records(page);
      assert.deepEqual(errors, []);
      console.log(engine, width, "five damaged displays rejected, 256 readings and explanations, edits, errors, saved file, reload and project example passed");
      await page.close();
    }
    const page = await browser.newPage();
    page.setDefaultTimeout(10000);
    await timeout(page);
    console.log(engine, "worker timeout and retry passed");
  } finally {
    await browser.close();
  }
}
run().catch(error => {
  console.error(error);
  process.exitCode = 1;
}).finally(() => rmSync(scratch, { recursive:true }));
