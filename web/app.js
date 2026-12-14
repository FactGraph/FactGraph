import { graph } from './map.js'
const $ = (id) => document.getElementById(id)
const fix = (v, n = 2) => Number(v).toFixed(n)
const signed = (v, n = 2) => (v > 0 ? '+' : '') + fix(v, n)
const nameSN = (cid) => 'SN ' + cid.replace(/^SN(?=\d{4})/, '')
const count = (n) => n.toLocaleString('en-US')
const esc = (s) =>
  String(s)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('"', '&quot;')
const snRoot =
  'https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/'
const desiRoot =
  'https://github.com/CobayaSampler/bao_data/blob/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2/desi_gaussian_bao_ALL_GCcomb_'
const ext = (url, text) =>
  `<a href="${url}" target="_blank" rel="noopener">${text} ↗</a>`
const link = (action, text) =>
  `<button class="link" data-act="${action}">${text}</button>`
const button = (action, text, primary = false) =>
  `<button class="${primary ? 'primary' : 'secondary'} wide" data-act="${action}">${text}${primary ? '<span>→</span>' : ''}</button>`
const nav = (k, id, label) =>
  `<button class="link" data-pick="${k}" data-id="${esc(id)}">${label}</button>`
const item = (k, id, label, sub, end) =>
  `<button class="item" data-pick="${k}" data-id="${esc(id)}"><span><strong>${label}</strong><small>${sub}</small></span><span class="num">${end} ›</span></button>`
const pair = (a, b) =>
  `<div class="row values"><span>${a}</span><span class="num">${b}</span></div>`
const back = '<button class="back" data-act="home">← Model comparison</button>'
const defaultState = () => ({
  edition: 'original',
  fraction: 100,
  width: 0,
  mask: 0,
  split: false,
  omit: [],
})
let C,
  G,
  map,
  D,
  S = defaultState(),
  pick = { kind: 'home' },
  view = 'map',
  prior = 0,
  history = [],
  serial = 0
let dragging = false
const active = (i) => Boolean(S.mask & (1 << i))
const nActive = () => C.bands.filter((b, i) => active(i)).length
const label = (i) => 'z = ' + C.bands[i].z
const best = () => D.gain.reduce((a, x, i) => (x > D.gain[a] ? i : a), 1)
const confidence = (x) =>
  Math.abs(x) < 0.00001
    ? '1 : 1'
    : Math.abs(x) < 3
      ? x > 0
        ? fix(10 ** x) + ' : 1'
        : '1 : ' + fix(10 ** -x)
      : x > 0
        ? '10<sup>' + fix(x, 1) + '</sup> : 1'
        : '1 : 10<sup>' + fix(-x, 1) + '</sup>'
const radio = (key, opts) =>
  `<div class="seg">${opts.map(([v, text]) => `<button data-act="${key}:${v}" aria-pressed="${String(S[key]) === String(v)}">${text}</button>`).join('')}</div>`
const field = (key, title, value, min, max, step, suffix) =>
  `<div class="field"><label for="${key}" class="row"><b>${title}</b><output id="${key}Val">${value}${suffix}</output></label><input id="${key}" data-key="${key}" type="range" min="${min}" max="${max}" step="${step}" value="${value}" aria-label="${title}"></div>`
function bars() {
  const bf = D.out.log_bf,
    odds = bf + prior,
    prob = 100 / (1 + 10 ** -odds)
  return `<div class="row"><span class="small">Posterior odds</span>${link('audit', 'How it works ↗')}</div>
 <div class="big">${confidence(odds)}</div>
 <div class="scale"><i style="width:${prob}%"></i></div>
 <div class="row values"><span class="blue">Flat ΛCDM</span><span class="amber">Coasting${S.fraction ? ' + drift' : ''}</span></div>
 <div class="small" style="margin-top:7px">log₁₀ Bayes factor ${signed(bf, 3)} · ${prior === 0 ? 'Equal prior odds' : 'Prior ' + confidence(prior)}</div>`
}
function experiment() {
  const n = nActive(),
    twin = S.fraction === 100,
    plain = !S.fraction
  const intro = n
    ? n === 1
      ? 'A single redshift cannot test the shared length scale. Add a second bin to see what changes.'
      : S.split
        ? 'Each redshift can choose its own ruler. Switch back to one ruler to see how the observations constrain each other.'
        : 'One length scale must fit every redshift. Give each redshift its own scale and compare the odds.'
    : twin
      ? 'In one universe, expansion can accelerate. In the other, expansion coasts and supernovae change brightness. Both predict the same magnitudes.'
      : plain
        ? 'Would the same supernovae look this faint if the universe expanded at a constant rate? Both models fit a brightness zero point.'
        : 'The second universe expands at a constant rate. You decide how much of the brightness difference its supernovae can explain.'
  const primary =
    n === 0
      ? twin
        ? view === 'tests'
          ? button('only:' + best(), 'Try ' + label(best()) + ' alone', true)
          : button('tests', 'Find a test that separates them', true)
        : button('fraction:100', 'Let brightness mimic expansion', true)
      : n < 7
        ? button('all', 'Use all seven DESI tests', true)
        : button(
            'split:' + !S.split,
            S.split
              ? 'Require one shared ruler'
              : 'Give each redshift its own ruler',
            true,
          )
  return `<div class="row"><span class="eyebrow">Model comparison</span>${link('sn', count(C.rows.length - S.omit.length) + ' curves ›')}</div>
 <h1>${n ? 'Can one ruler fit them all?' : twin ? 'Can brightness mimic acceleration?' : 'Is expansion accelerating?'}</h1>
 <p>${intro}</p>
 <div id="odds">${bars()}</div>
 <hr>
 ${field('fraction', 'Brightness drift', S.fraction, 0, 150, 1, '%')}
 <div class="row small">${link('fraction:0', 'None')}${link('fraction:100', 'Exact mimic · 100%')}</div>
 <div id="spark">${spark()}</div>
 ${
   n
     ? `<div class="row"><h3>DESI · ${n} of 7</h3>${link('clear', 'Remove tests')}</div>${radio(
         'split',
         [
           [false, 'Shared ruler'],
           [true, 'Separate rulers'],
         ],
       )}`
     : `<p class="small">Try zero drift, then bring it back to 100%. ${link('curves', 'See the curves ↗')}</p>`
 }
 ${primary}
 ${n ? `<div class="row">${link('tests', 'Inspect each test ↗')}${link('without', 'All except z = 2.33')}</div>` : ''}
 <hr><div class="row"><h3>Inferred matter fraction</h3><span class="num blue">${fix(D.out.joint.mean, 3)} ± ${fix(D.out.joint.sd, 3)}</span></div>
 <div class="small">Within flat ΛCDM · mean ± one standard deviation</div>
 ${density()}
 ${C.hoyt ? '<div class="row"><h3>Pantheon+</h3>' + link('audit', 'Compare releases ↗') + '</div>' + editionPicker() : ''}
 <details id="assumptions"><summary>Priors and shared errors</summary>
 ${field('width', 'Extra drift uncertainty', S.width, 0, 100, 1, ' × 0.01 mag')}
 <p class="small">Both models get one additional random shift β z/(1+z). This slider sets the prior standard deviation of β in hundredths of a magnitude. At zero the extra shift vanishes.</p>
 ${field('prior', 'Prior log₁₀ odds', prior, -40, 40, 1, '')}
 <p class="small">A positive value favors ΛCDM. This changes the odds display alone.</p></details>
 ${S.omit.length ? button('restore', 'Restore ' + count(S.omit.length) + ' excluded rows') : ''}`
}
function spark() {
  const points = D.out.curve
  const max = Math.max(
    0.15,
    ...points.flatMap((p) => [
      Math.abs(p[1]),
      Math.abs((p[2] * S.fraction) / 100),
    ]),
  )
  const pts = (i, a) =>
    points
      .map(
        ([z, ...p]) =>
          fix(6 + z * 126, 1) + ',' + fix(66 - ((p[i] * a) / max) * 51, 1),
      )
      .join(' ')
  return `<svg class="mini" viewBox="0 0 308 83" role="img" aria-label="Predicted magnitudes relative to coasting"><line x1="6" y1="66" x2="301" y2="66"/><polyline fill="none" stroke="#80d9fa" stroke-width="3" points="${pts(0, 1)}"/><polyline fill="none" stroke="#ffc183" stroke-width="2.4" stroke-dasharray="6 4" points="${pts(1, S.fraction / 100)}"/><text x="6" y="81">z = 0</text><text x="300" y="81" text-anchor="end">2.33</text></svg>`
}
function density() {
  const max = Math.max(...D.out.joint.mass, ...D.candle.mass)
  const pts = (p) =>
    p.mass
      .map(
        (m, i) =>
          fix(4 + (300 * (i + 0.5)) / C.grid, 1) +
          ',' +
          fix(52 - (48 * m) / max, 2),
      )
      .join(' ')
  return `<svg class="mini" viewBox="0 0 308 74" role="img" aria-label="Posterior density of the matter fraction"><line x1="4" y1="52" x2="304" y2="52"/><polyline fill="none" stroke="#75879b" stroke-width="2" points="${pts(D.candle)}"/><polygon fill="#80d9fa33" stroke="#80d9fa" stroke-width="1.5" points="4,52 ${pts(D.out.joint)} 304,52"/>${[0, 0.25, 0.5, 0.75, 1].map((x, i) => `<text x="${4 + x * 300}" y="69" text-anchor="${i === 0 ? 'start' : i === 4 ? 'end' : 'middle'}">${x}</text>`).join('')}</svg>`
}
function shift() {
  const n = D.out.joint.mean,
    last = history[1]?.mean
  return (
    '<div style="margin:12px 0">' +
    pair('Matter fraction', fix(n, 5)) +
    (last === undefined
      ? ''
      : pair('Change since last run', signed(n - last, 5))) +
    '</div>'
  )
}
function survey(name) {
  const ids = G[name],
    keep = ids.filter((i) => !S.omit.includes(i))
  return (
    back +
    `<span class="eyebrow">Survey</span><h1>${name}</h1>${pair('Included', keep.length + ' / ' + ids.length)}${pair('Distinct identifiers', new Set(ids.map((i) => C.rows[i].cid)).size)}
 ${button('group:' + name, keep.length ? 'Exclude this survey' : 'Restore this survey', true)}
 <p class="small">The joint fit keeps the covariance among the remaining rows. The list shows the largest conditional misses first.</p>
 ${shift()}${bars()}<hr>${[...ids]
   .sort((a, b) => Math.abs(D.out.residual[b]) - Math.abs(D.out.residual[a]))
   .map(rowItem)
   .join('')}`
  )
}
function rowItem(i) {
  const r = C.rows[i],
    v = D.out.residual[i]
  return item(
    'row',
    i,
    esc(nameSN(r.cid)),
    r.survey + ' · z ' + r.z,
    v === null ? 'off' : signed(v) + 'σ',
  )
}
function observation(i) {
  const r = C.rows[i],
    magnitude = D.edition === 'hoyt' ? C.hoyt.mag[i] : r.mag,
    same = C.rows
      .map((s, j) => (s.cid === r.cid && j !== i ? j : -1))
      .filter((j) => j >= 0)
  const on = !S.omit.includes(i)
  return (
    back +
    `<div class="row"><span class="eyebrow">Light curve · row ${r.line - 1}</span>${nav('survey', r.survey, r.survey + ' ›')}</div>
 <h1>${esc(nameSN(r.cid))}</h1>
 ${pair('Redshift zHD', r.z)}${pair('Heliocentric z', r.hel)}${pair('Apparent magnitude', fix(magnitude, 5) + ' mag')}${pair('Reported σ from covariance', fix(r.sigma, 4) + ' mag')}
 ${pair('Conditional residual', on ? signed(D.out.residual[i], 4) + 'σ' : 'excluded')}
 <p class="small">This residual compares the measurement with what the other rows predict at the best grid point in ΛCDM. It includes shared errors.</p>
 ${button('toggle:' + i, on ? 'Exclude this light curve' : 'Restore this light curve', true)}
 ${same.length ? button('object:' + i, 'Toggle all ' + (same.length + 1) + ' rows for this explosion') : ''}
 ${editionPicker()}
 <div class="row">${link('locate', 'Locate on graph')}${ext((D.edition === 'hoyt' ? hoytURL : snRoot + 'Pantheon%2BSH0ES.dat') + '#L' + r.line, 'Source line ' + r.line)}</div>
 ${C.hoyt ? '<p class="small">' + (C.hoyt.mag[i] === r.mag ? 'Same magnitude in both files.' : 'Hoyt update minus original ' + signed(C.hoyt.mag[i] - r.mag, 5) + ' mag.') + (r.line === 125 ? ' The update calls this object 2008fv.' : '') + '</p>' : ''}
 <hr>${shift()}${bars()}
 ${same.length ? '<h2>Same explosion</h2>' + same.map(rowItem).join('') : ''}
 <h2>Strongest correlations</h2><p class="small">Lines on the graph show these five links from the full release. The likelihood uses the whole covariance matrix.</p>
 ${r.links.map(([j, c]) => item('row', j, esc(nameSN(C.rows[j].cid)), C.rows[j].survey, 'ρ ' + signed(c, 3))).join('')}`
  )
}
function oneBand(i) {
  const b = C.bands[i],
    isOn = active(i)
  return (
    back +
    `<div class="eyebrow">DESI DR2 · ${isOn ? 'Included' : 'Held out'}</div><h1>${label(i)}</h1>
 ${pair('Forecast', D.gain[i] == null ? 'No pair' : fix(D.gain[i], 3) + ' bits')}
 ${pair('Alone · Δ log₁₀ BF', signed(D.out.singles[i], 3))}
 ${pair('Given the others', signed(D.out.switches[i], 3))}
 ${isOn ? pair('Shapley share', signed(D.out.partial[i], 3)) : ''}
 ${button('band:' + i, isOn ? 'Remove this test' : 'Include this test', true)}${button('only:' + i, 'Use this test alone')}
 ${bars()}<hr>
 <h3>Published distances</h3>
 ${b.rows
   .map((j) => {
     const r = C.rulers[j]
     return pair(
       r.kind + ' / r<sub>d</sub>',
       fix(r.value, 4) + ' ± ' + fix(r.sigma, 4),
     )
   })
   .join('')}
 ${
   b.rho === null
     ? '<p>This bin contains a single volume distance. It cannot yield the two-direction test.</p>'
     : pair('Correlation ρ', signed(b.rho, 3)) +
       pair('Coasting contrast', signed(b.contrast, 2) + 'σ') +
       '<p>Coasting predicts Dₘ − (1+z) ln(1+z) Dₕ = 0. The ruler length cancels. This is the measured difference in units of its uncertainty.</p>' +
       (b.contrast > 0
         ? '<p>A positive difference is compatible with expansion that slowed down. This test alone cannot establish acceleration.</p>'
         : '<p>A negative difference points below the flat, nonaccelerating bound. Measurement uncertainty still matters.</p>')
 }
 ${ext(desiRoot + 'mean.txt', 'DESI data')} · ${link('tests', 'All tests')}`
  )
}
function inspector() {
  switch (pick.kind) {
    case 'survey':
      return survey(pick.id)
    case 'row':
      return observation(+pick.id)
    case 'band':
      return oneBand(+pick.id)
    case 'sn':
      return (
        back +
        `<span class="eyebrow">Pantheon+</span><h1>20 surveys</h1><p>Some surveys saw the same explosion. The full sample here contains 1,473 distinct identifiers.</p>${button('restore', 'Restore all light curves')}${Object.entries(
          G,
        )
          .sort((a, b) => b[1].length - a[1].length)
          .map(([s, ids]) =>
            item(
              'survey',
              s,
              s,
              'light curves',
              ids.filter((i) => !S.omit.includes(i)).length +
                ' / ' +
                ids.length,
            ),
          )
          .join('')}`
      )
    default:
      return experiment()
  }
}
function testsView() {
  const peak = best()
  const rows = C.bands
    .map(
      (b, i) => `<div class="test ${active(i) ? 'marked' : ''}">
 <input type="checkbox" data-act="band:${i}" aria-label="Include ${label(i)}" ${active(i) ? 'checked' : ''}>
 ${nav('band', i, b.z)}<div>${D.gain[i] == null ? '—' : fix(D.gain[i], 3) + ' bit<div class="bar"><i style="width:' + D.gain[i] * 100 + '%"></i></div>'}</div>
 <span class="${D.out.singles[i] > 0 ? 'blue' : 'amber'}">${signed(D.out.singles[i])}</span><span>${signed(D.out.switches[i])}</span><span>${active(i) ? signed(D.out.partial[i]) : '—'}</span></div>`,
    )
    .join('')
  const delta = D.out.log_bf - D.out.sn_bf
  const sum = D.out.singles.reduce((acc, x, i) => acc + (active(i) ? x : 0), 0)
  return `<span class="eyebrow">Galaxy distances · DESI DR2</span>
 <h1>Which test would you run first?</h1>
 <p>Using the supernova fit, redshifts and published errors, the engine picks <strong>${label(peak)}</strong>. Its predicted information gain is ${fix(D.gain[peak], 3)} bits out of one possible bit. This is a retrospective exercise.</p>
 <div class="buttons"><button class="primary" data-act="only:${peak}">Try ${label(peak)} alone</button><button class="secondary" data-act="without">All except 2.33</button><button class="secondary" data-act="all">All seven</button><button class="secondary" data-act="clear">Clear</button><button class="secondary" data-act="conflicts">Find conflicts →</button></div>
 <div class="test head"><span></span><span>Redshift</span><span>Forecast</span><span>Alone</span><span>With others</span><span>Shapley</span></div>${rows}
 <p class="small">Click a redshift to inspect the data. Each score after the forecast is a change in log₁₀ Bayes factor. +1 means tenfold more support for ΛCDM. A negative value favors coasting.</p>
 <h2>${nActive() < 2 ? 'What changes when tests share a ruler?' : 'What did the combination add?'}</h2>
 ${
   nActive() < 2
     ? '<p>Try all seven bins together. Then give each one its own ruler and watch which measurements lose influence.</p>'
     : `<p>The selected tests add <b>${signed(delta)} log units</b> together. Adding their individual scores would give ${signed(sum)}. ${S.split ? 'The ΛCDM matter fraction still ties the bins together.' : 'A single ruler forces distant and nearby measurements to agree on a length scale.'}</p>`
 }
 <div style="max-width:420px">${radio('split', [
   [false, 'One shared ruler'],
   [true, 'Separate rulers'],
 ])}</div>
 <details><summary>How to read the columns</summary><p>Forecast estimates how well a single scale-free contrast can distinguish these two universes. The forecast assumes equal odds after the supernova fit. It uses the release covariance and redshifts without the measured distance values. The first bin lacks a pair.</p>
 <p>Alone scores one full bin alongside the supernovae. With others measures the effect of adding that bin to the other checked bins. The Shapley value averages its contribution over every order of adding the checked bins. The shares add up to the total change. The fit integrates the common matter fraction in all three calculations.</p></details>`
}
function curvesView() {
  const points = D.out.curve
  const a = S.fraction / 100
  const lo = Math.min(-0.1, ...points.flatMap((p) => [p[1], a * p[2]])) - 0.02,
    hi = Math.max(0.2, ...points.flatMap((p) => [p[1], a * p[2]])) + 0.04
  const xx = (z) => 64 + (z * 655) / 2.33,
    yy = (m) => 42 + (286 * (hi - m)) / (hi - lo)
  const line = (i, v) =>
    points.map((p) => fix(xx(p[0]), 1) + ',' + fix(yy(p[i] * v), 1)).join(' ')
  const ticks = Array.from({ length: 6 }, (_, i) => lo + ((hi - lo) * i) / 5)
  const peak = points.reduce((p, c) =>
    Math.abs(p[1]) > Math.abs(c[1]) ? p : c,
  )
  return `<div class="eyebrow">Distance and brightness</div><h1>What would the telescope see?</h1>
 <p>Farther supernovae look dimmer. A change in the explosions themselves could make them dimmer too. Both effects can draw the same curve.</p>
 <div class="inline"><span><i class="key"></i>Flat ΛCDM</span><span><i class="key gold"></i>Coasting + ${S.fraction}% drift</span></div>
 <svg viewBox="0 0 760 390" class="chart" role="img" aria-label="Predicted magnitude offset relative to a coasting universe">
 <text x="64" y="19">Fainter ↑  ·  magnitude offset</text>
 ${ticks.map((m) => `<line x1="64" y1="${yy(m)}" x2="719" y2="${yy(m)}"/><text x="54" y="${yy(m) + 4}" text-anchor="end">${fix(m)}</text>`).join('')}
 ${[0, 0.5, 1, 1.5, 2, 2.33].map((z) => `<text x="${xx(z)}" y="349" text-anchor="middle">${z}</text>`).join('')}
 <text x="390" y="381" text-anchor="middle">Redshift z</text>
 <line x1="64" x2="719" y1="${yy(0)}" y2="${yy(0)}" style="stroke:#9da9b5" stroke-dasharray="4 6"/>
 <polyline fill="none" stroke="#80d9fa" stroke-width="4" points="${line(1, 1)}"/>
 <polyline fill="none" stroke="#ffc183" stroke-width="3.8" stroke-dasharray="9 6" points="${line(2, a)}"/></svg>
 <p>Relative to unmodified coasting, the largest offset on the blue curve is <b>${fix(peak[1], 3)} magnitudes</b> at z ≈ ${fix(peak[0])}. The zero line represents constant expansion with stable supernovae.</p>
 <div class="buttons"><button class="secondary" data-act="fraction:0">Remove drift</button><button class="secondary" data-act="twin">Match both predictions</button><button class="primary" data-act="tests">Compare galaxy distances →</button></div>
 <p class="small">These are theoretical curves at each model’s posterior mean parameter. They omit the common zero point and random drift. Adding DESI measurements can shift the blue curve because only ΛCDM ties supernova brightness to the expansion history.</p>
 <h2>How the trick works</h2><p>For a given matter fraction, subtract the brightness predicted by coasting from the brightness predicted by ΛCDM. Give the coasting universe that exact difference as a redshift-dependent correction. The second model uses its own parameter to choose the shape of the correction. It has no physical explanation for the change.</p>
 <p>A million more supernovae measured the same way still couldn’t distinguish this pair at 100% drift. A different type of observation can.</p>`
}
const editionName = (id) => (id === 'hoyt' ? 'Hoyt update' : 'Original')
const editionPicker = () =>
  C.hoyt
    ? radio('edition', [
        ['original', 'Original'],
        ['hoyt', 'Hoyt update'],
      ])
    : ''
const hoytRoot =
  'https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/'
const hoytURL = hoytRoot + 'Pantheon%2BSH0ES_HoytFixLowZbiasCorr.dat'
const sources = () =>
  C.hashes.trimEnd() + (D.edition === 'hoyt' ? '\n' + D.revision : '') + '\n'
function calibration() {
  const instructions =
    'Run <code>make fetch-hoyt</code> and restart the explorer to compare the two catalogues.'
  if (!C.hoyt)
    return '<h2>Original Pantheon+ magnitudes</h2><p>' + instructions + '</p>'
  const now = history[0]
  const other = history.find((h) => {
    const { edition, ...settings } = h.scenario
    return (
      edition !== D.edition &&
      JSON.stringify(settings) === JSON.stringify(D.scenario)
    )
  })
  const changed = C.hoyt.changed.filter((i) => !D.scenario.omit.includes(i))
  const label = D.edition === 'hoyt' ? 'Original' : 'Hoyt update'
  const next = D.edition === 'hoyt' ? 'original' : 'hoyt'
  let result = pair('Rows beyond 3σ', now.flags.length)
  if (other) {
    const [base, update] = D.edition === 'hoyt' ? [other, now] : [now, other]
    const changes = (from, to, title) => {
      const rows = to.flags.filter((i) => !from.flags.includes(i))
      return rows.length
        ? pair(
            title,
            rows
              .map((i) =>
                nav('row', i, esc(C.rows[i].cid) + ' · ' + C.rows[i].survey),
              )
              .join(' / '),
          )
        : ''
    }
    result =
      '<p class="small">Original → Hoyt update at the same settings</p>' +
      pair('Matter fraction', fix(base.mean, 5) + ' → ' + fix(update.mean, 5)) +
      pair('Rows beyond 3σ', base.flags.length + ' → ' + update.flags.length) +
      changes(base, update, 'Entered the list') +
      changes(update, base, 'Left the list')
  }
  return `<h2>Which rows need a second look?</h2>
 <p>Among the included light curves, ${changed.length} differ in magnitude between the original file and the ${ext(hoytURL, 'Hoyt catalogue')}. Both fits use the original names, row order and covariance.</p>
 ${result}
 <p class="small">We flag conditional residuals above 3σ in either direction. A flagged row can have a correct measurement. Changing other rows can move it across the line.</p>
 <div class="buttons"><button class="secondary" data-act="edition:${next}">Switch to ${label}</button><button class="secondary" data-act="compare-all">Compare default fits with all DESI bins</button></div>
 <p class="small">${ext('https://arxiv.org/abs/2601.19424', 'Hoyt et al.')} · ${ext('https://github.com/FactGraph/FactGraph/tree/main/experiments/025-calibration', 'How we checked the correction')}</p>`
}

function auditView() {
  return `<span class="eyebrow">Audit trail</span><h1>Trace the calculation</h1>
 <p>This local analysis starts at the published survey tables. Flat ΛCDM assumes matter and a cosmological constant. Coasting holds the expansion rate of the scale factor constant. A Bayes factor compares how well each model predicted the data after averaging over its parameters. The large odds describe their relative fit under the assumptions below.</p>
 ${calibration()}
 <h2>Last run</h2>
 ${pair('Rust inference', fix(D.ms, 3) + ' ms')}${pair(
   'Salsa query bodies executed',
   Object.values(D.calls).reduce((a, b) => a + b, 0),
 )}
 ${Object.entries(D.calls)
   .map(([k, v]) => pair(k, v))
   .join('')}
 <p class="small">The timer includes edits and query evaluation. It excludes loading, JSON, transport and rendering. The ${count(C.nodes)} membership nodes comprise 1,590 rows, 20 surveys, seven DESI bins and two roots. Numerical queries run over blocks.</p>
 <div class="buttons"><button class="secondary" data-act="repeat">Repeat unchanged</button><button class="secondary" data-act="save">Export run ↓</button></div>
 <h2>Recent changes</h2>
 ${history
   .slice(0, 8)
   .map(
     (v, i) =>
       '<div class="row"><span>' +
       esc(v.title) +
       ' · ' +
       editionName(v.scenario.edition) +
       '</span><span class="num">' +
       fix(v.score, 3) +
       ' log₁₀ BF</span>' +
       (i === 0 ? 'Current' : link('replay:' + i, 'Replay')) +
       '</div>',
   )
   .join('')}
 <h2>Inputs</h2>
 <p>${ext(snRoot + 'README', 'Pantheon+')} · ${ext('https://arxiv.org/abs/2202.04077', 'Brout et al.')}<br>Use zHD &gt; 0.01 and m_b_corr. Keep 1,590 of 1,701 light curves. Select the same rows and columns in STAT+SYS. Average its two triangles to remove rounding differences of at most 3.1 × 10⁻⁸ mag². No Cepheid distances enter the fit.</p>
 <p>${ext(desiRoot + 'mean.txt', 'DESI DR2 measurements')} · ${ext(desiRoot + 'cov.txt', 'Covariance')} · ${ext('https://arxiv.org/abs/2503.14738', 'DESI Collaboration')}<br>Use 13 Gaussian distance measurements in seven redshift blocks. The two directions within each pair have correlated errors. We assume independent errors between the two releases.</p>
 <details><summary>Source file hashes · SHA-256</summary>${sources()}
   .trim()
   .split('\n')
   .map(
     (line) =>
       '<p class="small break">' +
       esc(line.slice(66)) +
       '<br><code>' +
       line.slice(0, 64) +
       '</code></p>',
   )
   .join('')}</details>
 <h2>What the models assume</h2>
 <p>Both geometries are flat. ΛCDM uses E(z) = √[1 + Ωₘ((1+z)³ − 1)]. Coasting uses E(z) = 1+z. Integrate 1/E from 0 to z for the dimensionless transverse distance D. The supernova prediction is M + 5 log₁₀[(1+zHEL) D(zHD)].</p>
 <p>The alternative adds a fraction of 5 log₁₀[DΛ / Dcoast] to the coasting magnitude. Its free shape parameter has the same uniform prior on [0,1] as Ωₘ. The deterministic correction is constructed for this test. The data do not establish a physical drift law.</p>
 <p>The correlated Gaussian likelihood integrates M ∼ N(23.8, 5²) analytically. A shared optional β z/(1+z) term has β ∼ N(0, ${fix(S.width / 100)}²). Each model has the same nuisance priors. The graph integrates the matter or shape parameter over ${C.grid} midpoint cells in log space. The distance integral uses 16-point Gauss–Legendre quadrature.</p>
 <p>DESI measures transverse, radial and volume distances in sound-horizon units. They scale as D, 1/E and [zD²/E]⅓. The multiplier c/(H₀ r<sub>d</sub>) has a Gaussian prior with mean 30 and standard deviation 5. It is untruncated for analytic integration. The separate-ruler option draws a new multiplier per bin. That option is a stress test.</p>
 <p>The forecast integrates the expected entropy reduction of a single scale-free contrast. It uses supernova weights and Gaussian errors in each direction. The full score also uses distance amplitudes. These are distinct calculations.</p>
 <h2>Where verification ends</h2>
 <p>${ext('/proof', 'Lean source')} checks equality of the idealized brightness families and a bound on the distance ratio under a specified expansion condition. The proofs do not cover the data, the Rust implementation or the physical assumptions.</p>
 <p>The fixed releases already reflect choices about calibration and sample selection. You can inspect the original rows and vary assumptions in this fit. There is no raw image reduction, CMB likelihood, free curvature or time-varying dark energy here. A win against the constructed rival cannot identify the cause of acceleration.</p>`
}
function conflictView() {
  const v = D.coalitions
  const pairs = C.bands
    .flatMap((b, i) =>
      C.bands.slice(0, i).map((_, j) => {
        const mask = (1 << i) | (1 << j),
          ind = D.out.singles[i] + D.out.singles[j]
        return {
          i,
          j,
          mask,
          ind,
          joint: v[mask] - v[0],
          gap: v[mask] - v[0] - ind,
        }
      }),
    )
    .sort((a, b) => Math.abs(b.gap) - Math.abs(a.gap))
  const pair = pairs[0],
    { i, j, ind, gap, joint } = pair
  const x0 = Math.floor(
    Math.min(...D.scales.flat().map(([m, s]) => m - s)) - 0.2,
  )
  const x1 = Math.ceil(
    Math.max(...D.scales.flat().map(([m, s]) => m + s)) + 0.2,
  )
  const x = (m) => 100 + (595 * (m - x0)) / (x1 - x0)
  const title = (k) => 'z = ' + C.bands[k].z
  const chart = D.scales
    .map((s, k) => {
      const cy = 44 + k * 44
      return (
        `<g opacity="${k === i || k === j ? 1 : 0.65}"><text x="7" y="${cy + 4}">${title(k)}</text>` +
        s
          .map(([m, sd], t) => {
            const c = t ? '#ffc183' : '#80d9fa',
              y = cy + (t ? 6 : -6),
              anchor = x(m) > 592 ? 'end' : 'start'
            return `<path d="M ${x(m - sd)} ${y} H ${x(m + sd)}" stroke="${c}" stroke-width="2.5"/>
     <circle fill="${c}" cx="${x(m)}" cy="${y}" r="4"><title>${fix(m)} ± ${fix(sd)}</title></circle>
     ${i === k || j === k ? `<text text-anchor="${anchor}" x="${anchor === 'end' ? x(m - sd) - 7 : x(m + sd) + 7}" y="${y + 4}" style="fill:${c}">${fix(m)}</text>` : ''}`
          })
          .join('') +
        '</g>'
      )
    })
    .join('')
  return `<span class="eyebrow">Search · 21 pairs of measurements</span>
 <h1>${S.split ? 'What if each bin gets its own ruler?' : 'Where do the measurements disagree?'}</h1>
 <p>${S.split ? 'The orange estimates can now differ without penalty. The engine has reranked all pairs. The common matter fraction in ΛCDM can still make their scores interact.' : 'A standard ruler is a pattern of known relative size in the distribution of matter. If expansion coasted, how big would that ruler have to be? We can ask each redshift separately.'}</p>
 <div class="inline"><span><i class="key"></i>Flat ΛCDM</span><span><i class="key gold"></i>Coasting</span></div>
 <svg class="chart" viewBox="0 0 716 365" role="img" aria-label="Independent estimates of ruler scale in each redshift bin">
 ${Array.from({ length: x1 - x0 + 1 }, (_, m) => `<line x1="${x(x0 + m)}" y1="14" x2="${x(x0 + m)}" y2="331"/><text text-anchor="middle" x="${x(x0 + m)}" y="355">${x0 + m}</text>`).join('')}
 ${chart}</svg>
 <p class="small">Each line shows the posterior mean ± one standard deviation of c/(H₀ r<sub>d</sub>) from the supernovae and one DESI bin. These separate fits stay fixed when you change the joint model. The highlighted pair has the largest absolute gap between its joint and summed scores.</p>
 <h2>${title(j)} and ${title(i)}</h2>
 <p>Adding their separate log₁₀ scores gives <strong>${signed(ind)}</strong>. Fitting them together gives <strong>${signed(joint)}</strong>. The difference is <b class="blue">${signed(gap)}</b>. Both scores measure the change from supernovae alone.</p>
 <div class="buttons"><button class="primary" data-act="pair:${pair.mask}">Fit this pair</button><button class="secondary" data-act="split:${!S.split}">${S.split ? 'Restore one ruler' : 'Allow separate rulers'}</button></div>
 <p class="small">This search used the measured values. The ranking is exploratory. Selecting the largest disagreement is no additional evidence.</p>
 <details><summary>Inspect all 21 pairs</summary>${pairs.map((p) => `<button class="item" data-act="pair:${p.mask}"><span>${title(p.j)} and ${title(p.i)}</span><span class="num">gap ${signed(p.gap, 3)} ›</span></button>`).join('')}</details>`
}
function display(reset = false) {
  if (!D) return
  const side = $('side'),
    more = $('assumptions')?.open
  const y = side.scrollTop
  if (dragging && $('odds')) {
    $('odds').innerHTML = bars()
    $('spark').innerHTML = spark()
  } else {
    side.innerHTML = inspector()
    if (more && $('assumptions')) $('assumptions').open = true
    side.scrollTop = reset ? 0 : y
  }
  const d = $('detail')
  $('map').hidden = view !== 'map'
  d.hidden = view === 'map'
  if (!d.hidden) {
    const offset = d.scrollTop
    d.innerHTML =
      '<div>' +
      {
        tests: testsView,
        curves: curvesView,
        conflicts: conflictView,
        audit: auditView,
      }[view]() +
      '</div>'
    d.scrollTop = reset ? 0 : offset
  }
  for (const b of document.querySelectorAll('[data-view]'))
    b.setAttribute('aria-pressed', b.dataset.view === view)
  map.update(D, pick)
  $('nodeCount').textContent =
    count(C.nodes) + ' nodes' + (D.edition === 'hoyt' ? ' · Hoyt' : '')
  const n = Object.values(D.calls).reduce((a, b) => a + b, 0)
  $('stat').textContent =
    'Rust + Salsa · ' + count(n) + ' queries ran · ' + fix(D.ms) + ' ms'
}
function go(v) {
  view = v
  pick = { kind: 'home' }
  display(true)
  if (innerWidth <= 820) scrollTo(0, 0)
}
function select(kind, id) {
  if (kind === 'conflicts') return go('conflicts')
  if (kind === 'bao') return go('tests')
  if (['row', 'band'].includes(kind)) id = +id
  pick = { kind, id }
  display(true)
  if (innerWidth <= 820) $('side').scrollIntoView({ block: 'start' })
}
function error(e) {
  $('error').textContent = String(e)
  $('error').hidden = false
}
async function run(title, reset = false) {
  const req = ++serial
  try {
    $('error').hidden = true
    const { edition, ...scenario } = S
    const r = await fetch('/api/run', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ edition, scenario }),
    })
    if (!r.ok) throw Error(await r.text())
    const d = await r.json()
    if (req !== serial) return
    D = d
    S = { ...d.scenario, edition: d.edition }
    history = [
      {
        title,
        prior,
        flags: D.out.residual.flatMap((r, i) =>
          r !== null && Math.abs(r) > 3 ? [i] : [],
        ),
        score: D.out.log_bf,
        mean: D.out.joint.mean,
        scenario: S,
      },
      ...history.slice(0, 49),
    ]
    display(reset)
    return req
  } catch (e) {
    if (req === serial) {
      if (D) S = { ...D.scenario, edition: D.edition }
      error(e)
    }
  }
}
function save() {
  const json = {
    experiment: 'coasting-drift-v2',
    request: { edition: D.edition, scenario: D.scenario },
    priorLog10: prior,
    run: D,
    history: history.map(
      ({ scenario: { edition, ...scenario }, ...entry }) => ({
        ...entry,
        edition,
        scenario,
      }),
    ),
    sources: sources(),
    historyRevision: history.some((h) => h.scenario.edition === 'hoyt')
      ? C.hoyt.source
      : undefined,
    omitted: D.scenario.omit.map((i) => ({
      ...C.rows[i],
      mag: D.edition === 'hoyt' ? C.hoyt.mag[i] : C.rows[i].mag,
    })),
    bands: C.bands,
  }
  const a = document.createElement('a')
  a.href = URL.createObjectURL(
    new Blob([JSON.stringify(json, null, 2)], { type: 'application/json' }),
  )
  a.download = 'factgraph-sky.json'
  a.click()
  setTimeout(() => URL.revokeObjectURL(a.href), 1000)
}
async function compareAll() {
  clearTimeout(timer)
  dragging = false
  prior = 0
  pick = { kind: 'home' }
  S = { ...defaultState(), mask: 127 }
  const id = await run('Seven bins')
  if (id === serial) await change({ edition: 'hoyt' }, 'Seven bins')
}
function change(set, title, reset = false) {
  S = { ...S, ...set }
  return run(title, reset)
}
function toggle(ids) {
  const list = new Set(S.omit)
  const remove = ids.some((i) => !list.has(i))
  for (const i of ids) remove ? list.add(i) : list.delete(i)
  if (list.size >= C.rows.length)
    return error('Keep at least one light curve in the fit.')
  return change(
    { omit: [...list] },
    (remove ? 'Removed ' : 'Restored ') + ids.length + ' rows',
  )
}
function act(a) {
  const [op, k] = a.split(':'),
    i = +k
  switch (op) {
    case 'map':
    case 'curves':
    case 'conflicts':
    case 'audit':
    case 'tests':
      return go(op)
    case 'home':
      return select('home')
    case 'sn':
      return select('sn')
    case 'save':
      return save()
    case 'edition':
      return change({ edition: k }, 'Changed catalogue')
    case 'compare-all':
      return compareAll()
    case 'repeat':
      return run('Unchanged')
    case 'replay':
      pick = { kind: 'home' }
      prior = history[i].prior
      S = history[i].scenario
      return run('Replay', true)
    case 'reset':
      clearTimeout(timer)
      dragging = false
      $('search').value = ''
      map.reset()
      prior = 0
      pick = { kind: 'home' }
      view = 'map'
      S = defaultState()
      return run('Reset', true)
    case 'toggle':
      return toggle([i])
    case 'group':
      return toggle(G[k])
    case 'object':
      return toggle(
        C.rows
          .map((s, j) => (s.cid === C.rows[i].cid ? j : -1))
          .filter((j) => j >= 0),
      )
    case 'restore':
      return change({ omit: [] }, 'All surveys')
    case 'locate':
      view = 'map'
      display()
      map.locate(pick.kind, pick.id)
      if (innerWidth <= 820) scrollTo(0, 0)
      return
    case 'fraction':
      return change({ fraction: i }, 'Drift ' + i + '%')
    case 'split':
      return change(
        { split: k === 'true' },
        k === 'true' ? 'Separate rulers' : 'Shared ruler',
      )
    case 'twin':
      return change({ fraction: 100, mask: 0 }, 'Exact twin')
    case 'clear':
      return change({ mask: 0 }, 'No DESI')
    case 'band':
      return change(
        { mask: S.mask ^ (1 << i) },
        (active(i) ? 'Removed ' : 'Added ') + label(i),
      )
    case 'only':
      pick = { kind: 'band', id: i }
      return change({ mask: 1 << i }, 'Only ' + label(i), true)
    case 'without':
      pick = { kind: 'home' }
      return change({ mask: 63 }, 'All except 2.33', true)
    case 'pair':
      pick = { kind: 'home' }
      return change({ mask: i }, 'Pair fit', false)
    case 'all':
      pick = { kind: 'home' }
      return change({ mask: 127 }, 'All seven bins', true)
  }
}
function search() {
  if (!C) return
  const needle = $('search').value.trim().toLowerCase(),
    hits = $('hits')
  hits.hidden = !needle
  if (!needle) return
  const results = []
  for (const [s, ids] of Object.entries(G))
    if (s.toLowerCase().includes(needle))
      results.push(
        nav('survey', s, esc(s) + '<small>Survey · ' + ids.length + '</small>'),
      )
  C.bands.forEach((b, i) => {
    if (('desi ' + label(i)).includes(needle))
      results.push(nav('band', i, label(i) + '<small>DESI</small>'))
  })
  for (const [j, r] of C.rows.entries()) {
    if (
      ('sn ' + r.cid + ' ' + r.survey + ' ' + r.z)
        .toLowerCase()
        .includes(needle)
    )
      results.push(
        nav(
          'row',
          j,
          esc(r.cid) + '<small>' + r.survey + ' · ' + r.z + '</small>',
        ),
      )
    if (results.length >= 25) break
  }
  hits.innerHTML = results.join('') || 'No matching rows'
}
document.addEventListener('click', (e) => {
  const t = e.target.closest('button,input')
  if (!e.target.closest('.find')) $('hits').hidden = true
  if (!D || !t) return
  if (t.dataset.view) go(t.dataset.view)
  else if (t.dataset.pick) {
    const { pick: k, id } = t.dataset
    if (t.closest('#hits')) {
      $('hits').hidden = true
      $('search').value = ''
      if (k === 'row' || k === 'survey') map.locate(k, k === 'row' ? +id : id)
    }
    select(k, id)
  } else if (t.dataset.act) act(t.dataset.act)
})
let timer
document.addEventListener('input', (e) => {
  const k = e.target.dataset.key
  if (!k) return
  const v = +e.target.value
  $(k + 'Val').textContent =
    v + { fraction: '%', width: ' × 0.01 mag', prior: '' }[k]
  dragging = true
  if (k === 'prior') {
    prior = v
    display()
    return
  }
  clearTimeout(timer)
  timer = setTimeout(
    () =>
      change(
        { [k]: v },
        k === 'width' ? 'σ = ' + fix(v / 100) : 'Drift ' + v + '%',
      ),
    40,
  )
})
document.addEventListener('change', (e) => {
  const k = e.target.dataset.key
  if (!k) return
  clearTimeout(timer)
  dragging = false
  const v = +e.target.value
  if (k === 'prior') history[0] = { ...history[0], prior: v }
  if (k === 'prior' || S[k] === v) {
    display()
    $(k)?.focus({ preventScroll: true })
    return
  }
  change(
    { [k]: v },
    k === 'width' ? 'σ = ' + fix(v / 100) : 'Drift ' + v + '%',
  ).then(() => $(k)?.focus({ preventScroll: true }))
})
$('search').oninput = search
$('search').onfocus = search
document.onkeydown = (e) => {
  if (!D) return
  if (e.key === 'Escape') {
    $('hits').hidden = true
    $('search').blur()
    select('home')
  }
  if (e.key === '/' && document.activeElement !== $('search')) {
    e.preventDefault()
    go('map')
    $('search').focus()
  }
  if (e.key === 'Enter' && document.activeElement === $('search'))
    $('hits').querySelector('button')?.click()
}
$('trace').onclick = () => go('audit')
$('reset').onclick = () => act('reset')
$('save').onclick = () => {
  if (D) save()
}
async function init() {
  C = await (await fetch('/api/catalog')).json()
  G = Object.create(null)
  C.rows.forEach((r, i) => (G[r.survey] ??= []).push(i))
  map = graph(C, G, select)
  await run('Supernovae only')
}
init().catch(error)
