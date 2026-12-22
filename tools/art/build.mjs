// Writes the game's drawings into src/art/: node tools/art/build.mjs [field | another folder]
import { mkdirSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { Drawing, FULL, SIMPLE } from "../../addons/churrinche_kit/art/engraving.mjs";
import { flying, perched } from "./condor.mjs";
import { bunch, leaf } from "./vine.mjs";
import * as field from "./field.mjs";

const [arg] = process.argv.slice(2);
const only = arg === "field"; // skips the slow traced subjects
const out = arg && !only ? `${arg}/` : fileURLToPath(new URL("../../src/art/", import.meta.url));
mkdirSync(out, { recursive: true });
const write = (name, svg) => writeFileSync(`${out}${name}.svg`, svg);
const drawn = (draw, ink, level, box) => {
  const dr = new Drawing(level);
  draw(dr, ink);
  return dr.toSvg(box);
};
if (!only) {
  write("condor", drawn(perched, "#3a3f4a", FULL));
  write("condor-flying", drawn(flying, "#3a3f4a", SIMPLE, "10 60 200 120"));
  write("condor-shadow", drawn((dr, ink) => flying(dr, ink, true), "#3f3128", SIMPLE, "10 60 200 120"));
  write("leaf", drawn(leaf, "#4f6b2f", FULL));
  write("bunch", drawn(bunch, "#5b3566", FULL));
}
for (const name of field.PIECE_NAMES) for (const wet of [false, true]) write(`${name}-${wet ? "wet" : "dry"}`, field.channel(name, wet));
write("soil", field.soil(false));
write("soil-odd", field.soil(true));
write("rock", field.rock());
write("toma", field.toma());
write("mountains", field.mountains());
for (const stage of [0, 1, 2]) write(`vine-${stage}`, field.vineCell(stage));
