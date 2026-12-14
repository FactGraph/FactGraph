const TAU = Math.PI * 2
const cold = '#8ddfff',
  warm = '#ffc38a'
const $ = (id) => document.getElementById(id)
export function graph(catalog, groups, choose) {
  const canvas = $('space'),
    ctx = canvas.getContext('2d'),
    tip = $('tip')
  const centers = [
    [150, 225],
    [365, 107],
    [535, 195],
    [208, 547],
    [413, 572],
    [82, 388],
    [580, 472],
    [292, 220],
    [449, 278],
    [336, 467],
    [523, 406],
    [452, 460],
    [200, 339],
    [258, 415],
    [258, 111],
    [532, 601],
    [135, 465],
    [629, 264],
    [85, 515],
    [319, 630],
  ]
  const hubs = Object.entries(groups)
    .sort((a, b) => b[1].length - a[1].length)
    .map(([name, ids], i) => {
      const [x, y] = centers[i],
        r = 8 + Math.sqrt(ids.length) * 4.15
      const stars = ids.map((id, j) => {
        const a = j * 2.399963 + i,
          t = 7 + (r - 7) * Math.sqrt((j + 0.5) / ids.length)
        return {
          kind: 'row',
          id,
          x: x + t * Math.cos(a),
          y: y + t * Math.sin(a),
        }
      })
      return { kind: 'survey', id: name, x, y, r, stars }
    })
  const tests = catalog.bands.map((band, id) => {
    const a = (id - 3) * 0.484
    return {
      kind: 'band',
      id,
      x: 769 + 164 * Math.cos(a),
      y: 347 + 237 * Math.sin(a),
    }
  })
  const left = { x: 350, y: 350, kind: 'sn' },
    right = { x: 769, y: 347, kind: 'bao' }
  const gap = { x: 618, y: 348, kind: 'conflicts' }
  const stars = hubs.flatMap((h) => h.stars),
    positions = []
  for (const s of stars) positions[s.id] = s
  let w,
    h,
    base = 1,
    z = 1,
    x = 0,
    y = 0,
    pan,
    hover,
    focus,
    data,
    invert = false,
    omit = new Set(),
    frame
  const paint = () => {
    if (!frame)
      frame = requestAnimationFrame(() => {
        frame = 0
        draw()
      })
  }
  const pix = () => base * z
  function circle(x, y, r, color, stroke, width = 1) {
    ctx.beginPath()
    ctx.arc(x, y, r, 0, TAU)
    if (color) {
      ctx.fillStyle = color
      ctx.fill()
    }
    if (stroke) {
      ctx.lineWidth = width
      ctx.strokeStyle = stroke
      ctx.stroke()
    }
  }
  function glow(x, y, r, rgb) {
    const g = ctx.createRadialGradient(x, y, 0, x, y, r)
    g.addColorStop(0, rgb + '55')
    g.addColorStop(0.5, rgb + '16')
    g.addColorStop(1, rgb + '00')
    circle(x, y, r, g)
  }
  function label(t, x, y, c, size = 13, bold = 500) {
    const px = Math.min(
      28 / pix(),
      Math.max(
        size,
        Math.min(size * (bold === 600 ? 1.16 : 1.5), 11.5 / pix()),
      ),
    )
    ctx.font =
      bold + ' ' + px + 'px -apple-system, BlinkMacSystemFont, sans-serif'
    ctx.textAlign = 'center'
    ctx.strokeStyle = '#0c1926bb'
    ctx.lineWidth = 3
    ctx.lineJoin = 'round'
    ctx.strokeText(t, x, y)
    ctx.fillStyle = c
    ctx.fillText(t, x, y)
  }
  function link(a, b, c, width, curve = 0.13) {
    const dx = b.x - a.x,
      dy = b.y - a.y
    ctx.beginPath()
    ctx.moveTo(a.x, a.y)
    ctx.quadraticCurveTo(
      a.x + dx * 0.52 + dy * curve,
      a.y + dy * 0.52 - dx * curve,
      b.x,
      b.y,
    )
    ctx.strokeStyle = c
    ctx.lineWidth = width
    ctx.stroke()
  }
  function core(node, r, title, sub, col, active) {
    const { x, y } = node
    glow(x, y, r * 1.9, col)
    circle(x, y, r + 6, null, col + '36', 1)
    circle(x, y, r, '#0c1926', col + (active ? 'ff' : '8a'), active ? 2 : 1.3)
    label(title, x, y + 1, col, 17, 600)
    label(sub, x, y + 20, '#b0c2d4', 12)
  }
  function draw() {
    if (!data || !w) return
    const dpr = canvas.width / w,
      t = pix()
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
    ctx.clearRect(0, 0, w, h)
    ctx.save()
    ctx.translate(w / 2 + x, h / 2 + y)
    ctx.scale(t, t)
    ctx.translate(-505, -348)
    const pick = hover || focus
    const sel = pick?.kind === 'row' ? catalog.rows[pick.id] : null
    const hot = sel?.survey || (pick?.kind === 'survey' ? pick.id : null)
    // Each spoke terminates at a real membership query. The two curves
    // between hubs stand for the two models under comparison.
    for (const sign of [1, -1])
      link(
        left,
        right,
        sign === 1 ? '#88d9ff75' : '#ffc18370',
        1.5,
        sign * 0.065,
      )
    for (const b of tests) {
      const active = data.scenario.mask & (1 << b.id)
      ctx.setLineDash(active ? [] : [4, 5])
      link(right, b, active ? warm + 'cb' : '#b4906966', active ? 2 : 1, 0.1)
      ctx.setLineDash([])
    }
    for (const g of hubs) {
      const on = g.stars.some((s) => !omit.has(s.id)),
        bright = g.id === hot
      link(
        left,
        g,
        bright ? cold : on ? '#6ebef281' : '#39506477',
        bright ? 2.4 : 1 + g.r / 125,
      )
      if (bright || on)
        glow(g.x, g.y, g.r * 1.48, bright ? '#329deb' : '#136090')
      for (const s of g.stars)
        if (!omit.has(s.id))
          link(g, s, bright ? '#89dcff33' : '#5dc6fd19', 0.64, 0.26)
    }
    for (const g of hubs) {
      let n = 0
      for (const s of g.stars) {
        const active = !omit.has(s.id),
          res = data.out.residual[s.id],
          mag = Math.min(1, Math.abs(res ?? 0) / 3)
        const c = !active
          ? '#39424b'
          : invert
            ? res > 0
              ? '#ffd09a'
              : '#82d6ff'
            : g.id === hot
              ? '#c8f2ff'
              : mag > 0.8
                ? '#effcff'
                : cold
        const radius = Math.min(2.9, 1.35 + mag * 1.14 + 0.27 / t)
        if (active) n++
        ctx.globalAlpha = !active
          ? 0.66
          : invert
            ? 0.24 + 0.76 * mag
            : 0.6 + 0.4 * mag
        circle(s.x, s.y, radius, c)
        ctx.globalAlpha = 1
      }
      circle(g.x, g.y, 4.2, '#0a1725', n ? cold : '#52616f', 1.4)
      const ly = g.y + g.r + 17
      if (g.id === hot) circle(g.x, g.y, g.r + 4, null, cold + '72', 1.3)
      label(
        g.id,
        g.x,
        ly,
        n ? (g.id === hot ? 'white' : '#c0d6ea') : '#657384',
        13,
        530,
      )
    }
    for (const b of tests) {
      const on = data.scenario.mask & (1 << b.id),
        active = pick?.kind === 'band' && pick.id === b.id
      if (on || active) glow(b.x, b.y, 35, warm)
      circle(b.x, b.y, 10, '#141b21', warm + (active || on ? 'ff' : '91'), 1.4)
      circle(b.x, b.y, 4.8, on ? warm : '#785a40')
      label(
        'z ' + catalog.bands[b.id].z,
        b.x,
        b.y + 31,
        on || active ? warm : '#c7ac95',
        13,
      )
    }
    circle(
      gap.x,
      gap.y,
      20,
      '#101d2c',
      pick?.kind === 'conflicts' ? cold : '#527086',
      1.2,
    )
    label('⇄', gap.x, gap.y + 6, '#d0e3f1', 20, 600)
    label('Compare', gap.x, gap.y + 39, '#a8c0d6', 13)
    core(
      left,
      60,
      'Pantheon+',
      (stars.length - omit.size).toLocaleString('en-US') + ' curves',
      cold,
      pick?.kind === 'sn',
    )
    core(
      right,
      47,
      'DESI',
      tests.filter((b) => data.scenario.mask & (1 << b.id)).length + ' / 7',
      warm,
      pick?.kind === 'bao',
    )
    if (sel) {
      const p = positions[pick.id]
      for (const [id, r] of sel.links) {
        const b = positions[id]
        link(p, b, r > 0 ? warm + 'b0' : '#89ccffaa', 1.15, 0.15)
        circle(b.x, b.y, 5, null, r > 0 ? warm : cold)
      }
      circle(p.x, p.y, 6, '#fff', cold, 2)
    }
    ctx.restore()
  }
  function point(e) {
    const r = canvas.getBoundingClientRect()
    return [
      (e.clientX - r.left - w / 2 - x) / pix() + 505,
      (e.clientY - r.top - h / 2 - y) / pix() + 348,
    ]
  }
  function hit(e) {
    const [mx, my] = point(e),
      dist = (p) => Math.hypot(mx - p.x, my - p.y)
    if (
      dist(gap) < 30 ||
      (Math.abs(mx - gap.x) < 33 && Math.abs(my - gap.y - 34) < 10)
    )
      return gap
    if (dist(left) < 66) return left
    if (dist(right) < 53) return right
    for (const b of tests)
      if (
        dist(b) < 21 ||
        (Math.abs(b.x - mx) < 33 && Math.abs(b.y + 27 - my) < 11)
      )
        return b
    for (const g of hubs) {
      if (Math.abs(mx - g.x) < 45 && Math.abs(my - g.y - g.r - 12) < 11)
        return g
      if (dist(g) > g.r + 5) continue
      if (dist(g) < 5) return g
      let near = g,
        l = 6
      for (const s of g.stars)
        if (dist(s) < l) {
          near = s
          l = dist(s)
        }
      return near
    }
  }
  function hint(p) {
    if (p.kind === 'row') {
      const r = catalog.rows[p.id]
      return [
        'SN ' + r.cid.replace(/^SN(?=\d{4})/, ''),
        r.survey +
          ' · z ' +
          r.z +
          ' · ' +
          (data.edition === 'hoyt' ? catalog.hoyt.mag[p.id] : r.mag).toFixed(
            3,
          ) +
          ' mag',
      ]
    }
    if (p.kind === 'conflicts')
      return ['Find conflicts', 'Compare all pairs of ruler measurements']
    if (p.kind === 'survey')
      return [p.id, p.stars.length + ' light curves · Inspect survey']
    if (p.kind === 'band')
      return [
        'DESI · z ' + catalog.bands[p.id].z,
        (data.scenario.mask & (1 << p.id) ? 'Included' : 'Held out') +
          ' · Inspect test',
      ]
    return p.kind === 'sn'
      ? ['Pantheon+', 'Browse surveys']
      : ['DESI DR2', 'Compare the seven tests']
  }
  function tooltip(e) {
    if (!data) return
    hover = hit(e)
    canvas.style.cursor = hover ? 'pointer' : 'grab'
    tip.hidden = !hover
    if (hover) {
      const [title, line] = hint(hover)
      const b = document.createElement('b'),
        s = document.createElement('span')
      b.textContent = title
      s.textContent = line
      tip.replaceChildren(b, s)
      tip.style.left = Math.min(e.offsetX + 15, w - tip.offsetWidth - 8) + 'px'
      tip.style.top = Math.min(e.offsetY + 16, h - tip.offsetHeight - 8) + 'px'
    }
    paint()
  }
  function scale(f, px = 0, py = 0) {
    if (f === 1) {
      z = 1
      x = 0
      y = 0
    } else {
      const next = Math.max(0.7, Math.min(9, z * f))
      x = px - (px - x) * (next / z)
      y = py - (py - y) * (next / z)
      z = next
    }
    hover = null
    tip.hidden = true
    paint()
  }
  canvas.onwheel = (e) => {
    if (innerWidth <= 820 && !e.ctrlKey) return
    e.preventDefault()
    scale(Math.exp(-e.deltaY * 0.002), e.offsetX - w / 2, e.offsetY - h / 2)
  }
  canvas.onpointerdown = (e) => {
    pan = { x: e.clientX, y: e.clientY, ox: x, oy: y }
    canvas.setPointerCapture(e.pointerId)
  }
  canvas.onpointermove = (e) => {
    if (!pan) {
      tooltip(e)
      return
    }
    if (Math.hypot(e.clientX - pan.x, e.clientY - pan.y) > 4) pan.moved = true
    if (pan.moved) {
      x = pan.ox + e.clientX - pan.x
      y = pan.oy + e.clientY - pan.y
      tip.hidden = true
      paint()
    }
  }
  canvas.onpointerup = (e) => {
    if (pan && !pan.moved && data) {
      const p = hit(e)
      if (p) choose(p.kind, p.id)
      else choose('home')
    }
    pan = null
    tip.hidden = true
  }
  canvas.onpointerleave = () => {
    tip.hidden = true
    hover = null
    paint()
  }
  canvas.onpointercancel = () => {
    pan = null
  }
  for (const b of document.querySelectorAll('[data-zoom]'))
    b.onclick = () => scale(+b.dataset.zoom)
  $('mode').onclick = () => {
    invert = !invert
    $('mode').textContent = invert
      ? 'Blue · brighter   /   Amber · fainter   ×'
      : 'Color by residual'
    paint()
  }
  new ResizeObserver(() => {
    w = canvas.clientWidth
    h = canvas.clientHeight
    if (!w || !h) return
    canvas.width = w * devicePixelRatio
    canvas.height = h * devicePixelRatio
    base = Math.min(w / 1010, (h - 84) / 700)
    paint()
  }).observe(canvas)
  return {
    update(d, p) {
      data = d
      focus = p
      omit = new Set(d.scenario.omit)
      paint()
    },
    locate(kind, id) {
      const s = kind === 'row' ? positions[id] : hubs.find((g) => g.id === id)
      if (!s) return
      z = kind === 'row' ? 3 : 1.8
      x = (505 - s.x) * pix()
      y = (348 - s.y) * pix()
      hover = null
      paint()
    },
    reset() {
      scale(1)
    },
  }
}
