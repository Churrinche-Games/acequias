// The traced subjects side by side, to review: node tools/art/subjects_sheet.mjs <out.svg>
import { writeFileSync } from "node:fs";
import { Drawing, FULL, SIMPLE } from "../../addons/churrinche_kit/art/engraving.mjs";
import { flying, perched } from "./condor.mjs";
import { bunch, leaf } from "./vine.mjs";

export const INKS = { condor: "#3a3f4a", leaf: "#4f6b2f", grapes: "#5b3566" };
const subjects = [[perched, INKS.condor], [flying, INKS.condor], [leaf, INKS.leaf], [bunch, INKS.grapes]];
let body = "";
subjects.forEach(([draw, ink], i) => {
  const [full, simple] = [FULL, SIMPLE].map((level) => {
    const dr = new Drawing(level);
    draw(dr, ink);
    return dr.items.join("");
  });
  const put = (items, x, y, size) => (body += `<g transform="translate(${x},${y}) scale(${size / 200}) translate(-10,-20)">${items}</g>`);
  const x = (i % 2) * 620 + 10, y = Math.floor(i / 2) * 540 + 10;
  put(full, x, y, 460);
  put(full, x + 480, y + 20, 80);
  put(full, x + 490, y + 130, 56);
  put(simple, x + 495, y + 220, 40);
  put(simple, x + 465, y + 300, 120);
});
writeFileSync(process.argv[2], `<svg xmlns="http://www.w3.org/2000/svg" width="1240" height="1080"><rect width="1240" height="1080" fill="#f1e6d6"/>${body}</svg>\n`);
