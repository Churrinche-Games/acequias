// Drawing helpers in photo units, as in the kit's tools/art/traced-study.mjs.
import { PAPER, clamp } from "../../addons/churrinche_kit/art/engraving.mjs";
import { smoothPath } from "../../addons/churrinche_kit/art/trace.mjs";

/** A soft spot of light or dark: 1 at its centre, fading out over (rx, ry). */
export const spot = (x, y, cx, cy, rx, ry) => Math.exp(-(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2));

/** Every point, centre and radius goes through the frame `f`. */
export function tracer(dr, ink, f) {
  const path = (points, closed = true) => smoothPath(f.points(points), closed);
  const stroke = (points, w, color) =>
    dr.path(path(points, false), { fill: "none", stroke: color, "stroke-width": w * dr.L.ln, "stroke-linecap": "round", "stroke-linejoin": "round" });
  return {
    path,
    lines: (cx, cy, r0, r1, a0, a1, sp) => ({ circles: f.at(cx, cy), r0: r0 * f.scale, r1: r1 * f.scale, a0, a1, sp }),
    stroke: (points, w) => stroke(points, w, ink),
    light: (points, w) => stroke(points, w, PAPER),
    /** One traced part: paper, engraving, outline. halo is a rim of paper that lifts it off a dark part. */
    part(points, tone, family, { outline = 2, halo = 0 } = {}) {
      const d = path(points);
      if (halo) dr.path(d, { fill: PAPER, stroke: PAPER, "stroke-width": halo * dr.L.ln, "stroke-linejoin": "round" });
      dr.path(d, { fill: PAPER });
      if (tone) dr.engrave(d, ink, (X, Y) => clamp(tone(...f.inverse(X, Y), X, Y)), family);
      if (outline) dr.outline(d, ink, outline);
      return d;
    },
    eye(x, y, full, simple) {
      const [ex, ey] = f.at(x, y), r = dr.L.simple ? simple : full;
      dr.circle(ex, ey, r * 1.35, { fill: PAPER });
      dr.circle(ex, ey, r, { fill: ink });
      dr.circle(ex + r * 0.34, ey - r * 0.36, r * 0.32, { fill: PAPER });
    },
  };
}
