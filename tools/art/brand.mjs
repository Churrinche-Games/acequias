// Writes the brand art into src/brand: node tools/art/brand.mjs [another folder]
//   icon.svg             the app icon: a vine with grapes where a full channel ends
//   icon-foreground.svg  Android adaptive icon: the vine, inside the 66 dp safe zone
//   icon-background.svg  Android adaptive icon: the soil and the channel
//   icon-monochrome.svg  Android 13 themed icon: the vine's shape (the launcher tints it)
//   sound-on.svg, sound-off.svg   the mute button's icons
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { PAPER, fmt } from "../../addons/churrinche_kit/art/engraving.mjs";
import { INK, channel, soil, vineCell } from "./field.mjs";

const LINE = "#4a3b2e"; // the screen's line colour (src/screen/app.gd)
const out = process.argv[2] ?? fileURLToPath(new URL("../../src/brand", import.meta.url));
mkdirSync(out, { recursive: true });
const write = (name, side, body) =>
  writeFileSync(join(out, `${name}.svg`), `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${side} ${side}" width="${side}" height="${side}">\n${body}\n</svg>\n`);

const inner = (svg) => svg.replace(/^[\s\S]*?<svg[^>]*>/, "").replace(/<\/svg>\s*$/, "");
/** A cell's drawing (200x200) scaled by k at (x, y), turned by deg around its middle. */
const put = (svg, x, y, k, deg = 0) => `<g transform="translate(${fmt(x)} ${fmt(y)}) scale(${fmt(k)}) rotate(${deg} 100 100)">${inner(svg)}</g>`;
/** The whole picture is planned on 512; s places it at another size. */
const scaled = (body, x, y, s) => `<g transform="translate(${fmt(x)} ${fmt(y)}) scale(${fmt(s)})">${body}</g>`;

const ground = (side) => `<rect x="0" y="0" width="100%" height="100%" fill="#e2cda9"/>\n${put(soil(false), 0, 0, side / 200)}`;
const K = 2.9, X = -54, Y = 30;
// The water comes from the left; the straight piece carries it past the edge of the adaptive icon.
// Without the pool's first and last stones, which fall on the straight banks.
const end = channel("end", true);
const stones = end.match(/<path d="M[\d.,]+L[\d.,]+"[^>]*stroke-width="2.4"[^>]*\/>/g);
const pool = end.replace(stones[0], "").replace(stones.at(-1), "");
const water = put(channel("straight", true), X - 200 * K, Y, K, -90) + put(pool, X, Y, K, -90);
const vine = put(vineCell(2), 32, 26, 2.24);

write("icon", 512, ground(512) + water + vine);
// 432 = 108 dp. Launchers show the middle 72 dp (288 px) at most, and never less than 66 dp.
const S = 0.52, AT = (432 - 512 * S) / 2;
write("icon-background", 432, ground(432) + scaled(water, AT, AT, S));
write("icon-foreground", 432, scaled(vine, AT, AT, S));
// Ink shows and paper is cut out, so the veins and the grapes' edges stay visible in one colour.
const inks = [INK.leaf, INK.grape, INK.wood, "#c9d6a5"];
let mask = vine.replaceAll("#c9d6a5", "#000000").replaceAll(PAPER, "#000000");
for (const ink of inks) mask = mask.replaceAll(ink, "#ffffff");
write("icon-monochrome", 432, `<mask id="vine" maskUnits="userSpaceOnUse" x="0" y="0" width="432" height="432">${scaled(mask, AT, AT, S)}</mask>\n<rect x="0" y="0" width="432" height="432" fill="${LINE}" mask="url(#vine)"/>`);

// The mute button's two states: a speaker with sound waves, and the speaker crossed out.
const speaker = `<path d="M10,25 H21 L34,13 V51 L21,39 H10 Z" fill="${LINE}" stroke="${LINE}" stroke-width="3" stroke-linejoin="round"/>`;
const stroke = (d) => `<path d="${d}" fill="none" stroke="${LINE}" stroke-width="4.5" stroke-linecap="round"/>`;
write("sound-on", 64, [speaker, stroke("M41,24 Q46,32 41,40"), stroke("M47,17 Q57,32 47,47")].join("\n"));
write("sound-off", 64, [speaker, stroke("M42,24 L56,40 M56,24 L42,40")].join("\n"));
