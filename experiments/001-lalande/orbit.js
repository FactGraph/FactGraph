// A scale check only, isolated from selection. JPL approximate positions,
// Tables 2a and 2b (long interval). Angles in degrees, rates per Julian century.
// https://ssd.jpl.nasa.gov/planets/approx_pos.html
const OrbitCheck = (() => {
  const earthMoon = [
    [1.00000018, 0.01673163, -0.00054346, 100.46691572, 102.93005885, -5.11260389],
    [-0.00000003, -0.00003661, -0.01337178, 35999.37306329, 0.31795260, -0.24123856],
    [0, 0, 0, 0],
  ];
  const neptune = [
    [30.06952752, 0.00895439, 1.77005520, 304.22289287, 46.68158724, 131.78635853],
    [0.00006447, 0.00000818, 0.00022400, 218.46515314, 0.01009938, -0.00606302],
    [-0.00041348, 0.68346318, -0.10162547, 7.67025000],
  ];
  const { PI, sin, cos, sqrt, hypot } = Math;
  const rad = PI / 180;
  function position([origin, rates, [b, c, s, f]], t) {
    const [a, e, tilt, longitude, peri, node] = origin.map((x, i) => x + rates[i] * t);
    const phase = f * rad * t;
    const anomaly = (longitude - peri + b * t * t + c * cos(phase) + s * sin(phase)) * rad;
    let E = anomaly % (2 * PI);
    const M = E;
    for (let i = 0; i < 5; i++) E += (M - E + e * sin(E)) / (1 - e * cos(E));
    const x = a * (cos(E) - e);
    const y = a * sqrt(1 - e * e) * sin(E);
    const w = (peri - node) * rad;
    const u = x * cos(w) - y * sin(w);
    const v = x * sin(w) + y * cos(w);
    const n = node * rad;
    return [u * cos(n) - v * cos(tilt * rad) * sin(n),
      u * sin(n) + v * cos(tilt * rad) * cos(n), v * sin(tilt * rad)];
  }
  function sightline(day) {
    // Noon on each date, for a rough two-day angular separation only.
    const t = (Date.UTC(1795, 4, day, 12) - Date.UTC(2000, 0, 1, 12)) / (86400000 * 36525);
    const observer = position(earthMoon, t);
    const vector = position(neptune, t).map((x, i) => x - observer[i]);
    const length = hypot(...vector);
    return vector.map(x => x / length);
  }
  function separation(from, to) {
    const a = sightline(from);
    const chord = hypot(...sightline(to).map((x, i) => x - a[i]));
    return 2 * Math.asin(chord / 2) * 3600 / rad;
  }
  return { separation };
})();

if (typeof module !== "undefined") module.exports = OrbitCheck;
