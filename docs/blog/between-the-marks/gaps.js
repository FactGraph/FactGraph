"use strict";

// Section 9. Coordinates are homogeneous triples with positive sum.
// An ordinary floating-point approximation would merge nearby marks.
function polygon() {
  const unit = 10n ** 17n;
  const bend = 10n ** 37n;
  const den = 2n * bend * unit * unit;
  const d = unit / 100n, e = unit / (10n ** 7n);
  const params = [-2n*d, -e-1n, -e+1n, e-1n, e+1n, 2n*d].map(t => unit/2n + t);
  const weights = [2,1,2,1,2];
  const sum = ([a,b,c]) => a+b+c;
  const dot = ([a,b,c],[x,y,z]) => a*x+b*y+c*z;
  const turn = ([a,b,c]) => [c,a,b];
  const allSides = list => [...list, ...list.map(turn), ...list.map(turn).map(turn)];
  const neg = row => row.map(x => -x);
  const copies = (count,row) => Array(count).fill(row);

  function mark(t) {
    const curve = t * (unit-t);
    return [2n*bend*unit*(unit-t)+curve, 2n*bend*unit*t+curve, -2n*curve];
  }

  function upper(i,j) {
    const p = params[i], q = params[j];
    const left = p*q, right = (unit-p)*(unit-q);
    return [2n*left,2n*right,den+left+right];
  }

  function crossing([a,b,c],[x,y,z]) {
    const row = [b*z-c*y,c*x-a*z,a*y-b*x];
    return sum(row) < 0n ? neg(row) : row;
  }

  // The open side A > a/b. Ties are misses.
  const cut = (a,b) => [b-a,-a,-a];
  const marks = allSides([[1n,0n,0n],...params.map(mark)]);
  const local = [1,2,3,4].flatMap(i => [upper(0,i),upper(i,5)]);
  local.push(...[[0,3],[2,5],[0,5],[0,5]].map(([i,j]) => neg(upper(i,j))));
  const shared = weights.flatMap((count,i) => copies(count,cut(marks[i+2][0],den)));
  const inward = copies(8,[1n,0n,0n]);
  // Each isolator passes within 1/(50 den) of its mark.
  const singles = copies(8,cut(50n*den-1n,50n*den));
  for (let i=0; i<6; i++) {
    singles.push(...copies(i===0 || i===5 ? 4 : 2, upper(i,i).map(x => 1n-50n*x)));
  }
  const cuts = allSides([...local,...shared,...inward,...singles]);
  const hits = (list,w) => list.map(v => Number(dot(v,w) > 0n));
  const count = bits => bits.reduce((a,b) => a+b,0);
  const original = marks.map(w => hits(cuts,w));

  function inspect(gap,stage) {
    if (![1,2,3].includes(gap) || ![0,1,2].includes(stage)) throw RangeError("Unknown line or gap");
    const p = marks[gap+1];
    const x = crossing(upper(0,gap+1), upper(gap,5));
    const moved = local.length + count(weights.slice(0,gap));
    const list = cuts.slice();
    if (stage === 1) list[moved] = cut(x[0],sum(x));
    if (stage === 2) list[moved] = cut(x[0]*den + p[0]*sum(x), 2n*sum(x)*den);
    const table = marks.map(w => hits(list,w));
    const changed = count(table.map((bits,i) => count(bits.map((b,j) => Number(b!==original[i][j])))));
    const atX = hits(list,x);
    const blocks = [0,0,0,0,0];
    for (let j=0; j<atX.length; j++) {
      const slot = j % 52;
      const group = slot<12 ? (j<12 ? 0 : 1) : slot<20 ? 2 : slot<28 ? 3 : 4;
      blocks[group] += atX[j];
    }
    const ties = marks.filter(w => dot(list[moved],w)===0n).length;
    return {table,atX,changed,moved,ties,blocks,answers: table.length*list.length,
      xHits:count(atX),exact:table.filter(row => count(row)===48).length};
  }
  return {inspect,marks,cuts,original};
}

function bound(level,extra=0) {
  if (![0,2,3].includes(extra)) throw RangeError("Unknown group count");
  if (!Number.isInteger(level) || level<1 || level>128) throw RangeError("Choose 1 to 128 levels");
  const L = BigInt(level), n = 2n ** L, q = n*L/2n;
  const groups = L+BigInt(extra);
  const depth = 6n*groups*n + (groups+2n)*(n+q);
  const forced = 3n*depth + 3n*groups*q;
  const thousandths = ((2000n*forced+depth)/(2n*depth)).toString();
  const ratio = thousandths.slice(0,-3) + "." + thousandths.slice(-3);
  return {depth,forced,ratio,beatsFive:forced>5n*depth,equal:forced===5n*depth};
}

if (typeof module !== "undefined") module.exports = {polygon,bound};

function fillNote() {
  const get = id => document.getElementById(id);
  const set = (id,value) => { get(id).textContent = value; };
  const buttons = group => [...document.querySelectorAll("button[data-"+group+"]")];
  const press = (group, value) => {
    for (const b of buttons(group)) b.setAttribute("aria-pressed", String(+b.dataset[group] === value));
  };
  const model = polygon();
  let gap = 2, stage = 0;

  // Only the diagram is schematic. Draw X at the actual intersection of its
  // two displayed chords. The scores above use the rational coordinates.
  function draw() {
    const dots = [...get("dots").children];
    const spot = c => [+c.getAttribute("cx"), +c.getAttribute("cy")];
    const [x0,y0] = spot(dots[0]), [x1,y1] = spot(dots[gap]);
    const [x2,y2] = spot(dots[gap+1]), [x3,y3] = spot(dots[5]);
    const a = (y2-y0)/(x2-x0), b = (y3-y1)/(x3-x1);
    const x = (y1-y0+a*x0-b*x1)/(a-b), y = y0 + a*(x-x0);
    const boundary = [x2,x,(x+x1)/2][stage];
    get("chords").setAttribute("d", "M"+x0+" "+y0+"L"+x2+" "+y2+"M"+x1+" "+y1+"L"+x3+" "+y3);
    get("x").setAttribute("transform","translate("+x+" "+y+")");
    get("boundary").setAttribute("transform","translate("+boundary+" 0)");
    get("lit").setAttribute("width",boundary);
    for (const attr of ["x1","x2"]) get("start").setAttribute(attr,x2);
    get("measure").dataset.stage = stage;
    dots.forEach((dot,i) => dot.classList.toggle("in",i<=gap));
    const position = ["goes through dot "+(gap+1),"goes through X","has passed X"][stage];
    get("sketch").setAttribute("aria-label","X lies between dots "+gap+" and "+(gap+1)+". The gold line "+
      position+". X "+(stage?"misses.":"scores.")+" The dots left of the line score.");
  }

  function render() {
    press("gap",gap);
    press("stage",stage);
    draw();
    const r = model.inspect(gap,stage), before = model.inspect(gap,0);
    set("exact",r.exact+" of "+r.table.length);
    set("delta",r.changed);
    set("hits",r.xHits);
    set("verdict",[
      "X scores one hit from the gold line. Try moving it through X.",
      "X is on the line. It loses a hit. Every dot still passes.",
      "X is outside the shading. It still misses. Every dot still passes."
    ][stage]);
    set("at","Gap "+gap+"–"+(gap+1)+" · rule "+(r.moved+1)+" of "+r.atX.length);
    [...document.querySelectorAll(".breakdown tbody tr")].forEach((row,i) => {
      row.cells[1].textContent = before.blocks[i];
      row.cells[2].textContent = r.blocks[i];
    });
    set("after",r.xHits);
    set("boundary-note",r.ties === 2 ?
      "In the original position the gold line runs through two dots. Neither scores a hit." :
      "Two dots have gone from on the line to outside. Neither scored a hit before. Neither scores now.");
    const rows = [["point","position",...r.atX.map((_,i)=>i+1)]];
    function pair(name,orig,current) {
      rows.push([name,"original",...orig],[name,["original","through","past"][stage],...current]);
    }
    r.table.forEach((bits,i) => pair(i+1,model.original[i],bits));
    pair("X",before.atX,r.atX);
    get("csv").href = "data:text/csv;charset=utf-8,"+encodeURIComponent(rows.map(row=>row.join(",")).join("\r\n")+"\r\n");
    get("csv").download = "gap-"+gap+"-"+(gap+1)+"-"+["original","through","past"][stage]+".csv";
  }

  function showCount(id,n) {
    const groups = n.toLocaleString("en-US").split(",");
    // Keep thousands together when a 42-digit count wraps on a phone.
    const target = get(id);
    target.replaceChildren();
    groups.forEach((part,i) => {
      const box = document.createElement("span");
      box.textContent = part + (i+1 === groups.length ? "" : ",");
      target.append(box);
      if (i+1 < groups.length) target.append(document.createElement("wbr"));
    });
  }
  function show(level,extra=0) {
    const {depth,forced,ratio,beatsFive,equal} = bound(level,extra);
    get("levels").value = level;
    set("level",level);
    set("ratio",ratio);
    showCount("depth",depth);
    showCount("forced",forced);
    get("needle").style.left = (100*(level+extra)*level/((level+extra)*(level+14)+2*level+4))+"%";
    set("budget",equal ? "The lower bound is exactly five times k." :
      beatsFive ? "This example forces more than five times k." :
      "This bound leaves a budget of five times k open.");
    for (const b of buttons("extra")) {
      b.textContent = level+Number(b.dataset.extra);
      b.setAttribute("aria-label",b.textContent+" groups");
    }
    press("extra",extra);
    press("level",level);
  }

  for (const b of buttons("stage")) b.onclick = () => { stage=+b.dataset.stage; render(); };
  for (const b of buttons("gap")) b.onclick = () => { gap=+b.dataset.gap; render(); };
  for (const b of buttons("level")) b.onclick = () => show(+b.dataset.level);
  for (const b of buttons("extra")) b.onclick = () => show(+get("levels").value,+b.dataset.extra);
  get("levels").oninput = () => show(+get("levels").value);
  get("reset").onclick = () => { gap=2; stage=0; render(); };
  render();
  show(32);
  for (const id of ["controls","selector","adjust","download"]) get(id).hidden=false;
}

if (typeof document !== "undefined") fillNote();
