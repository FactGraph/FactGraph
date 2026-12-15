// Exercise the note in real browsers. Never import either page script.
const assert = require("node:assert/strict");
const { join } = require("node:path");
const { readFileSync } = require("node:fs");
const { pathToFileURL } = require("node:url");
const pw = require(process.env.PLAYWRIGHT_PACKAGE || "playwright");
const url = process.argv[2] ||
  pathToFileURL(join(__dirname, "../../docs/blog/the-same-27/index.html")).href;

const input = readFileSync(join(__dirname, "counts.csv"), "utf8")
  .trim().split(/\r?\n/).map(row => row.split(","));
const a = input.find(r => r[1] === "Pole_occipital").slice(3, 7).map(Number);
const b = input.find(r => r[1] === "G_front_sup").slice(7).map(Number);
const headings = ["fictional_person", ...input[0].slice(3), "pairs", "repeated"];
const textOfRows = table => Array.from(table.rows, row => Array.from(row.cells, c => c.textContent));

async function verify(page, t, m, download = false) {
  const read = await page.evaluate(() => {
    const find = id => document.getElementById(id);
    const hits = kind => Array.from(find("rings").querySelectorAll(kind),
      path => path.classList.contains("hit") ? 1 : 0);
    return {
      counts: ["overlap", "both", "shared", "shared-value", "repeat", "repeat-value"]
        .map(k => Number(find(k).value)),
      range: [Number(find("repeat").min), Number(find("repeat").max)],
      face: hits(".face"), symbols: hits(".symbol"),
      labels: [...find("bars").querySelectorAll("strong")].map(el => Number(el.textContent)),
      csv: find("csv").href,
      link: find("example-link").hash
    };
  });
  assert.deepEqual(read.counts, [t, t, t, t, m, m]);
  const min = Math.max(6, Math.ceil((16 - t) / 2), t - 8);
  const max = Math.min(53, 54 - t + 23);
  assert.deepEqual(read.range, [min, max]);
  assert.equal(read.link, "#example/" + t + "/" + m);
  assert.equal(read.face.length, 73);
  assert.equal(read.symbols.length, 73);
  assert.match(read.csv, /^data:text\/csv;charset=utf-8,/);
  const contents = decodeURIComponent(read.csv.split(",")[1]);
  if (download) {
    const [file] = await Promise.all([page.waitForEvent("download"), page.click("#csv")]);
    assert.equal(file.suggestedFilename(), "fictional-73-overlap-" + t + "-repeat-" + m + ".csv");
    assert.equal(readFileSync(await file.path(), "utf8"), contents);
    await file.delete();
  }
  const [head, ...lines] = contents.trim().split("\r\n");
  assert.deepEqual(head.split(","), headings);
  assert.equal(lines.length, 73);
  const totals = Array(8).fill(0), bins = Array(5).fill(0), expectedTable = [];
  let overlap = 0;
  for (const [i, line] of lines.entries()) {
    assert.match(line, /^\d+,(?:[01],){8}[0-4],[01]$/);
    const [id, ...entries] = line.split(",").map(Number);
    assert.equal(id, i + 1);
    entries.slice(0, 8).forEach((x, j) => { totals[j] += x; });
    assert.equal(read.face[i], entries[4]);
    assert.equal(read.symbols[i], entries[7]);
    overlap += entries[4] * entries[7];
    const cells = [0, 1, 2, 3].map(j => ["·", "↓", "↑", "↑↓"][entries[j] * 2 + entries[j + 4]]);
    const pairs = cells.filter(c => c === "↑↓").length;
    assert.deepEqual(entries.slice(8), [pairs, Number(pairs >= 2)]);
    ++bins[pairs];
    expectedTable.push([String(id), ...cells, String(pairs)]);
  }
  assert.equal(overlap, t);
  assert.equal(bins[2] + bins[3] + bins[4], m);
  assert.deepEqual(read.labels, bins);
  assert.deepEqual(totals, [...a, ...b]);
  await page.waitForFunction(() => document.querySelectorAll("#entries tbody tr").length === 73);
  assert.deepEqual((await page.locator("#entries").evaluate(textOfRows)).slice(1), expectedTable);
}

async function check(name) {
  const browser = await pw[name].launch();
  try {
    const page = await browser.newPage({ acceptDownloads: true });
    const errors = [];
    page.on("pageerror", e => errors.push(e.message));
    page.setDefaultTimeout(7000);
    await page.goto(url);
    await page.evaluate(() => document.fonts.ready);
    const numbers = (await page.locator(".results").evaluate(textOfRows))
      .slice(1).map(row => row.slice(1).map(Number));
    assert.deepEqual(numbers, a.map((v, i) => [v, b[i], v + b[i] - 73]).concat([[274, 107, 89]]));
    await page.click("#details summary");
    const extra = [];
    page.on("request", req => { if (/^https?:/.test(req.url())) extra.push(req.url()); });
    for (const width of [320, 390, 520, 768, 831, 1024, 1440]) {
      await page.setViewportSize({ width, height: 850 });
      assert.deepEqual(await page.evaluate(() => {
        const els = document.querySelectorAll("nav, h1, .dial, .track, .ledger, .sum, #try, #bars, .edges, .rack, .actions");
        return Array.from(els).filter(el => {
          const rect = el.getBoundingClientRect();
          return rect.x < -1 || rect.right > innerWidth + 1 || el.scrollWidth > el.clientWidth + 1;
        }).map(el => el.className || el.id || el.nodeName);
      }), []);
      await page.locator("#overlap").press("End");
      await page.click("#few");
      await verify(page, 27, 19);
      await page.locator("#repeat").press("End");
      await verify(page, 27, 50, width === 390);
      await page.locator("#shared").press("Home");
      await verify(page, 0, 50);
      await page.click("#many");
      await verify(page, 0, 53);
      await page.click("#few");
      await verify(page, 0, 8);
      await page.locator('#try [data-overlap="27"]').click();
      await verify(page, 27, 19);
    }
    for (let t = 0; t <= 27; ++t) {
      await page.locator("#shared").evaluate((el, v) => {
        el.value = v;
        el.dispatchEvent(new Event("input", { bubbles: true }));
      }, t);
      await page.locator("#repeat").evaluate(el => {
        el.value = 32;
        el.dispatchEvent(new Event("input", { bubbles: true }));
      });
      await verify(page, t, 32);
    }
    assert.deepEqual(errors, []);
    assert.deepEqual(extra, []);
    await page.click("#example-link");
    await page.reload();
    await page.evaluate(() => { document.querySelector("#details").open = true; });
    await verify(page, 27, 32);
    await page.goto(url + "#example/14/6");
    await verify(page, 14, 6, true);
    assert.deepEqual(errors, []);
    const plain = await browser.newPage({ javaScriptEnabled: false, viewport: { width: 320, height: 840 } });
    await plain.goto(url);
    assert.equal(await plain.locator(".still").evaluate(node => node.naturalWidth), 1200);
    assert.equal(await plain.locator("#try").isVisible(), false);
    assert.equal(await plain.locator("#wheel").isVisible(), false);
    assert.match(await plain.innerText("main"), /19 to 50/);
    console.log(name, "passed seven widths, all 28 overlaps, two CSV downloads, links and the static view.");
  } finally {
    await browser.close();
  }
}

(async () => {
  for (const name of (process.env.BROWSERS || "chromium webkit").split(" ")) await check(name);
})().catch(err => { console.error(err); process.exitCode = 1; });
