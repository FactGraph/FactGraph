"use strict";

const ui = id => document.getElementById(id);
const make = (tag, text, cls) => {
  const el = document.createElement(tag);
  if (text !== undefined) el.textContent = text;
  if (cls) el.className = cls;
  return el;
};
const board = ui("board");
const draft = ui("source");
const problem = ui("problem");
const status = ui("announce");
const editor = ui("editor");
const hint = ui("hint");

const query = new URLSearchParams(location.search).get("case");
// Only fetch a published example. Never treat a query parameter as a path.
const example = ["checks", "five", "recovery", "arrows"].includes(query) ? query : "depot";
const paper = {
  depot: "ideas/design.md",
  checks: "research/project/README.md",
  five: "experiments/034-priority/five.md",
  recovery: "experiments/036-recovery/README.md",
  arrows: "papers/positive-k-bases/README.md"
};
const target = "Five L beat H";
let calculation;
let starter = "";
let current = "";
let reading;
let selected = 0;
let worker = null;
let running = false;

function request(text) {
  return new Promise((resolve, reject) => {
    if (!window.Worker || !window.WebAssembly) return reject(new Error("This reader needs Web Workers and WebAssembly."));
    if (!worker) worker = new Worker("./reader.js?v=1");
    let alarm;
    const stop = error => {
      clearTimeout(alarm);
      worker.terminate();
      worker = null;
      reject(new Error(error));
    };
    worker.onerror = () => stop("Couldn’t start the reader. Reload the page to retry.");
    worker.onmessage = ({ data }) => {
      clearTimeout(alarm);
      if (data.started) {
        alarm = setTimeout(() => stop("This check took too long. Try fewer rules or premises."), 3000);
      } else if (data.reload) {
        stop(data.error);
      } else if (data.error) {
        reject(new Error(data.error.replace(/^(\d+): /, "Line $1 · ")));
      } else {
        resolve(data.reading);
      }
    };
    alarm = setTimeout(() => stop("The reader didn’t load. Check your connection and retry."), 16000);
    worker.postMessage(text);
  });
}

// Change the text itself. The file always includes the current withdrawals.
function setAside(text, name, off) {
  const lines = text.split("\n").filter(line => {
    const parts = line.split("|").map(p => p.trim());
    return !(parts.length === 2 && parts[0] === "without" && parts[1] === name);
  });
  const rest = lines.join("\n").trimEnd();
  return rest + (off ? "\nwithout | " + name : "") + "\n";
}
function model(text) {
  return text.split("\n").map(s => s.trim())
    .filter(s => s && !s.startsWith("#") && !/^without\s*\|/.test(s)).join("\n");
}
function linkGuard(text) {
  return text.replace(/^(\s*support \| [^|\n]+ \| Gate log at 21:04 ;)/gm,
    "$1 The guard identified the right van ;");
}

function heading(id) {
  for (const name of ["depot", "checks", "five", "recovery", "arrows", "custom"]) ui(name).hidden = name !== id;
  ui("explain").hidden = id !== "depot";
  ui("steps").hidden = id !== "arrows";
  ui("record").hidden = id !== "checks";
  ui("sums").hidden = id !== "five";
  ui("measures").hidden = id !== "recovery";
  ui("floods").hidden = id !== "depot";
  ui("another").hidden = id !== "depot";
  ui("inspect").hidden = example === "checks";
}

function scenario(text) {
  const key = model(text);
  if (key === model(starter)) return example;
  if (example === "depot" && key === model(linkGuard(starter))) return "depot";
  return "custom";
}

function scene(text) {
  const id = scenario(text);
  const isOriginal = model(text) === model(starter);
  heading(id);
  ui("challenge").hidden = id !== "depot" || !isOriginal || !editor.hidden;
  ui("reset").textContent = isOriginal ? "Reset" : "Original case";
  if (id === "arrows") {
    const supported = name => reading.snapshot.claims.some(c => c.name === name && c.status === "supported");
    const upper = supported("At most 171 arrows can all be necessary") ? "171"
      : supported("At most 198 arrows can all be necessary") ? "198" : "–";
    const lower = supported("We can make 92 arrows necessary") ? "92" : "–";
    ui("lower").textContent = lower;
    ui("upper").textContent = upper;
    ui("range").hidden = false;
    return;
  }
  if (id === "recovery") {
    // The table always shows the four readings of the published figures.
    // Highlight only the comparisons whose three premises are still in.
    const kept = new Set(reading.snapshot.leaves.filter(l => l.in).map(l => l.id));
    for (const cell of document.querySelectorAll("#milestones [data-needs]")) {
      const active = cell.dataset.needs.split(" ").every(name => kept.has(name));
      cell.classList.toggle("active", active);
      cell.setAttribute("aria-label", cell.textContent + (active ? ", in use" : ", set aside"));
    }
    return;
  }
  if (id === "five") {
    hint.textContent = reading.snapshot.leaves.every(l => l.in)
      ? "Try taking back E. Can you still make the case for five Ls?"
      : "Turn a reply back on or try another claim with the arrows.";
    return;
  }
  if (id === "checks") {
    const page = reading.snapshot.leaves.find(leaf => leaf.name === "The page and display test match the tested copies");
    hint.textContent = page?.in ? "Try setting aside the match for the page and display test."
      : "Compare the first two claims. A test of the engine alone can’t check the words on the screen.";
    return;
  }
  if (id === "custom") {
    hint.textContent = "Change a premise to test the argument.";
    return;
  }
  const active = new Set(reading.snapshot.leaves.filter(l => l.in).map(l => l.name));
  const guard = active.has("The guard identified the right van");
  const gate = active.has("Gate log at 21:04") && (isOriginal || guard);
  const illustration = document.querySelector(".time");
  illustration.classList.toggle("local-on", gate && active.has("The log uses local time"));
  illustration.classList.toggle("utc-on", gate && active.has("The log uses UTC"));
  const utc = active.has("The log uses UTC");
  const local = active.has("The log uses local time");
  if (local && utc) {
    hint.textContent = "The clock settings conflict. Try turning one or both off.";
  } else if (!local && !utc) {
    hint.textContent = "Neither time zone is assumed. The log alone can’t settle the timing.";
  } else if (!active.has("Gate log at 21:04")) {
    hint.textContent = "You’ve set the log aside. What can the papers still establish?";
  } else if (!isOriginal && !guard) {
    hint.textContent = "Both routes now need the guard’s identification. Try restoring it.";
  } else if (local) {
    hint.textContent = "With the clock set to local time, 21:04 is 26 minutes before the bell.";
  } else if (guard) {
    hint.textContent = isOriginal ? "We’re assuming UTC. Try setting aside the guard’s identification."
      : "Both accounts now rely on the guard. Set his identification aside.";
  } else {
    hint.textContent = "On the UTC reading, the log puts the van at 22:04 local time.";
  }
}

function drawSwitches() {
  const host = ui("switches");
  host.replaceChildren();
  const leaves = reading.snapshot.leaves;
  if (!leaves.length) host.append(make("p", "This argument has no premises. Add an observation or an assumption in the text."));
  for (const [kind, title] of [["assumption","Assumptions"], ["observation","Observations"]]) {
    const part = leaves.filter(l => l.kind === kind);
    if (!part.length) continue;
    const set = make("fieldset");
    set.append(make("legend", title));
    for (const leaf of part) {
      const label = make("label");
      const box = make("input");
      box.type = "checkbox";
      box.checked = leaf.in;
      box.id = "premise-" + leaf.id;
      box.addEventListener("change", () => {
        const next = setAside(current, leaf.name, !box.checked);
        check(next, { changed: box.id });
      });
      label.append(box, make("span", leaf.name));
      set.append(label);
    }
    host.append(set);
  }
}

function joinTerms(parent, names) {
  for (const name of names) {
    if (parent.childElementCount) parent.append(make("span", " and ", "and"));
    parent.append(make("span", name));
  }
}

// Show the shared part of several supports just once. Each remaining
// group is still a conjunction. Empty supports never prove a claim.
function routes(title, supports, cls, showSum = false) {
  const here = make("section", undefined, "route " + cls);
  const count = supports.length;
  here.append(make("h3", title));
  if (!count) {
    here.append(make("p", "No support in this reading.", "nothing"));
    return here;
  }
  const shared = count > 1 ? supports[0].filter(name => supports.every(set => set.includes(name))) : [];
  if (shared.length) {
    const head = make("div", undefined, "joint");
    const terms = make("strong");
    joinTerms(terms, shared);
    const need = count === 2 ? "Both routes need" : "All " + count + " routes need";
    head.append(make("span", need, "qual"), terms);
    here.append(head, make("span", "Together with any one of these", "qual"));
  }
  if (!shared.length && count > 1) here.append(make("span", "Any one of these routes", "qual"));
  const list = make("ul");
  for (const set of supports.slice(0, 12)) {
    const item = make("li");
    joinTerms(item, set.filter(n => !shared.includes(n)));
    if (showSum) item.append(calculation(set) || make("p", "Couldn’t verify this sum. Check the paper calculation."));
    list.append(item);
  }
  here.append(list);
  if (count > 12) here.append(make("p", "Showing 12 of " + count + " routes. The command line lists them all."));
  return here;
}

const words = {
  supported: "Supported",
  contested: "Contested",
  open: "Open",
  refuted: "Refuted",
  closed: "Closed"
};

function conclude() {
  const { claims, conflicts } = reading.snapshot;
  const claim = claims[selected];
  if (!ui("arrows").hidden) {
    const upper = ui("upper").textContent;
    hint.textContent = selected === 4 ? "Even with every switch on, the two bounds leave a gap."
      : selected === 3 ? "Try setting aside the deletion argument and then the browser check."
      : selected === 2 ? "Would checking every deletion prove coverage in every direction?"
      : upper === "198" ? "Without the tilt we allow all 54 exceptions. Compare claims 1 and 2."
      : upper === "–" ? "Which steps let us count the exceptions and the arrows we keep?"
      : "Set aside the tilt on page 6. Which bound changes?";
  }
  if (!ui("recovery").hidden) {
    hint.textContent = selected === 2
      ? "The totals don’t link completed works to the households that needed a waiver."
      : {
        refuted: "Try counting approvals too. The work on the ground stays the same.",
        supported: "Try counting only completed works against the revised target.",
        contested: "The tests disagree. Choose one or try the third claim.",
        open: "Choose a target and a milestone. Keep the matching count switched on."
      }[claims[0].status];
  }
  const other = claims.find(c => reading.opposites[claim.name] === c.name);
  const name = words[claim.status];
  const position = (selected+1) + " of " + claims.length;
  document.querySelector(".pager").hidden = claims.length < 2;
  ui("position").textContent = position;
  const head = make("div", undefined, "verdict " + claim.status);
  head.append(make("span", name, "badge"), make("h3", claim.name));
  const summary = {
    supported: other ? "The claim has support here. Its opposite has none." : "The claim has support under these premises.",
    contested: "Both the claim and its opposite have support here.",
    open: other ? "Neither side has support under these premises." : "No reason holds under these premises.",
    refuted: "Only the opposite has support under these premises.",
    closed: "At least one reason to set this task aside holds."
  };
  head.append(make("p", summary[claim.status], "summary"));
  if (!ui("recovery").hidden && selected !== 2) {
    head.append(make("p", "We count grant approvals or completed works. These totals don’t tell us how many distinct homes received work.", "summary units"));
  }
  const small = make("span", undefined, claim.status);
  small.append(make("span", name, "badge"),make("span", claim.name, "claim"));
  ui("compact").replaceChildren(small);
  ui("judgement").replaceChildren(head);
  ui("conclusion").textContent = claim.kind === "task" ? "Task" : "What follows";
  const paths = ui("paths");
  paths.classList.toggle("single", !other);
  const pro = claim.kind === "task" ? "Reasons to close" : "For";
  const showSum = !ui("five").hidden && claim.name === target;
  paths.replaceChildren(routes(pro, claim.support, "pro", showSum));
  if (other) {
    const against = routes("Against", other.support, "con");
    const link = make("button", other.name, "opposite");
    link.type = "button";
    link.addEventListener("click", () => {
      selected = claims.indexOf(other);
      conclude();
      ui("conclusion").focus({preventScroll:true});
    });
    against.querySelector("h3").append(link);
    paths.append(against);
  } else if (claim.kind === "claim") {
    paths.append(make("p", "No opposite has been declared for this claim.", "note"));
  }
  const clashes = ui("clashes");
  clashes.replaceChildren();
  for (const c of conflicts) {
    if (other && c.support.length && reading.snapshot.links.some(link =>
        link.to === c.id && link.from.includes(claim.id) && link.from.includes(other.id) && link.from.length === 2)) continue;
    clashes.append(routes("Conflict · " + c.name, c.support, "con"));
  }
  status.textContent = "Claim " + position + ". " + claim.name + ". " + name + ".";
}

function showBoard(rebuild = true) {
  editor.hidden = true;
  ui("edit").hidden = false;
  ui("reset").hidden = false;
  board.hidden = false;
  problem.hidden = true;
  scene(current);
  if (rebuild) drawSwitches();
  conclude();
}

function begin(text) {
  board.hidden = true;
  editor.hidden = false;
  problem.hidden = true;
  ui("challenge").hidden = true;
  ui("edit").hidden = ui("reset").hidden = true;
  ui("cancel").disabled = !current;
  hint.textContent = "Check your changes to see a new result.";
  status.textContent = "";
  draft.value = text;
  document.querySelector(".time").classList.remove("local-on", "utc-on");
  syncHelp();
  draft.focus();
  ui("working").scrollIntoView({block:"start"});
}

function syncHelp() {
  const offer = example === "depot" && model(draft.value) === model(starter);
  // Keep the figures out of view while a draft is being edited.
  const id = scenario(draft.value);
  heading(id === "recovery" || id === "arrows" ? "custom" : id);
  ui("shared").hidden = !offer;
  document.querySelector("#syntax h2").hidden = !offer;
  document.querySelector("#syntax p").hidden = !offer;
  draft.removeAttribute("aria-invalid");
  problem.hidden = true;
}

function report(message) {
  problem.textContent = message;
  problem.hidden = false;
  draft.setAttribute("aria-invalid","true");
  const n = /^Line (\d+) /.exec(message);
  if (n) {
    const lines = draft.value.split("\n");
    const i = Number(n[1])-1;
    const start = lines.slice(0,i).reduce((x,s) => x + s.length + 1, 0);
    draft.focus({ preventScroll: true });
    draft.setSelectionRange(start, start + lines[i].length);
  }
  problem.scrollIntoView({block: "nearest"});
}

async function check(text, {changed, first = false} = {}) {
  if (running) return;
  running = true;
  problem.hidden = true;
  // A pending or invalid edit never inherits the last answer.
  ui("working").inert = true;
  if (changed) {
    document.querySelector(".reason").style.visibility = "hidden";
    ui("range").style.visibility = "hidden";
  }
  status.textContent = "Checking…";
  try {
    const result = await request(text);
    if (!changed) {
      selected = scenario(text) === "five" ? result.snapshot.claims.findIndex(c => c.name === target) : 0;
      if (selected < 0) throw new Error("Couldn’t find the claim about five Ls in the example.");
    }
    current = text;
    reading = result;
    showBoard(!changed);
  } catch (error) {
    begin(text);
    report(error.message);
  } finally {
    running = false;
    ui("working").inert = false;
    document.querySelector(".reason").style.visibility = "";
    ui("range").style.visibility = "";
  }
  if (!editor.hidden) { draft.focus({preventScroll:true}); return; }
  if (changed) ui(changed)?.focus({preventScroll:true});
  else if (!first) {
    ui("conclusion").focus({preventScroll:true});
    ui("working").scrollIntoView({block: "start"});
  }
}

function confirmReplace() {
  return draft.value === current ||
    window.confirm("Replace the text you’re editing? Cancel to save a copy first.");
}

ui("edit").addEventListener("click", () => begin(current));
ui("change").addEventListener("click", () => {
  begin(linkGuard(current));
  hint.textContent = "Both log rules now require the guard’s identification. Check the edited text.";
  draft.scrollTop = draft.scrollHeight;
});
ui("shared").addEventListener("click", () => {
  draft.value = linkGuard(draft.value);
  draft.scrollTop = draft.scrollHeight;
  syncHelp();
  draft.focus();
});
draft.addEventListener("input", syncHelp);
draft.addEventListener("keydown", event => {
  if ((event.ctrlKey || event.metaKey) && event.key === "Enter") {
    event.preventDefault();
    check(draft.value);
  }
});
ui("apply").addEventListener("click", () => check(draft.value));
ui("cancel").addEventListener("click", () => {
  showBoard();
  ui("edit").focus();
});
ui("reset").addEventListener("click", () => {
  const body = text => text.replace(/^\s*without\s*\|.*$/gm, "").trimEnd();
  if (body(current) === body(starter) || window.confirm("Go back to the original case? Cancel to save your version first.")) check(starter);
});

ui("back").addEventListener("click", () => {
  const n = reading.snapshot.claims.length;
  selected = (selected+n-1) % n;
  conclude();
});
ui("next").addEventListener("click", () => {
  selected = (selected+1) % reading.snapshot.claims.length;
  conclude();
});
ui("save").addEventListener("click", () => {
  const text = editor.hidden ? current : draft.value;
  const url = URL.createObjectURL(new Blob([text], {type:"text/plain;charset=utf-8"}));
  const a = make("a");
  a.href = url;
  a.download = "argument.graph";
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 60000);
});
ui("open").addEventListener("click", () => {
  if (confirmReplace()) ui("file").click();
});
ui("file").addEventListener("change", async () => {
  const file = ui("file").files[0];
  ui("file").value = "";
  if (!file) return;
  if (file.size > 16384) return report("That file is too large. Open up to 16 KiB of text.");
  try {
    const data = await file.arrayBuffer();
    begin(new TextDecoder("utf-8",{fatal:true}).decode(data));
    hint.textContent = "File opened. Check the argument to see the result.";
  } catch {
    report("Couldn’t read this file. Choose a UTF-8 text file.");
  }
});

async function start() {
  const startup = ui("startup");
  startup.hidden = false;
  heading(example);
  ui("original").href = "./" + example + ".graph";
  document.title = ui(example).querySelector("h1").textContent + " · Try FactGraph";
  try {
    if (example === "five") ({calculation} = await import("./five.js?v=1"));
    const timer = new AbortController();
    const timeout = setTimeout(() => timer.abort(), 16000);
    const source = await fetch(ui("original").href + "?v=1", {
      credentials: "omit", signal: timer.signal
    });
    if (!source.ok) throw new Error("Missing example");
    starter = await source.text();
    clearTimeout(timeout);
    startup.hidden = true;
    ui("working").hidden = false;
    await check(starter, {first:true});
  } catch {
    startup.textContent = "The case didn’t load. Try reloading the page, or ";
    const link = make("a","read the argument on paper.");
    link.href = "https://github.com/FactGraph/FactGraph/blob/main/" + paper[example];
    startup.append(link);
  }
}
start();
