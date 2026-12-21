'use strict';
/* Galeria de cartas. Reproduz scripts/ui/guardian_card*.gd: mesmas camadas, ordem, paralaxe,
   inclinação em perspectiva e efeitos por categoria (shaders aproximados com CSS/SVG). */
const D = JSON.parse(document.getElementById('data').textContent);
const C = D.consts;
const PAR = C.PARALLAX;
const CW = C.CANVAS[0], CH = C.CANVAS[1];
const BLEED = C.BLEED;                       // [-130, -90, 900, 1040]
const TILT_MAX = 0.16;                       // rad (perspective.gdshader)
const STYLE_UI = [                           // ordem dos botões; cat = índice em guardian_card_styles.gd
  { label: 'Base', cat: 0, tip: 'Categoria Bronze: sem efeitos, cenário de amanhecer.' },
  { label: 'Épico', cat: 4, tip: 'Categoria Ultimate do jogo: ornamento épico, aura girando, auréola, noite mágica e partículas.' },
  { label: 'Prata', cat: 1, tip: 'Motivo de prata, primeiros raios, brilho leve.' },
  { label: 'Ouro', cat: 2, tip: 'Flora de ouro, tarde dourada, raios fortes e partículas.' },
  { label: 'Platina', cat: 3, tip: 'Cristais de platina, névoa colorida, holográfico forte.' },
];
const STAR_COST = [10, 30, 80, 200];
const $ = (id) => document.getElementById(id);
const state = { ui: 0, ultPose: false, animate: true, size: 320, view: 'grade', open: -1 };
state.animate = !matchMedia('(prefers-reduced-motion: reduce)').matches;
$('animate').checked = state.animate;

/* ------------------------------------------------------------ utilidades */
function h(tag, cls, css, parent) {
  const e = document.createElement(tag);
  if (cls) e.className = cls;
  if (css) e.style.cssText = css;
  if (parent) parent.appendChild(e);
  return e;
}
const rc = (r) => `left:${r[0]}px;top:${r[1]}px;width:${r[2]}px;height:${r[3]}px;`;
const q = (v) => Math.round(Math.min(1, Math.max(0, v)) * 255);
const rgba = (c, a = 1, m = 1) => `rgba(${q(c[0] * m)},${q(c[1] * m)},${q(c[2] * m)},${a})`;
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
const smooth = (a, b, x) => { const t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * t);
const rainbow = (t) => [0, .33, .67].map((o) => 0.5 + 0.5 * Math.cos(6.28318 * (t + o)));
function seedOf(s) { let x = 2166136261; for (const ch of s) { x ^= ch.charCodeAt(0); x = Math.imul(x, 16777619); } return x >>> 0; }
function rng(seed) { let a = seed >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
const hash2 = (x, y) => { const s = Math.sin(x * 127.1 + y * 311.7) * 43758.5453; return s - Math.floor(s); };
function par(node, depth) {
  // left/top (e não transform) para o grupo não virar contexto de empilhamento: o brilho aditivo
  // das peças dentro dele continua somando com o que está atrás.
  node.style.left = `calc(var(--tx) * ${depth * PAR}px)`;
  node.style.top = `calc(var(--ty) * ${depth * PAR}px)`;
  return node;
}
function group(parent, depth) { return par(h('div', 'grp', '', parent), depth); }

/* ------------------------------------------------------------ filtros SVG */
const SVGNS = 'http://www.w3.org/2000/svg';
const defsEl = document.querySelector('#defs defs');
const filterCache = {};
function addFilter(key, build) {
  if (filterCache[key]) return filterCache[key];
  const id = 'f' + Object.keys(filterCache).length;
  const f = document.createElementNS(SVGNS, 'filter');
  f.setAttribute('id', id);
  f.setAttribute('color-interpolation-filters', 'sRGB');
  f.setAttribute('x', '0'); f.setAttribute('y', '0'); f.setAttribute('width', '1'); f.setAttribute('height', '1');
  build(f);
  defsEl.appendChild(f);
  return (filterCache[key] = `url(#${id})`);
}
function el(tag, attrs, parent) {
  const e = document.createElementNS(SVGNS, tag);
  for (const k in attrs) e.setAttribute(k, attrs[k]);
  if (parent) parent.appendChild(e);
  return e;
}
/* metal_tint.gdshader: luminância * metal * ganho + brilho nos claros. */
function metalFilter(metal, gain) {
  return addFilter(`m${metal}|${gain}`, (f) => {
    el('feColorMatrix', { type: 'matrix', values: '0.299 0.587 0.114 0 0 0.299 0.587 0.114 0 0 0.299 0.587 0.114 0 0 0 0 0 1 0' }, f);
    const t = el('feComponentTransfer', {}, f);
    ['R', 'G', 'B'].forEach((ch, i) => {
      const vals = [];
      for (let n = 0; n <= 32; n++) {
        const lum = n / 32;
        vals.push(clamp(metal[i] * gain * lum + 0.25 * smooth(0.68, 0.95, lum), 0, 1).toFixed(4));
      }
      el('feFunc' + ch, { type: 'table', tableValues: vals.join(' ') }, t);
    });
  });
}
/* modulate / self_modulate: multiplica cada canal. */
function modFilter(c) {
  return addFilter(`d${c}`, (f) => {
    el('feColorMatrix', { type: 'matrix', values: `${c[0]} 0 0 0 0 0 ${c[1]} 0 0 0 0 0 ${c[2]} 0 0 0 0 0 1 0` }, f);
  });
}

/* ------------------------------------------------------------ peças */
function sprite(parent, tex, rect, region) {
  const wrap = h('div', 'sp', rc(rect), parent);
  const img = document.createElement('img');
  img.draggable = false; img.alt = ''; img.src = tex.src;
  img.onerror = () => { img.style.visibility = 'hidden'; };
  let g;
  if (region) {
    const sx = rect[2] / region[2], sy = rect[3] / region[3];
    g = { ox: -region[0] * sx, oy: -region[1] * sy, tw: tex.w * sx, th: tex.h * sy };
    wrap.style.overflow = 'hidden';
  } else {
    g = { ox: 0, oy: 0, tw: rect[2], th: rect[3] };
  }
  img.style.cssText = `left:${g.ox}px;top:${g.oy}px;width:${g.tw}px;height:${g.th}px;`;
  wrap.appendChild(img);
  wrap._tex = tex; wrap._g = g;
  return wrap;
}
const maskOf = (sp) => {
  const m = `url("${sp._tex.src}")`;
  const s = `${sp._g.tw}px ${sp._g.th}px`, p = `${sp._g.ox}px ${sp._g.oy}px`;
  return `-webkit-mask-image:${m};mask-image:${m};-webkit-mask-size:${s};mask-size:${s};-webkit-mask-position:${p};mask-position:${p};-webkit-mask-repeat:no-repeat;mask-repeat:no-repeat;`;
};

/* Peça neutra tingida pelo metal da categoria (metal_tint.gdshader): iridescência e brilho em faixa. */
function metalPiece(parent, tex, rect, region, st, gain, shineOn = true) {
  const wrap = h('div', 'metal', rc(rect), parent);
  const sp = sprite(wrap, tex, [0, 0, rect[2], rect[3]], region);
  sp.style.filter = metalFilter(st.metal, gain);
  const w = rect[2], hh = rect[3];
  const band = (css, gx, gy, period, secs, extra) => {
    const ov = h('div', 'ov', maskOf(sp) + extra, wrap);
    const len = Math.hypot(gx, gy), ux = gx / len, uy = gy / len;
    const P = 1 / len;                       // período em px ao longo do gradiente
    const ang = Math.atan2(ux, -uy) * 180 / Math.PI;
    const inner = h('div', 'slide', `left:${-P}px;top:${-P}px;width:${w + 2 * P}px;height:${hh + 2 * P}px;background:${css(ang, P)};--vx:${ux * P}px;--vy:${uy * P}px;--dur:${secs}s;`, ov);
    return inner;
  };
  if (st.iridescence > 0) {
    band((ang, P) => {
      const stops = [];
      for (let i = 0; i <= 12; i++) stops.push(`${rgba(rainbow(i / 12))} ${(i / 12 * P).toFixed(1)}px`);
      return `repeating-linear-gradient(${ang}deg, ${stops.join(',')})`;
    }, 0.8 / w, 1.3 / hh, 1, 8.33, `mix-blend-mode:color;opacity:${(st.iridescence * 0.75).toFixed(2)};`);
  }
  if (st.shine > 0 && shineOn) {
    band((ang, P) => {
      const stops = [`rgba(255,255,255,0) 0px`];
      for (let i = 0; i <= 10; i++) {
        const b = i / 10, a = st.shine * smooth(0.10, 0.0, Math.abs(b - 0.5));
        stops.push(`rgba(255,255,255,${a.toFixed(3)}) ${(b * P).toFixed(1)}px`);
      }
      return `repeating-linear-gradient(${ang}deg, ${stops.join(',')})`;
    }, 0.7 / w, 0.49 / hh, 1, 4.55, 'mix-blend-mode:plus-lighter;');
  }
  return wrap;
}

/* ------------------------------------------------------------ partículas (CPUParticles2D) */
function particles(parent, area, amount, st, sizeK, rand) {
  const cols = st.particle_colors;
  if (!cols.length || amount < 1) return;
  const box = h('div', 'grp', '', parent);
  for (let i = 0; i < amount; i++) {
    const x = area[0] + rand() * area[2], y = area[1] + rand() * area[3];
    const spread = (rand() * 2 - 1) * 35 * Math.PI / 180, v = 8 + rand() * 22;
    const t = rand() * (cols.length - 1), i0 = Math.floor(t), i1 = Math.min(cols.length - 1, i0 + 1);
    const col = mix(cols[i0], cols[i1], t - i0);
    const s = (0.25 + rand() * 0.5) * sizeK;
    h('div', 'spark', `left:${x - 16}px;top:${y - 16}px;--c:${rgba(col)};--s:${s.toFixed(2)};--dx:${(Math.sin(spread) * v * 3.2).toFixed(1)}px;--dy:${(-Math.cos(spread) * v * 3.2).toFixed(1)}px;animation-delay:${(-rand() * 3.2).toFixed(2)}s;`, box);
  }
}
const dotCss = (c, a = 1) => `radial-gradient(circle closest-side, ${rgba(c, 0.95 * a)} 0%, ${rgba(c, 0.5 * a)} 45%, ${rgba(c, 0)} 100%)`;

/* ------------------------------------------------------------ cenário (scene_light.gdshader) */
function buildScenery(clip, g, st, ult) {
  const geom = g.geom, win = geom.window, tex = g.layers.cenario;
  const k = Math.max(win[2] / tex.w, win[3] / tex.h) * geom.scenery_zoom;
  const dw = tex.w * k, dh = tex.h * k;
  const at = [win[0] + win[2] / 2 - dw * geom.scenery_anchor[0], win[1] + win[3] / 2 - dh * geom.scenery_anchor[1]];
  const grp = group(clip, -0.55);
  const wrap = h('div', 'abs', rc([at[0], at[1], dw, dh]), grp);
  const sp = sprite(wrap, tex, [0, 0, dw, dh]);
  const M = Math.max(...st.tint_top, ...st.tint_bottom);
  sp.style.filter = `saturate(${st.saturation}) brightness(${(st.brightness * M).toFixed(3)})`;
  const stops = [];
  for (let i = 0; i <= 10; i++) {
    const y = i / 10, s = smooth(0.2, 0.85, y);
    stops.push(`${rgba(mix(st.tint_top, st.tint_bottom, s), 1, 1 / M)} ${i * 10}%`);
  }
  h('div', 'abs', `left:0;top:0;width:100%;height:100%;mix-blend-mode:multiply;background:linear-gradient(to bottom,${stops.join(',')});`, wrap);
  if (st.fog > 0) {                            // névoa que anda
    const fc = st.fog_color, fb = [fc[2], fc[0], fc[1]];
    const cs = [];
    for (let i = 0; i <= 8; i++) cs.push(rgba(mix(fc, fb, 0.5 + 0.5 * Math.sin(i / 8 * Math.PI * 2))) + ` ${(i / 8 * 100).toFixed(0)}%`);
    const ms = [];
    for (let i = 0; i <= 8; i++) ms.push(`rgba(0,0,0,${smooth(0.35, 0.75, i / 8).toFixed(3)}) ${i * 12.5}%`);
    const fw = dw * 1.571;
    const mk = `linear-gradient(to bottom,${ms.join(',')})`;
    h('div', 'abs fog', `left:0;top:0;width:100%;height:100%;background-image:linear-gradient(90deg,${cs.join(',')});background-size:${fw}px 100%;--fw:${fw}px;--fo:${Math.min(0.85, st.fog).toFixed(2)};-webkit-mask-image:${mk};mask-image:${mk};`, wrap);
  }
  if (st.stars_sky > 0) {                      // estrelas do céu da Ultimate
    const svg = el('svg', { viewBox: '0 0 46 80', preserveAspectRatio: 'none', width: dw, height: dh }, null);
    svg.style.cssText = 'position:absolute;left:0;top:0;overflow:visible;';
    const gr = el('radialGradient', { id: 'stg' + g.id }, el('defs', {}, svg));
    el('stop', { offset: '0', 'stop-color': '#fff', 'stop-opacity': '1' }, gr);
    el('stop', { offset: '1', 'stop-color': '#fff', 'stop-opacity': '0' }, gr);
    const groups = [0, 1, 2].map((i) => { const gg = el('g', { class: 'tw', style: `animation-delay:${-i * 1.05}s` }, svg); return gg; });
    for (let j = 0; j < 80; j++) for (let i = 0; i < 46; i++) {
      if (hash2(i, j) < 0.93) continue;
      const fade = 1 - smooth(0.45, 0.65, (j + 0.5) / 80);
      if (fade <= 0) continue;
      el('circle', { cx: i + 0.5, cy: j + 0.5, r: 0.5, fill: `url(#stg${g.id})`, opacity: fade.toFixed(2) }, groups[Math.floor(hash2(i + 7, j + 7) * 3)]);
    }
    wrap.appendChild(svg);
  }
  return { wrap, drawn: [at[0], at[1], dw, dh] };
}

/* Raios de luz (rays.gdshader): dois feixes angulares girando devagar, com queda radial. */
function buildRays(clip, st, win) {
  const r = [win[0] - 8, win[1] - 8, win[2] + 16, win[3] + 16];
  const W = r[2], H = r[3];
  const fadeStops = [];
  for (let i = 0; i <= 10; i++) { const f = i / 10; fadeStops.push(`rgba(0,0,0,${(1 - smooth(0.1, 1.15, f * 1.15)).toFixed(3)}) ${(f * 100).toFixed(0)}%`); }
  const mk = `radial-gradient(ellipse ${1.15 * W}px ${1.15 * H}px at 72% -15%, ${fadeStops.join(',')})`;
  const box = h('div', 'abs blend', rc(r) + `-webkit-mask-image:${mk};mask-image:${mk};`, clip);
  const layer = (freq, power, weight, dir, secs) => {
    const stops = [];
    for (let d = 0; d <= 360; d += 2) {
      const th = d * Math.PI / 180;
      const a = Math.atan2(Math.sin(th) / W, -Math.cos(th) / H);
      const beam = Math.pow(0.5 + 0.5 * Math.sin(a * freq), power) * weight;
      stops.push(`${rgba(st.ray_color, clamp(beam * st.rays, 0, 1).toFixed(3))} ${d}deg`);
    }
    h('div', 'abs', `left:0;top:0;width:100%;height:100%;transform-origin:72% -15%;background:conic-gradient(from 0deg at 72% -15%,${stops.join(',')});animation:spin ${secs}s linear infinite ${dir};`, box);
  };
  layer(17, 3, 0.7, '', 237);
  layer(29, 5, 0.5, 'reverse', 262);
}

/* Aura da Ultimate (aura.gdshader): raios coloridos girando atrás da carta. */
function buildAura(world) {
  const area = [CW / 2 - 450, CH / 2 - 520, 900, 1040];
  const grp = par(h('div', 'grp', '', world), -1.2);
  const fadeStops = [];
  for (let i = 0; i <= 10; i++) { const r = i / 10; fadeStops.push(`rgba(0,0,0,${smooth(1.0, 0.35, r).toFixed(3)}) ${(r * 100).toFixed(0)}%`); }
  const mk = `radial-gradient(ellipse closest-side, ${fadeStops.join(',')})`;
  const box = h('div', 'abs blend', rc(area) + `-webkit-mask-image:${mk};mask-image:${mk};`, grp);
  const layer = (n, power, weight, secs, dir) => {
    const stops = [];
    for (let d = 0; d <= 360; d += 3) {
      const a = d * Math.PI / 180;
      const v = Math.pow(0.5 + 0.5 * Math.sin(a * n), power) * weight + (n === 12 ? 0.2 : 0);
      const col = mix([1, 0.82, 0.4], rainbow(d / 360), 0.65);
      stops.push(`${rgba(col, clamp(v, 0, 1).toFixed(3))} ${d}deg`);
    }
    h('div', 'abs', `left:0;top:0;width:100%;height:100%;background:conic-gradient(${stops.join(',')});animation:spin ${secs}s linear infinite ${dir};`, box);
  };
  layer(12, 3, 0.65, 84, 'reverse');
  layer(5, 2, 0.3, 52, '');
}

/* ------------------------------------------------------------ face (textos desenhados pelo Godot) */
const fctx = document.createElement('canvas').getContext('2d');
function fontMetrics(size) {
  fctx.font = `800 ${size}px Baloo2Card, 'Baloo 2', sans-serif`;
  const m = fctx.measureText('Hgé');
  return { asc: m.fontBoundingBoxAscent || size * 1.0, desc: m.fontBoundingBoxDescent || size * 0.4 };
}
function textWidth(text, size) { fctx.font = `800 ${size}px Baloo2Card, 'Baloo 2', sans-serif`; return fctx.measureText(text).width; }
function baseY(cy, size) { const m = fontMetrics(size); return cy + (m.asc - m.desc) * 0.5; }
const INK = 'rgb(69,38,18)', INK_SOFT = 'rgb(120,79,43)', CREAM = 'rgb(255,242,204)', OUTLINE = 'rgb(51,26,10)', SEPIA = '#3A2A20';

function starPath(cx, cy, r, lit) {
  const pts = [];
  for (let i = 0; i < 10; i++) {
    const rr = i % 2 === 0 ? r : r * 0.48, an = -Math.PI / 2 + i * Math.PI / 5;
    pts.push([cx + Math.cos(an) * rr, cy + Math.sin(an) * rr]);
  }
  const f = (p) => p.map((v) => v.toFixed(1)).join(',');
  const shadow = pts.map((p) => [cx + (p[0] - cx) * 1.22, cy + (p[1] - cy) * 1.22 + 1.5]);
  let s = `<polygon points="${shadow.map(f).join(' ')}" fill="${OUTLINE}"/>`;
  const light = lit ? [255, 237, 128] : [143, 125, 107], dark = lit ? [237, 148, 20] : [92, 77, 66];
  for (let i = 0; i < 10; i++) {
    let c = i % 2 === 0 ? light : dark;
    if (i >= 3 && i <= 6) c = c.map((v) => Math.round(v * 0.88));
    s += `<polygon points="${f([cx, cy])} ${f(pts[i])} ${f(pts[(i + 1) % 10])}" fill="rgb(${c})"/>`;
  }
  s += `<polygon points="${pts.map(f).join(' ')}" fill="none" stroke="rgba(255,247,191,${lit ? 0.9 : 0.25})" stroke-width="1"/>`;
  if (lit) s += `<circle cx="${(cx - r * 0.18).toFixed(1)}" cy="${(cy - r * 0.25).toFixed(1)}" r="${(r * 0.11).toFixed(1)}" fill="#fff"/>`;
  return s;
}
function faceSvg(g, cat, st) {
  const stars = cat + 1;
  const need = stars >= 5 ? 0 : STAR_COST[stars - 1];
  const have = need > 0 ? Math.round(need * 0.4) : 25;
  const progress = need > 0 ? have / need : 1;
  const accent = rgba(st.gem_lit ? st.gem : st.metal);
  const name = g.name;
  let size = 38;
  while (size > 20 && textWidth(name, size) > 270) size -= 2;
  const nm = fontMetrics(size), by = baseY(523, size);
  const row = (label, value, y) =>
    `<text x="197" y="${y + 8}" font-size="22" fill="${INK_SOFT}">${label}</text>` +
    (value !== '' ? `<text x="445" y="${y + 9}" font-size="25" fill="${INK}" text-anchor="end">${value}</text>` : '') +
    `<line x1="197" y1="${y + 16}" x2="445" y2="${y + 16}" stroke="${INK_SOFT}" stroke-opacity=".25"/>`;
  const outlined = (text, cx, cy, sz, color, ol) =>
    `<text x="${cx}" y="${baseY(cy, sz)}" font-size="${sz}" text-anchor="middle" stroke="${OUTLINE}" stroke-width="${ol * 2}" fill="${color}">${text}</text>`;
  let s = `<defs><linearGradient id="gn${g.id}${cat}" gradientUnits="userSpaceOnUse" x1="0" y1="${by - nm.asc}" x2="0" y2="${by - nm.asc + nm.asc + nm.desc}">` +
    `<stop offset="0" stop-color="#FFF3C4"/><stop offset=".5" stop-color="#E8B64A"/><stop offset="1" stop-color="#C98A4B"/></linearGradient></defs>`;
  s += `<text x="322" y="${by + 4}" font-size="${size}" text-anchor="middle" stroke="rgba(58,42,32,.55)" stroke-width="16" fill="rgba(58,42,32,.55)">${name}</text>`;
  s += `<text x="322" y="${by}" font-size="${size}" text-anchor="middle" stroke="${SEPIA}" stroke-width="16" fill="url(#gn${g.id}${cat})">${name}</text>`;
  s += `<text x="321" y="${baseY(613, 17)}" font-size="17" text-anchor="middle" fill="${INK_SOFT}">${D.style_names[cat].toUpperCase()}</text>`;
  s += row('Poder', '1', 640) + row('Alcance', '', 671) + row('Fragmentos', need > 0 ? `${have}/${need}` : `${have}`, 702);
  const bar = [205, 729, 232, 10], pill = (r, col) => `<rect x="${r[0]}" y="${r[1]}" width="${r[2]}" height="${r[3]}" rx="${r[3] / 2}" fill="${col}"/>`;
  s += pill([bar[0] - 2, bar[1] - 2, bar[2] + 4, bar[3] + 4], INK) + pill(bar, 'rgb(204,173,122)');
  if (progress > 0) s += pill([bar[0], bar[1], Math.max(10, bar[2] * progress), bar[3]], accent);
  for (let i = 0; i < 5; i++) {
    const o = i - 2;
    s += starPath(321 + o * 38, 584 + Math.abs(o) * -1.5, i === 2 ? 19 : 17, i < stars);
  }
  const wood = D.sheets.wood, lv = [183, 455], reg = [46, 227, 217, 220], box = [lv[0] - 39, lv[1] - 39.5, 78, 79];
  s += `<circle cx="${lv[0]}" cy="${lv[1] + 4}" r="39" fill="rgba(0,0,0,.35)"/>`;
  s += `<svg x="${box[0]}" y="${box[1]}" width="${box[2]}" height="${box[3]}" viewBox="${reg.join(' ')}" preserveAspectRatio="none" overflow="hidden">` +
    `<image href="${wood.src}" x="0" y="0" width="${wood.w}" height="${wood.h}"/></svg>`;
  s += `<circle cx="${lv[0]}" cy="${lv[1]}" r="39" fill="none" stroke="${accent}" stroke-width="3"/>`;
  s += outlined('NÍVEL', lv[0], lv[1] - 15, 13, CREAM, 5) + outlined('1', lv[0], lv[1] + 11, 33, CREAM, 8);
  return `<svg class="face" xmlns="${SVGNS}" viewBox="0 0 640 864">${s}</svg>`;
}

/* ------------------------------------------------------------ montagem da carta */
function poseRect(g, poseKey, ult) {
  const geom = g.geom, win = geom.window, used = g.pose_used[poseKey];
  if (!used) return null;
  // mesma regra de guardian_card_guardians.gd::pose_fit
  const ratio = (ult && geom.pose_box_ultimate) || geom.pose_box;
  const margin = (ult ? geom.pose_margin_ultimate : null) ?? geom.pose_margin;
  const box = [win[2] * ratio[0], win[3] * ratio[1]];
  const k = Math.min(box[0] / used[2], box[1] / used[3]);
  const dw = used[2] * k, dh = used[3] * k;
  const bottom = win[1] + win[3] - win[3] * margin;
  const floor = win[1] + win[3] - win[3] * geom.pose_margin;  // sombra: linha dos pés da comum
  return { rect: [win[0] + win[2] / 2 - dw / 2, bottom - dh, dw, dh], used, floor };
}

function buildCard(g, cat, poseKey, opt = {}) {
  const st = D.styles[cat], ult = cat === 4, geom = g.geom, L = g.layers, win = geom.window;
  const rand = rng(seedOf(g.id + cat));
  const live = opt.live !== false, pscale = opt.lite ? 0.34 : 1;
  const box = h('div', 'cardbox');
  const scale = h('div', 'scale', '', box);
  const world = h('div', 'world', '', scale);
  if (ult) buildAura(world);
  const persp = h('div', 'persp', '', world);
  const stage = h('div', 'stage', '', persp);

  if (ult && L.ornamento_epico) {              // ornamento épico, atrás da carta
    const og = group(stage, -0.7);
    const ow = CW * 1.08, oh = CH * 1.08;
    const rect = geom.epic_rect || [(CW - ow) / 2, (CH - oh) / 2 - 22, ow, oh];
    sprite(og, L.ornamento_epico, rect);
    const glow = sprite(og, L.ornamento_epico, rect);
    glow.classList.add('blend', 'glow');
    glow.style.cssText += `filter:${modFilter([1, 0.85, 0.55])};--ba:0.35;`;
  }

  const card = h('div', 'grp', '', stage);
  // fundo escuro atrás da moldura
  const bk = geom.backing, bm = st.metal;
  const bg = mix([0.13, 0.08, 0.06], bm, 0.16);
  h('div', 'abs', rc(bk) + `background:${rgba(bg)};border-radius:26px;box-shadow:0 10px 22px rgba(0,0,0,.5);`, card);
  // borda de metal comum (todas as cartas; ver COMMON_BORDER em guardian_card_guardians.gd)
  if (geom.border && geom.border[2] > 0) {
    const fr = geom.border, used = C.BORDER_USED;
    const kx = fr[2] / used[2], ky = fr[3] / used[3];
    metalPiece(card, D.sheets.border, [fr[0] - used[0] * kx, fr[1] - used[1] * ky, CW * kx, CH * ky], null, st, 1.55);
  }
  // janela recortada pela máscara da moldura
  const clip = h('div', 'clip', '', card);
  clip.style.clipPath = `path('${g.window_path}')`;
  buildScenery(clip, g, st, ult);
  if (st.rays > 0) buildRays(clip, st, win);
  if (st.particles > 0) particles(group(clip, 0), win, Math.round(st.particles / 2 * pscale), st, 0.7, rand);
  const pr = poseRect(g, poseKey, ult);
  if (pr) {
    const pg = group(clip, 0.28), tex = L[poseKey];
    const dw = pr.rect[2];
    h('div', 'abs', `left:${pr.rect[0] + pr.rect[2] / 2 - dw * 0.48}px;top:${pr.floor - 17}px;width:${dw * 0.96}px;height:30px;background:radial-gradient(closest-side, rgba(13,10,0,.57), rgba(13,10,0,.28) 45%, rgba(13,10,0,0));`, pg);
    if (ult) h('div', 'abs blend glow', `left:${pr.rect[0] - 34}px;top:${pr.rect[1] - 34}px;width:${pr.rect[2] + 68}px;height:${pr.rect[3] + 68}px;background:${dotCss([1, 0.8, 0.45])};`, pg);
    const ps = sprite(pg, tex, pr.rect, pr.used);
    const pt = st.pose_tint;
    if (pt.some((v) => Math.abs(v - 1) > 0.001)) ps.style.filter = modFilter(pt);
  }
  if (L.primeiro_plano) {
    const reg = geom.front_region, w = win[2] * geom.front_width;
    const dh = w * reg[3] / reg[2];
    const fp = sprite(group(clip, 0.65), L.primeiro_plano, [win[0] + win[2] / 2 - w / 2, win[1] + win[3] - dh * geom.front_inside, w, dh], reg);
    fp.style.filter = modFilter(mix([1, 1, 1], st.tint_bottom, 0.65));
  }
  if (pr && g.provisional.includes(poseKey)) {
    h('div', 'ribbon', `left:${win[0] + win[2] * 0.08}px;top:${win[1] + win[3] * 0.18}px;width:${win[2] * 0.84}px;`, clip).textContent = 'PROVISÓRIA';
  }
  // asas (Ouro em diante, só quem tem)
  if (geom.wings && cat >= 2) {
    metalPiece(card, D.sheets.metal, [152, 4, 142, 168], C.WING_LEFT, st, 1.4);
    metalPiece(card, D.sheets.metal, [348, 4, 142, 170], C.WING_RIGHT, st, 1.4);
  }
  // moldura e camadas cumulativas
  const full = [0, 0, CW, CH];
  const fsp = sprite(card, L.moldura, full);
  if (st.holo > 0) buildHolo(card, fsp, st);
  if (cat >= 2 && L.ouro_flora) {
    const fl = sprite(card, L.ouro_flora, full);
    if (geom.flora_clear) {
      const c = geom.flora_clear, f = 22;
      const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 864"><filter id="b" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="${f / 4}"/></filter><rect width="640" height="864" fill="#fff"/><rect x="${c[0] - f / 2}" y="${c[1] - f / 2}" width="${c[2] + f}" height="${c[3] + f}" fill="#000" filter="url(#b)"/></svg>`;
      const m = `url("data:image/svg+xml;utf8,${encodeURIComponent(svg)}")`;
      fl.style.cssText += `-webkit-mask-image:${m};mask-image:${m};-webkit-mask-mode:luminance;mask-mode:luminance;-webkit-mask-size:640px 864px;mask-size:640px 864px;`;
    }
  }
  if (cat >= 3 && L.platina_cristais) buildPieces(card, L.platina_cristais, geom.platinum);
  if (cat >= 1 && L.prata_motivo) buildPieces(card, L.prata_motivo, geom.silver);
  // gemas laterais e medalhões
  const metal = D.sheets.metal;
  if (geom.side_gems) {
    for (const x of [158, 483]) {
      if (st.gem_lit) h('div', 'abs blend glow', `left:${x - 36}px;top:${362 - 42}px;width:72px;height:84px;background:${dotCss(st.gem)};`, card);
      const gm = [x - 15, 362 - 22, 30, 44];
      metalPiece(card, metal, gm, C.GEM, { metal: st.gem, iridescence: 0, shine: st.gem_lit ? 0.5 : 0 }, st.gem_lit ? 1.45 : 0.9);
    }
  }
  if (geom.corner_medals && (cat === 1 || cat === 2)) {
    for (const x of [142, 498]) metalPiece(card, metal, [x - 27, 757, 54, 55], C.MEDAL, st, 1.4);
  }
  if (ult && geom.halo) {                      // auréola sobre o brasão
    const svg = el('svg', { viewBox: '0 0 640 864', width: 640, height: 864 }, null);
    svg.style.cssText = 'position:absolute;left:0;top:0;overflow:visible;pointer-events:none;';
    for (const [w, c] of [[18, 'rgba(255,184,64,.30)'], [8, 'rgba(255,217,102,.75)'], [3, 'rgb(255,250,217)']])
      el('ellipse', { cx: 321, cy: 30, rx: 74, ry: 17, fill: 'none', stroke: c, 'stroke-width': w }, svg);
    card.appendChild(svg);
  }
  // partículas na frente (atrás do texto)
  if (st.particles > 0) {
    const area = ult ? [30, 60, 580, 780] : [90, 100, 460, 700];
    particles(group(stage, 1.1), area, Math.round(st.particles * pscale), st, 1.0, rand);
  }
  stage.insertAdjacentHTML('beforeend', faceSvg(g, cat, st));
  box.classList.toggle('live', live);
  return box;
}

function buildPieces(card, tex, pieces) {
  const grp = h('div', 'grp', '', card);
  for (const p of pieces) {
    const region = p.region || [0, 0, CW, CH];
    const off = p.offset || [0, 0];
    const at = p.at || [region[0] + off[0], region[1] + off[1]];
    const size = p.size || [region[2], region[3]];
    const sp = sprite(grp, tex, [at[0], at[1], size[0], size[1]], region);
    if (p.round) sp.style.borderRadius = '50%';
  }
}

/* Brilho holográfico (holo.gdshader): faixas diagonais com cor, deslizando e seguindo a inclinação. */
function buildHolo(card, fsp, st) {
  const ux = 0.8975, uy = 0.4413, P = 363;     // direção e período das faixas (UV 0.9 x 0.6 em 640x864)
  const stops = [];
  const warm = [1, 0.96, 0.85];
  for (let i = 0; i <= 24; i++) {
    const x = i / 24 * Math.PI * 2, band = Math.pow(0.5 + 0.5 * Math.sin(x), 6);
    const hue = mix(warm, rainbow(i / 24), st.holo_colorful);
    stops.push(`${rgba(hue, (band * st.holo).toFixed(3))} ${(i / 24 * P).toFixed(1)}px`);
  }
  const outer = h('div', 'abs blend', `left:0;top:0;width:640px;height:864px;${maskOf(fsp)}`, card);
  const tilt = h('div', 'abs', `left:0;top:0;width:100%;height:100%;transform:translate(calc((var(--tx) * 222.6 + var(--ty) * 127) * ${ux}px),calc((var(--tx) * 222.6 + var(--ty) * 127) * ${uy}px));`, outer);
  h('div', 'abs slide', `left:-800px;top:-800px;width:2240px;height:2464px;background:repeating-linear-gradient(116.2deg,${stops.join(',')});--vx:${P * ux}px;--vy:${P * uy}px;--dur:3.56s;`, tilt);
}

/* ------------------------------------------------------------ inclinação (guardian_card.gd::_process) */
const live = new Set();
let rafId = 0, lastT = 0;
function fit(box, width) {
  const k = width / BLEED[2];
  box.style.width = width + 'px'; box.style.height = (BLEED[3] * k) + 'px';
  box.firstChild.style.transform = `scale(${k})`;
  box._k = k;
}
function setTilt(inst) {
  inst.box.style.setProperty('--tx', inst.tilt[0].toFixed(4));
  inst.box.style.setProperty('--ty', inst.tilt[1].toFixed(4));
}
function pointerTarget(inst, e) {
  const r = inst.box.getBoundingClientRect(), k = inst.box._k;
  const cx = r.left + (130 + CW / 2) * k, cy = r.top + (90 + CH / 2) * k;
  inst.target = [clamp((e.clientX - cx) / (CW / 2 * k), -1, 1), clamp((e.clientY - cy) / (CH / 2 * k), -1, 1)];
  inst.idle = 0;
  wake();
}
function register(box, opts) {
  const inst = { box, tilt: [0, 0], target: [0, 0], idle: 99, sway: !!opts.sway, t: 0 };
  box._inst = inst;
  if (opts.hover) {
    box.addEventListener('pointermove', (e) => { if (e.pointerType === 'mouse') pointerTarget(inst, e); });
    box.addEventListener('pointerleave', () => { inst.target = [0, 0]; wake(); });
  }
  live.add(inst);
  return inst;
}
function wake() { if (!rafId) { lastT = performance.now(); rafId = requestAnimationFrame(tick); } }
function tick(now) {
  const dt = Math.min(0.05, (now - lastT) / 1000); lastT = now;
  let busy = false;
  for (const inst of live) {
    if (!inst.box.isConnected) { live.delete(inst); continue; }
    let tg = inst.target;
    if (inst.sway) {
      inst.t += dt; inst.idle += dt;
      if (state.animate && inst.idle >= 2.5) tg = [Math.sin(inst.t * 0.9) * 0.55, Math.sin(inst.t * 0.6) * 0.3];
      busy = true;
    }
    const f = Math.min(1, dt * 6);
    const nx = inst.tilt[0] + (tg[0] - inst.tilt[0]) * f, ny = inst.tilt[1] + (tg[1] - inst.tilt[1]) * f;
    if (Math.abs(nx - inst.tilt[0]) > 1e-4 || Math.abs(ny - inst.tilt[1]) > 1e-4) {
      inst.tilt = [nx, ny]; setTilt(inst); busy = true;
    }
  }
  rafId = busy ? requestAnimationFrame(tick) : 0;
}

/* ------------------------------------------------------------ página */
const G = D.guardians;
const poseKey = () => (state.ultPose ? 'pose_ultimate' : 'pose_carta');
const curCat = () => STYLE_UI[state.ui].cat;
const io = new IntersectionObserver((entries) => {
  for (const e of entries) e.target.classList.toggle('live', e.isIntersecting);
}, { rootMargin: '300px' });

function chipsOf(g) {
  const wrap = h('div', 'chips');
  h('span', 'chip', '', wrap).textContent = `${g.pieces}/9 peças`;
  if (g.notes.length) { const c = h('span', 'chip warn', '', wrap); c.textContent = 'fallback'; c.title = g.notes.join('\n'); }
  if (g.provisional.includes(poseKey())) h('span', 'chip warn', '', wrap).textContent = 'pose provisória';
  return wrap;
}
function cellFor(i, cat, label, compare) {
  const g = G[i];
  const cell = h('div', compare ? 'one' : 'cell');
  cell.tabIndex = 0;
  const box = buildCard(g, cat, poseKey(), { lite: true, live: false });
  const w = compare ? Math.max(170, state.size * 0.72) : state.size;
  fit(box, w);
  box.style.margin = `0 ${-(w * 0.07)}px`;
  cell.appendChild(box);
  if (!compare) {
    register(box, { hover: true });
    const cap = h('div', 'cap', `margin-top:${-(60 * box._k)}px`, cell);
    h('b', '', '', cap).textContent = g.name;
    cap.appendChild(chipsOf(g));
  } else {
    register(box, { hover: true });
    h('i', '', `margin-top:${-(70 * box._k)}px`, cell).textContent = label;
  }
  io.observe(box);
  cell.addEventListener('click', () => openModal(i, compare ? STYLE_UI.findIndex((s) => s.cat === cat) : -1));
  cell.addEventListener('keydown', (e) => { if (e.key === 'Enter') cell.click(); });
  return cell;
}
function renderGrid() {
  const grid = $('grid');
  document.documentElement.style.setProperty('--cell', Math.round(state.size * 0.86) + 'px');
  io.disconnect();
  for (const inst of [...live]) if (!inst.sway) live.delete(inst);
  grid.replaceChildren();
  grid.classList.toggle('compare', state.view === 'comparar');
  if (state.view === 'grade') {
    for (let i = 0; i < G.length; i++) grid.appendChild(cellFor(i, curCat(), '', false));
  } else {
    for (let i = 0; i < G.length; i++) {
      const row = h('section', 'rowc', '', grid);
      const t = h('h2', '', '', row); t.textContent = G[i].name;
      t.appendChild(chipsOf(G[i]));
      const strip = h('div', 'strip', '', row);
      for (const s of STYLE_UI) strip.appendChild(cellFor(i, s.cat, s.label, true));
    }
  }
  $('legend').textContent = legendText();
  $('meta').textContent = `${G.length} guardiões · gerado em ${D.generated}`;
}
function legendText() {
  return 'Estilos seguem as categorias do jogo (Base = Bronze, Prata, Ouro, Platina) e cada uma inclui as peças das anteriores; ' +
    '"Épico" é a categoria Ultimate (ornamento épico, aura, auréola, noite). "Ultimate" no botão de pose troca só a imagem do personagem ' +
    '(pose_ultimate); ao escolher Épico ela entra sozinha, como no jogo. O mini-alcance do painel não é desenhado aqui (vem das regras). ' +
    'Passe o mouse sobre uma carta para inclinar; clique para abrir grande.';
}

function segButtons(host, items, current, onPick, tipFn) {
  host.replaceChildren();
  items.forEach((it, i) => {
    const b = h('button', i === current ? 'on' : '', '', host);
    b.textContent = it; b.type = 'button';
    if (tipFn) b.title = tipFn(i);
    b.addEventListener('click', () => onPick(i));
  });
}
function renderControls() {
  const styleItems = STYLE_UI.map((s) => s.label);
  const poseItems = ['Pose', 'Ultimate'];
  for (const [sh, ph] of [['styleBtns', 'poseBtns'], ['mStyleBtns', 'mPoseBtns']]) {
    segButtons($(sh), styleItems, state.ui, pickStyle, (i) => STYLE_UI[i].tip);
    segButtons($(ph), poseItems, state.ultPose ? 1 : 0, pickPose, (i) => (i ? 'Imagem pose_ultimate do personagem' : 'Imagem pose_carta do personagem'));
  }
  segButtons($('viewBtns'), ['Grade', 'Comparar estilos'], state.view === 'grade' ? 0 : 1, (i) => { state.view = i ? 'comparar' : 'grade'; renderControls(); renderGrid(); },
    (i) => (i ? 'Uma linha por guardião, com os 5 estilos lado a lado' : 'Todos os guardiões no estilo escolhido'));
}
function pickStyle(i) {
  const before = curCat();
  state.ui = i;
  // Como no jogo: a categoria Ultimate usa a pose da Ultimate; ao sair dela, volta a pose normal.
  if (STYLE_UI[i].cat === 4) state.ultPose = true;
  else if (before === 4) state.ultPose = false;
  refresh();
}
function pickStyleQuiet(i) {
  const before = curCat();
  state.ui = i;
  if (STYLE_UI[i].cat === 4) state.ultPose = true;
  else if (before === 4) state.ultPose = false;
  renderControls();
  renderGrid();
}
function pickPose(i) { state.ultPose = i === 1; refresh(); }
function refresh() {
  renderControls();
  renderGrid();
  if (state.open >= 0) renderModal();
}

/* ------------------------------------------------------------ carta grande */
function modalSize() {
  const bar = document.querySelector('.modal-bar').offsetHeight + $('mHint').offsetHeight + 12;
  const availH = innerHeight - bar, availW = innerWidth;
  return Math.max(260, Math.min(availW, availH * BLEED[2] / BLEED[3]));
}
function renderModal() {
  const g = G[state.open], cat = curCat();
  $('mName').textContent = g.name;
  const st = $('mStage');
  st.replaceChildren();
  const box = buildCard(g, cat, poseKey(), { lite: false, live: true });
  fit(box, modalSize());
  st.appendChild(box);
  const inst = register(box, { sway: true });
  st.onpointermove = (e) => pointerTarget(inst, e);
  st.onpointerdown = (e) => { st.setPointerCapture?.(e.pointerId); pointerTarget(inst, e); };
  st.onpointerleave = () => { inst.idle = 99; };
  wake();
}
function openModal(i, uiIndex) {
  state.open = i;
  if (uiIndex >= 0 && uiIndex !== state.ui) pickStyleQuiet(uiIndex);
  $('modal').hidden = false;
  document.body.style.overflow = 'hidden';
  renderModal();
}
function closeModal() {
  state.open = -1;
  $('modal').hidden = true;
  $('mStage').replaceChildren();
  document.body.style.overflow = '';
}
function stepModal(d) { state.open = (state.open + d + G.length) % G.length; renderModal(); }
$('mClose').onclick = closeModal;
$('mPrev').onclick = () => stepModal(-1);
$('mNext').onclick = () => stepModal(1);
$('modal').addEventListener('click', (e) => { if (e.target.id === 'modal' || e.target.id === 'mStage') closeModal(); });
addEventListener('keydown', (e) => {
  if ($('modal').hidden) return;
  if (e.key === 'Escape') closeModal();
  else if (e.key === 'ArrowLeft') stepModal(-1);
  else if (e.key === 'ArrowRight') stepModal(1);
});
addEventListener('resize', () => { if (state.open >= 0) renderModal(); });

$('size').addEventListener('input', (e) => { state.size = +e.target.value; renderGrid(); });
$('animate').addEventListener('change', (e) => { state.animate = e.target.checked; document.body.classList.toggle('still', !state.animate); });
document.body.classList.toggle('still', !state.animate);

/* Começa depois que a fonte do jogo carregou (as larguras do nome dependem dela). */
/* Atalhos por endereço (#e=2&p=1&v=comparar&a=3&t=400): estilo, pose, visão, carta aberta e tamanho. */
function readHash() {
  const q = new URLSearchParams(location.hash.slice(1));
  if (q.has('e')) state.ui = clamp(+q.get('e') | 0, 0, STYLE_UI.length - 1);
  if (q.has('p')) state.ultPose = q.get('p') === '1';
  else if (curCat() === 4) state.ultPose = true;
  if (q.get('v') === 'comparar') state.view = 'comparar';
  if (q.has('t')) { state.size = clamp(+q.get('t') | 0, 200, 480); $('size').value = state.size; }
  return q.has('a') ? clamp(+q.get('a') | 0, 0, G.length - 1) : -1;
}
const start = () => {
  const open = readHash();
  renderControls(); renderGrid();
  if (open >= 0) openModal(open, -1);
};
Promise.race([
  document.fonts.load("800 38px Baloo2Card", 'Aáéíóúãõç'),
  new Promise((r) => setTimeout(r, 1500)),
]).then(start, start);
