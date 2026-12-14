// Qualitative teaching model. Historical observations choose the switches.
// The conditional probabilities and prior weights below are invented.
const Orbits = (() => {
  const engine = typeof module === "undefined" ? FactGraph : require("../core/inference");
  const sources = {
    neptune: ["NASA · The discovery of Neptune", "https://www.nasa.gov/history/175-years-ago-astronomers-discover-neptune-the-eighth-planet/"],
    mercury: ["Clifford Will · Mercury’s perihelion", "https://pmc.ncbi.nlm.nih.gov/articles/PMC5253802/"],
    vulcan: ["Stanford · Testing Einstein", "https://einstein.stanford.edu/SPACETIME/spacetime3.html"],
    sun: ["Albert Einstein · Bending light", "https://www.albert-einstein.info/en/learn-gravity"],
  };
  const model = (id, name, note, shift, sighting, light) => ({
    id, name, note, weight: 1, yes: { shift, sighting, light },
  });
  const candidates = {
    local: model("local", "Orbit correction",
      "An invented rival. Give Mercury exactly the missing advance and keep the old prediction for starlight. This fits the old orbit by construction.",
      .99, .01, .04),
    relativity: model("relativity", "General relativity",
      "Einstein derived about 43″ per century for Mercury. The same theory predicts about 1.75″ of bending for light grazing the Sun. We supply those consequences here.",
      .99, .01, .95),
    custom: model("custom", "My theory",
      "Your predictions are assumptions. Test them against evidence you kept out of the fit.", .5, .5, .5),
  };

  function start(caseId = "mercury") {
    if (!["mercury", "uranus"].includes(caseId)) throw Error("Unknown case");
    const inner = caseId === "mercury";
    const observations = [
      { id: "shift", name: "Orbit discrepancy", value: true, choices: ["Present", "Absent"],
        source: inner ? "mercury" : "neptune",
        note: inner
          ? "The closest point of Mercury’s orbit advances faster than the known effects explain. The modern rounded excess is 43 arcseconds per century. The model uses only the presence of a discrepancy."
          : "Uranus strayed from the orbit predicted using the known planets. The model uses only the presence of a discrepancy." },
      { id: "sighting", name: "Planet search", value: !inner, choices: ["Found", "Not found"],
        source: inner ? "vulcan" : "neptune",
        note: inner
          ? "No confirmed planet accounted for Mercury’s anomaly. The assumed chance of detecting such a planet is editable under Extra planet. A failed search can also mean a poor search."
          : "In 1846 Galle found Neptune about one degree from Le Verrier’s predicted position. This switch compresses the entire search into one outcome." },
    ];
    if (inner) observations.push({
      id: "light", name: "Starlight bends", value: null, choices: ["Above 1.3″", "At most 1.3″"],
      source: "sun", note: "Use the 1919 eclipse as a separate test. Our invented 1.3″ dividing line lies between the classical particle prediction of about 0.87″ and Einstein’s 1.75″. The accepted Sobral and Príncipe results both fell above it. We treat the campaign as one observation.",
    });
    const models = [
      model("standard", "Known bodies",
        "Known bodies and the standard orbit calculation suffice. Allow a small chance of a spurious discrepancy or a false sighting.", .001, .01, .04),
      model("planet", "Extra planet", inner
        ? "A planet inside Mercury’s orbit explains the discrepancy. How likely would observers have been to find it? Move the search slider to challenge our guess."
        : "An unseen outer planet explains the discrepancy. The assumed chance of a successful search is the same starting guess as in the Mercury case.", .99, .99, .04),
    ];
    return { caseId, cutoff: .05, observations, models };
  }
  function add(state, id) {
    if (!Object.hasOwn(candidates, id) || state.models.some(m => m.id === id)) throw Error("Invalid candidate");
    if (state.caseId !== "mercury" && id !== "custom") throw Error("Mercury scenario only");
    state.models.push(structuredClone(candidates[id]));
  }
  // Historical switches only. Used to label edits, never for inference.
  const historical = (caseId, id) => id === "sighting" ? caseId === "uranus" : true;
  function solve(state) {
    return engine.run(state);
  }
  return { start, add, solve, candidates, historical, sources };
})();
if (typeof module !== "undefined") module.exports = Orbits;
