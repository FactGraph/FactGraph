// Newcomb, An Investigation of the Orbit of Neptune, §22, p. 48.
// Each row contains a middle-wire transit time (h m s) and observed
// zenith distance (° ′ ″). These are instrument readings, not sky positions.
// Pairing across nights is supplied. Source labels are kept out of the scorer.
const Lalande = (() => {
  const source = {
    tables: "https://upload.wikimedia.org/wikipedia/commons/3/37/An_investigation_of_the_orbit_of_Neptune%2C_with_general_tables_of_its_motion_%28IA_investigationofo00newcrich%29.pdf#page=56",
    letter: "https://academic.oup.com/mnras/article-pdf/7/15/268/3082348/mnras7-0268.pdf#page=1",
    account: "https://doi.org/10.1017/S1539299600013666",
    elements: "https://ssd.jpl.nasa.gov/planets/approx_pos.html",
  };
  const names = { A: "α Virginis", B: "λ Virginis", C: "Neptune", D: "2 Librae" };
  const rows = [
    ["A", "1795-05-08", "13 14 04.23", "58 53 00"],
    ["B", "1795-05-08", "14 07 41.80", "61 12 43"],
    ["C", "1795-05-08", "14 11 36.50", "60 08 17"],
    ["D", "1795-05-08", "14 12 04.45", "59 33 57"],
    ["A", "1795-05-10", "13 14 03.55", "58 53 02"],
    ["B", "1795-05-10", "14 07 41.20", "61 12 50"],
    ["C", "1795-05-10", "14 11 23.50", "60 07 19"],
    ["D", "1795-05-10", "14 12 03.40", "59 33 59"],
  ];
  function seconds(value) {
    const [major, minutes, seconds] = value.split(" ").map(Number);
    return major * 3600 + minutes * 60 + seconds;
  }

  // A controlled deletion, not a transcription of the entire printed catalogue.
  // The 1847 letter reports which reading was dropped and which was marked.
  function evidence(mode = "both") {
    if (!["both", "omit", "marked"].includes(mode)) throw new Error("Unknown edition");
    const pairs = {};
    for (const [id, date, time, zd] of rows) {
      const first = date === "1795-05-08";
      if (mode !== "both" && id === "C" && first) continue;
      const pair = pairs[id] ??= { id, first: null, second: null };
      pair[first ? "first" : "second"] = [seconds(time), seconds(zd)];
      if (mode === "marked" && id === "C" && !first) pair.doubt = true;
    }
    return Object.values(pairs).sort((a, b) => a.id.localeCompare(b.id));
  }
  return { names, rows, source, evidence };
})();

if (typeof module !== "undefined") module.exports = Lalande;
