// Minimalist Editorial Vector Animation Primitives (zero external dependencies)
// Motion is a pure function of global time `T` (in seconds).

const I = '#142638'; // Deep navy ink / outline
const R = '#C64B3B'; // Muted alert red
const G = '#43866B'; // Verified / positive green
const Y = '#DCA839'; // Warm mustard highlight
const W = '#FFFBF0'; // Warm off-white
const C = '#F2E8D5'; // Editorial cream paper
const B = '#1E548C'; // Info / institution blue
const S = '#EBAC79'; // Default warm skin tone
const L = '#B6C8C3'; // Muted slate line

const many = (n, f) => Array.from({ length: n }, (_, i) => f(i)).join('');
const clamp = x => Math.min(1, Math.max(x, 0));
const ease = x => 1 - (1 - clamp(x)) ** 3;

let T = 0;
const E = (at, d = 0.46) => ease((T - at) / d);
const lin = (at, d = 0.5) => clamp((T - at) / d);

const A = (x, y, s, body, rot = 0, op = 1) =>
  op <= 0
    ? ''
    : `<g opacity="${op}" transform="translate(${x} ${y}) rotate(${rot}) scale(${s})">${body}</g>`;

const pop = (at, x, y, body, d = 0.38) =>
  A(x, y + 28 * (1 - E(at, d)), 0.89 + 0.11 * E(at, d), body, 0, E(at, d));

const box = (x, y, w, h, fill = W, r = 26, sw = 7, ink = I) =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill}" stroke="${ink}" stroke-width="${sw}"/>`;

const dot = (x, y, r, fill = I, sw = 0, ink = I) =>
  `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" stroke-width="${sw}" stroke="${ink}"/>`;

const path = (d, fill = 'none', sw = 8, strokeCol = I, extra = '') =>
  `<path d="${d}" fill="${fill}" stroke-width="${sw}" stroke="${strokeCol}" ${extra}/>`;

const stroke = (d, at, dur = 0.5, col = R, w = 10) =>
  path(d, 'none', w, col, `pathLength="100" stroke-dasharray="100" stroke-dashoffset="${100 * (1 - E(at, dur))}"`);

const txt = (x, y, str, size = 60, fill = I, anchor = 'middle') =>
  `<text x="${x}" y="${y}" fill="${fill}" stroke="none" font-size="${size}" text-anchor="${anchor}">${str}</text>`;

const bgPaper = (fill = C) =>
  `<rect x="0" y="0" width="1080" height="1920" fill="${fill}"/>`;

const bgDark = (fill = '#16283B') =>
  `<rect x="0" y="0" width="1080" height="1920" fill="${fill}"/>`;

const title = (str, col = I, y = 248, sz = 78, sub = '', subCol = '#475569') =>
  txt(516, y, str, sz, col) + (sub ? txt(516, y + 60, sub, 38, subCol) : '');

// Pill badge sized generously for multi-script glyph widths
function badge(x, y, str, bg = '#FDF2D6', fg = I, border = I, sz = 30, padX = 28) {
  const w = Math.max(160, str.length * sz * 0.62 + padX * 2);
  const h = sz * 1.92;
  return A(x, y, 1,
    box(-w / 2, -h / 2, w, h, bg, h / 2, 4, border) +
    txt(0, sz * 0.34, str, sz, fg)
  );
}

// Clipped smartphone frame (pass a unique opts.clipId per simultaneous phone)
function phoneFrame(x, y, s, screenContent, rot = 0, opts = {}) {
  const cid = opts.clipId || 'ph_clip_main';
  const dark = !!opts.dark;
  const screenBg = dark ? '#112233' : (opts.screenBg || W);
  const status = opts.noStatus
    ? ''
    : txt(-236, -456, opts.time || '10:15', 24, dark ? '#D7E3F0' : I, 'start') +
      box(200, -474, 46, 22, 'none', 4, 3, dark ? '#D7E3F0' : I) +
      box(205, -469, 30, 12, dark ? '#7EE0AA' : G, 2, 0);
  return A(x, y, s,
    box(-334, -535, 686, 1090, I, 92, 8) +
    box(-342, -548, 684, 1085, '#FBF7EE', 90, 13, I) +
    box(-314, -496, 628, 976, screenBg, 54, 4, '#CBD2D6') +
    `<defs><clipPath id="${cid}"><rect x="-310" y="-492" width="620" height="968" rx="50"/></clipPath></defs>` +
    `<g clip-path="url(#${cid})">${status}${screenContent}</g>` +
    box(-92, -514, 184, 26, I, 14, 0) +
    dot(68, -501, 6, L) +
    box(-89, 496, 178, 12, I, 7, 0) +
    box(342, -267, 11, 113, I, 6, 0) +
    box(-352, -258, 11, 68, I, 5, 0) +
    box(-352, -164, 11, 68, I, 5, 0),
    rot
  );
}

// Programmatic exact 10x10 = 100-unit grid for accurate percentages/shares
function grid100(x, y, s = 1, activeCount = 50, opts = {}) {
  const cell = opts.cell || 42;
  const gap = opts.gap || 8;
  const total = 10 * cell + 9 * gap;
  const ox = -total / 2;
  const oy = -total / 2;
  const activeCol = opts.activeCol || G;
  const idleCol = opts.idleCol || '#D9CFC0';
  const idPrefix = opts.idPrefix || 'u';
  let out = box(ox - 24, oy - 24, total + 48, total + 48, W, 24, 6, I);
  for (let i = 0; i < 100; i++) {
    const r = Math.floor(i / 10);
    const c = i % 10;
    const on = i < activeCount;
    out += `<rect id="${idPrefix}_${i}" x="${ox + c * (cell + gap)}" y="${oy + r * (cell + gap)}" width="${cell}" height="${cell}" rx="8" fill="${on ? activeCol : idleCol}" stroke="${on ? '#1C5B42' : '#B5AA99'}" stroke-width="2"/>`;
  }
  return A(x, y, s, out);
}

// Clean editorial document card (avoid fabricated government seals or signatures)
function docSheet(x, y, s = 1, heading = '', linesArr = [], opts = {}) {
  const w = opts.w || 660;
  const h = opts.h || 380;
  return A(x, y, s,
    box(-w / 2 + 12, -h / 2 + 14, w, h, I, 20, 0) +
    box(-w / 2, -h / 2, w, h, W, 20, 7, I) +
    box(-w / 2, -h / 2, w, 78, opts.bar || B, 16, 0) +
    txt(0, -h / 2 + 52, heading, 34, W) +
    linesArr.map((ln, i) =>
      txt(0, -h / 2 + 142 + i * 62, ln.t || ln, ln.sz || 32, ln.c || I)
    ).join('')
  );
}

// Calendar flip card
function calendarCard(x, y, s = 1, monthLabel = '', dayText = '', footLabel = '') {
  return A(x, y, s,
    box(-290, -240, 580, 480, W, 32, 9, I) +
    box(-290, -240, 580, 118, R, 28, 0) +
    txt(0, -162, monthLabel, 44, W) +
    txt(0, 58, dayText, dayText.length > 3 ? 120 : 175, I) +
    (footLabel ? txt(0, 166, footLabel, 32, B) : '')
  );
}

// Animated bar showing a raw value hitting a hard ceiling cap
function capCeiling(x, y, s = 1, rawVal = 42500, capVal = 25000, animP = 1, prefix = '') {
  const maxBarH = 380;
  const pct = clamp(animP * 1.15);
  const rawH = Math.round(pct * maxBarH);
  const ceilY = 175 - Math.round((capVal / rawVal) * maxBarH);
  const actualH = Math.min(rawH, 175 - ceilY);
  const hitCeil = rawH >= (175 - ceilY);
  const fmt = n => `${prefix}${Math.round(n).toLocaleString()}`;
  return A(x, y, s,
    path('M-260 175 H260', 'none', 8, I) +
    (hitCeil
      ? `<rect x="-106" y="${175 - maxBarH}" width="212" height="${ceilY - (175 - maxBarH)}" rx="14" fill="#FBEBE8" stroke="${R}" stroke-width="4" stroke-dasharray="12 10" opacity="0.9"/>` +
        txt(0, 175 - maxBarH + 56, `${fmt(rawVal)}?`, 40, R) +
        txt(0, 175 - maxBarH + 98, 'OVER CAP', 26, R)
      : '') +
    box(-106, 175 - actualH, 212, actualH, G, 14, 5, I) +
    txt(0, 175 - actualH / 2 + 16, hitCeil ? fmt(capVal) : fmt(pct * rawVal), 42, W) +
    box(-260, ceilY - 24, 520, 46, R, 12, 5, I) +
    txt(0, ceilY + 8, `CAP: ${fmt(capVal)}`, 27, W)
  );
}
