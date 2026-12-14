// A local rule for two short observing runs in one part of the sky.
// Each point is [clock seconds, zenith arcseconds]. Both axes can drift.
const FollowUp = (() => {
  const defaults = { timeScale: 0.5, angleScale: 5, threshold: 5 };
  const subtract = (a, b) => [a[0] - b[0], a[1] - b[1]];
  function median(values) {
    const v = [...values].sort((a, b) => a - b);
    const m = Math.floor(v.length / 2);
    return v.length % 2 ? v[m] : (v[m - 1] + v[m]) / 2;
  }
  function distance([dt, dz], { timeScale, angleScale }) {
    return Math.hypot(dt / timeScale, dz / angleScale);
  }

  function decide(pairs, options = {}) {
    const settings = { ...defaults, ...options };
    if (!Object.values(settings).every(x => Number.isFinite(x) && x > 0)) {
      throw new Error("Expected finite positive scales and threshold");
    }
    const changes = pairs.map(({ id, first, second, doubt }) => ({
      id, doubt: Boolean(doubt),
      raw: first && second ? subtract(second, first) : null,
    }));
    const complete = changes.filter(row => row.raw);
    // With two pairs there is no majority to define a stable reference.
    const drift = complete.length < 3 ? null :
      [0, 1].map(axis => median(complete.map(row => row.raw[axis])));
    const rows = changes.map(row => {
      if (!drift || !row.raw) return { ...row, residual: null, score: null };
      const residual = subtract(row.raw, drift);
      return { ...row, residual, score: distance(residual, settings) };
    });
    const ranked = rows.filter(r => r.score !== null).sort((a, b) => b.score - a.score);
    const flags = rows.filter(r => r.doubt);
    const first = ranked[0];
    let choice = null;
    let reason = drift ? "below threshold" : "no calibration";
    if (first && first.score >= settings.threshold) {
      if (first.score > ranked[1].score + 1e-9) {
        choice = first.id;
        reason = "displacement";
      } else reason = "tie";
    } else if (flags.length === 1) {
      choice = flags[0].id;
      reason = "check doubt mark";
    } else if (flags.length > 1) reason = "multiple marks";
    return { settings, drift, rows, choice, reason };
  }

  // Third night, equally spaced. Offsets are relative to the first reading
  // after subtracting shared drift. These are alternative predictions, not data.
  function predict(residual) {
    if (!residual) return null;
    return {
      steadyMotion: residual.map(x => 2 * x),
      badSecondReading: [0, 0],
      badFirstReading: [...residual],
    };
  }

  // Small angles at southern meridian transit in Paris. Positive x points west.
  // One second of time corresponds to 15″ on the equator.
  function sky([dt, dz], zenithSeconds) {
    const dec = (48.85 - zenithSeconds / 3600) * Math.PI / 180;
    return [-15 * Math.cos(dec) * dt, -dz];
  }
  return { defaults, subtract, distance, decide, predict, sky };
})();

if (typeof module !== "undefined") module.exports = FollowUp;
