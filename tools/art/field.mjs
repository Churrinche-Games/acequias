// What the field is made of, by eye (no photo): channels, the water in them, soil, rocks, the toma, the vines on
// a cell, the mountains. A cell is 200x200. Pieces are drawn once each and turned by the game:
// end (open up), straight (up, down), bend (up, right), tee (up, right, down).
import { Drawing, FULL, SIMPLE, PAPER, clamp } from "../../addons/churrinche_kit/art/engraving.mjs";
import { smoothPath } from "../../addons/churrinche_kit/art/trace.mjs";
import { LEAF, polygon } from "./vine.mjs";
import { spot } from "./tracer.mjs";

export const INK = { earth: "#7a5c3e", water: "#234f70", wood: "#4a3b2e", leaf: "#48652a", grape: "#5b3566", stone: "#5a5650", sierra: "#5c5a63" };
const TONE = { soil: "#e2cda9", soil2: "#dcc59e", dry: "#b8976a", water: "#a9cfdd", bank: "#efe2cb" };
const PI = Math.PI;

const up = "M100,-6L100,100", across = "M100,-6L100,206";
const turnDown = (r) => `M${200 - r},-6L${200 - r},0C${200 - r},${0.5523 * r} ${200 - 0.5523 * r},${r} 200,${r}L206,${r}`;
const flip = (d) => d.replace(/(-?[\d.]+),(-?[\d.]+)/g, (_, x, y) => `${x},${200 - y}`);

/** The middle lines of each piece, and lines at an offset from them. */
const PIECES = {
  end: { mid: [up], beside: (o) => [`M${100 + o},-6L${100 + o},70`] },
  straight: { mid: [across], beside: (o) => [`M${100 + o},-6L${100 + o},206`] },
  bend: { mid: [turnDown(100)], beside: (o) => [turnDown(100 + o)] },
  tee: { mid: [across, turnDown(100), flip(turnDown(100))], beside: (o) => (o < 0 ? [`M${100 + o},-6L${100 + o},206`] : o > 0 ? [turnDown(100 - o), flip(turnDown(100 - o))] : []) },
};
export const PIECE_NAMES = Object.keys(PIECES);

/** Cracks in the dry mud, as [distance along the channel, distance from its middle]. */
const CRACKS = [
  [[8, -23], [16, -9], [12, 4], [22, 12]], [[16, -9], [34, -5], [42, 6]], [[42, 6], [38, 23]], [[42, 6], [60, 1], [66, -11], [62, -23]],
  [[60, 1], [74, 11]], [[100, 23], [106, 9], [96, -3], [104, -14]], [[106, 9], [126, 5], [134, -8], [130, -23]], [[126, 5], [142, 14], [140, 23]],
  [[162, -23], [168, -10], [180, -4]], [[168, -10], [160, 4], [172, 14], [170, 23]], [[172, 14], [190, 9]],
];
const straightAt = (s, o) => [100 + o, s];
const bendAt = (s, o) => {
  const a = PI - (s / 200) * (PI / 2);
  return [200 + Math.cos(a) * (100 + o), Math.sin(a) * (100 + o)].map((v) => Math.round(v * 10) / 10);
};
const ALONG = {
  end: [(s, o) => (s < 78 ? [100 + o, s] : s < 128 && Math.abs(o) < 16 ? [100 + o, s] : null)],
  straight: [straightAt],
  bend: [bendAt],
  tee: [straightAt, (s, o) => (s > 128 ? [s, 100 + o] : null)],
};

/** A pool's radius, as a share of its channel's width. It is in the very middle of the cell, so it stays
 *  there however the piece is turned (drawings.gd draws it filling: keep both the same). */
const POOL = 0.74;

const lay = (dr, name) => ({
  /** Along the whole piece, `width` wide; an end widens into its pool. */
  run(width, color, extra = {}) {
    for (const d of PIECES[name].mid) dr.path(d, { fill: "none", stroke: color, "stroke-width": width, "stroke-linejoin": "round", ...extra });
    if (name === "end" && !extra["stroke-dasharray"]) dr.circle(100, 100, width * POOL, { fill: color });
  },
  line: (d, color, w, extra = {}) => dr.path(d, { fill: "none", stroke: color, "stroke-width": w, "stroke-linecap": "round", ...extra }),
});

/** A channel with its stone banks and its bed of cracked mud. Water never changes its size. */
export function channel(name) {
  const dr = new Drawing(FULL), { run, line } = lay(dr, name);
  run(90, INK.earth);
  run(82, TONE.bank);
  run(82, INK.earth, { "stroke-dasharray": "2.4 15" }); // the stones of the banks
  if (name === "end") {
    // The pool's own stones, but for those that would fall on the straight banks.
    for (let a = 1.02; a < 2 * PI - 0.9; a += 0.42) line(`M${100 + Math.cos(a - PI / 2) * 46},${100 + Math.sin(a - PI / 2) * 46}L${100 + Math.cos(a - PI / 2) * 60},${100 + Math.sin(a - PI / 2) * 60}`, INK.earth, 2.4);
  }
  run(60, INK.earth);
  run(53, TONE.dry);
  for (const crack of CRACKS) {
    for (const at of ALONG[name]) {
      const points = crack.map(([along, off]) => at(along, off)).filter(Boolean);
      if (points.length === crack.length) line(`M${points.map((q) => q.join(",")).join("L")}`, INK.earth, 2.4, { "stroke-linejoin": "round" });
    }
  }
  return dr.toSvg("0 0 200 200");
}

/** The water alone, to lie over the bed: it fills it from bank to bank. */
export function water(name) {
  const dr = new Drawing(FULL), { run, line } = lay(dr, name), { beside } = PIECES[name];
  run(60, INK.water);
  run(53, TONE.water);
  beside(-15).forEach((d) => line(d, INK.water, 3, { "stroke-dasharray": "34 14 12 40" }));
  beside(0).forEach((d) => line(d, PAPER, 5, { "stroke-dasharray": "30 26 44 100" }));
  beside(15).forEach((d) => line(d, INK.water, 3, { "stroke-dasharray": "16 22 38 24" }));
  return dr.toSvg("0 0 200 200");
}

/** Ploughed soil: light furrows that swell and thin out. */
export function soil(odd) {
  const dr = new Drawing(FULL);
  dr.path("M0,0L200,0L200,200L0,200Z", { fill: odd ? TONE.soil2 : TONE.soil });
  for (let row = 0; row < 8; row++) {
    const y = 12 + row * 25, shift = (row * 71 + (odd ? 37 : 0)) % 100;
    for (const at of [shift, shift + 100]) {
      const x0 = Math.max(4, at - 26), x1 = Math.min(196, at + 26);
      if (x1 - x0 > 14) dr.path(`M${x0},${y}Q${(x0 + x1) / 2},${y - 5} ${x1},${y}Q${(x0 + x1) / 2},${y - 1.6} ${x0},${y}Z`, { fill: INK.earth, opacity: 0.45 });
    }
  }
  return dr.toSvg("0 0 200 200");
}

export function rock() {
  const dr = new Drawing(FULL);
  const shape = smoothPath([[36, 140, "c"], [44, 100], [66, 66, "c"], [96, 48], [128, 54, "c"], [152, 78], [168, 112, "c"], [166, 146], [140, 160, "c"], [90, 164], [54, 158]]);
  dr.path(shape, { fill: PAPER });
  dr.engrave(shape, INK.stone, (x, y) => clamp(0.12 + 0.75 * clamp((x * 0.7 + y - 175) / 90)), { circles: [40, -160], r0: 180, r1: 380, a0: 0.5, a1: PI / 2 + 0.3, sp: 6 });
  for (const d of ["M96,48L108,82L88,110", "M128,54L132,92L150,120L140,160", "M108,82L132,92"]) dr.line(d, INK.stone, 2.6);
  dr.outline(shape, INK.stone, 5);
  return dr.toSvg("0 0 200 200");
}

/** The water comes in from above, through a ring of stones. */
export function toma() {
  const dr = new Drawing(FULL);
  dr.path("M100,-6L100,100", { stroke: INK.water, "stroke-width": 28, fill: "none" });
  dr.path("M100,-6L100,100", { stroke: TONE.water, "stroke-width": 20, fill: "none" });
  dr.circle(100, 100, 60, { fill: INK.water });
  dr.circle(100, 100, 55, { fill: PAPER });
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * 2 * PI + 0.13;
    dr.line(`M${100 + Math.cos(a) * 40},${100 + Math.sin(a) * 40}L${100 + Math.cos(a) * 57},${100 + Math.sin(a) * 57}`, INK.water, 3);
  }
  dr.circle(100, 100, 41, { fill: INK.water });
  dr.circle(100, 100, 36, { fill: TONE.water });
  for (const r of [12, 24]) dr.circle(100, 100, r, { fill: "none", stroke: r === 12 ? PAPER : INK.water, "stroke-width": 3.4 });
  return dr.toSvg("0 0 200 200");
}

const TRUNK = [[88, 176, "c"], [94, 150], [84, 128], [92, 104], [84, 84], [96, 74], [106, 86], [104, 104], [112, 126], [104, 150], [114, 176, "c"]];
const CANES = [[[94, 82], [70, 66], [44, 68], [28, 50]], [[98, 78], [96, 50], [106, 26]], [[102, 84], [130, 68], [152, 72], [172, 50]]];

const VINE = 0.84;
/** Small enough to stand in its pool. `middle`: the height that looks like the middle, between that of
 *  its outline and that of its weight; the leaves pull it up. */
const centred = (dr, middle) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="200" height="200">\n<g transform="translate(${100 - 100 * VINE} ${Math.round((100 - middle * VINE) * 10) / 10}) scale(${VINE})">\n${dr.items.join("\n")}\n</g>\n</svg>\n`;

/** A vine on its cell. stage: 0 bare, 1 in leaf, 2 with grapes. A paper rim lifts it off the channel. It stands
 *  in the middle of the pool. */
export function vineCell(stage) {
  const dr = new Drawing(SIMPLE), trunk = smoothPath(TRUNK), canes = CANES.map((c) => smoothPath(c, false));
  const stroke = (d, color, w) => dr.path(d, { fill: "none", stroke: color, "stroke-width": w, "stroke-linecap": "round", "stroke-linejoin": "round" });
  const twigs = stage === 0 ? ["M58,67L48,44", "M97,50L82,32", "M136,69L144,42"] : [];
  stroke(trunk, PAPER, 16);
  for (const d of twigs) stroke(d, PAPER, 15);
  for (const c of canes) stroke(c, PAPER, 19);
  dr.path(trunk, { fill: INK.wood });
  for (const c of canes) stroke(c, INK.wood, 8.5);
  for (const d of ["M94,168C100,150 90,130 98,110", "M106,160C104,140 104,130 99,96"]) stroke(d, PAPER, 2.2);
  if (stage === 0) {
    for (const d of twigs) stroke(d, INK.wood, 5.5);
    return centred(dr, 99);
  }
  const put = (cx, cy, size, turn) => {
    const k = size / 480, c = Math.cos(turn), s = Math.sin(turn);
    const at = ([x, y, corner]) => {
      const X = (x - 245) * k, Y = (y - 220) * k;
      return corner ? [cx + X * c - Y * s, cy + X * s + Y * c, "c"] : [cx + X * c - Y * s, cy + X * s + Y * c];
    };
    const blade = smoothPath(LEAF.blade.map(at));
    dr.path(blade, { fill: INK.leaf, stroke: PAPER, "stroke-width": 6, "stroke-linejoin": "round" });
    dr.path(blade, { fill: INK.leaf });
    for (const v of LEAF.veins.slice(0, 5)) stroke(smoothPath(v.map(at), false), "#c9d6a5", 2.4);
  };
  put(46, 70, 88, 2.7);
  put(154, 68, 88, -0.5);
  put(100, 52, 92, 0.2);
  if (stage === 1) put(100, 98, 70, 0.9);
  if (stage === 2) {
    for (const [x, y] of [[78, 88], [122, 88], [100, 84], [88, 104], [112, 104], [100, 122], [84, 122], [116, 122], [92, 140], [109, 140], [100, 157]]) {
      dr.circle(x, y, 14.5, { fill: PAPER });
      dr.circle(x, y, 12.4, { fill: INK.grape });
      dr.path(`M${x - 6.5},${y - 1}A7,7 0 0 1 ${x},${y - 6.5}`, { fill: "none", stroke: PAPER, "stroke-width": 2.6, "stroke-linecap": "round" });
    }
  }
  return centred(dr, 92);
}

/** The range above the field: three ridges, snow on top, shade on the slopes away from the light. */
export function mountains() {
  const dr = new Drawing(FULL);
  const peaks = [
    { top: [118, 44], left: [-20, 130], right: [250, 130] }, { top: [560, 34], left: [430, 130], right: [710, 130] },
    { top: [420, 52], left: [310, 130], right: [530, 130] }, { top: [276, 10], left: [120, 130], right: [440, 130] },
  ];
  for (const { top: [tx, ty], left, right } of peaks) {
    const h = 130 - ty;
    const l = (f, j) => [tx + (left[0] - tx) * f, ty + h * f + j], r = (f, j) => [tx + (right[0] - tx) * f, ty + h * f + j];
    const outline = [[tx, ty, "c"], [...r(0.18, 3), "c"], r(0.3, -3), [...r(0.46, 5), "c"], r(0.62, -4), [...r(0.8, 3), "c"], [...right, "c"], [...left, "c"], [...l(0.78, 4), "c"], l(0.6, -4), [...l(0.44, 4), "c"], l(0.28, -3), [...l(0.15, 3), "c"]];
    const d = smoothPath(outline), ridge = [[tx, ty], [tx + 8, ty + h * 0.24], [tx - 6, ty + h * 0.46], [tx + 10, ty + h * 0.7], [tx + 2, 130]];
    const edge = (y) => {
      let i = 0;
      while (i < 3 && ridge[i + 1][1] < y) i++;
      const f = clamp((y - ridge[i][1]) / (ridge[i + 1][1] - ridge[i][1]));
      return ridge[i][0] + (ridge[i + 1][0] - ridge[i][0]) * f;
    };
    dr.path(d, { fill: PAPER });
    dr.engrave(d, INK.sierra, (x, y) => {
      const depth = (y - ty) / h, snow = depth < 0.4 + 0.07 * Math.sin(x * 0.35) + 0.04 * Math.sin(x * 0.9);
      if (x > edge(y)) return snow ? 0.42 : 0.86 - 0.2 * spot(x, y, tx + 60, 100, 30, 20);
      return snow ? 0 : 0.3 + 0.2 * depth;
    }, { circles: [tx - 420, ty - 500], r0: 480, r1: 1000, a0: 0.3, a1: 1.5, sp: 3 });
    dr.line(`M${ridge.slice(0, 4).map((p) => p.join(",")).join("L")}`, INK.sierra, 1.2);
    dr.outline(d, INK.sierra, 2.2);
  }
  return dr.toSvg("0 0 680 130");
}
