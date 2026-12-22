import { effect } from 'payada'

// The hands' work on the channels: wood, water and leaves.

/** A quarter turn: a wooden piece knocks into place. Heard hundreds of times, so it's short and quiet. */
const turn = effect({
  name: 'turn',
  about: 'Turning a channel: wood on wood',
  takes: 6,
  level: -11,
  seconds: 0.3,
  send: 0.1,
  make({ layer, random }) {
    const force = 1.2 * random.gauss()
    layer('wood-knock', { as: 'knock', at: 0, gain: force, shift: -2 + 0.5 * random.gauss() })
    layer('claves', { as: 'click', at: 0.045 + 0.008 * random.next(), gain: -14 + force, shift: -14 + 0.5 * random.gauss(), cut: 3000, seconds: 0.05, release: 0.03 })
  },
})

/** A pinned channel doesn't turn: two dull knocks, close together. */
const stuck = effect({
  name: 'stuck',
  about: 'Tapping a pinned channel: it doesn’t turn',
  takes: 2,
  level: -11,
  seconds: 0.3,
  send: 0.06,
  make({ layer, random }) {
    for (const [i, at] of [0, 0.095].entries()) layer('wood-knock', { as: 'dull knocks', at, gain: -3 * i, shift: -6 + 0.4 * random.gauss(), cut: 1800, seconds: 0.07, release: 0.03 })
    layer('thud', { as: 'earth', at: 0, gain: -8, cut: 900, seconds: 0.08, release: 0.03 })
  },
})

/** A peg pushed into the earth. */
const pin = effect({
  name: 'pin',
  about: 'Pinning a channel, or freeing it',
  takes: 2,
  level: -9,
  seconds: 0.35,
  send: 0.1,
  make({ layer, random }) {
    layer('claves', { as: 'peg', at: 0, gain: -3, shift: -7 + 0.4 * random.gauss(), cut: 6000, seconds: 0.08, release: 0.04 })
    layer('thud', { as: 'earth', at: 0.012, gain: -5, shift: 2, cut: 1200, seconds: 0.09, release: 0.04 })
  },
})

/** Undo: the knock again, lighter, and backwards: click first. */
const undo = effect({
  name: 'undo',
  about: 'Taking the last move back',
  level: -12,
  seconds: 0.3,
  send: 0.1,
  make({ layer }) {
    layer('claves', { as: 'click', at: 0, gain: -9, shift: -10, cut: 3500, seconds: 0.05, release: 0.03 })
    layer('wood-knock', { as: 'knock', at: 0.06, gain: -2, shift: 2, seconds: 0.12, release: 0.05 })
  },
})

/** The water runs on into more channels. The game plays water_1 with little of the field wet and
 *  water_5 with all of it: louder, longer, fuller, lower. */
const water = effect({
  name: 'water',
  about: 'Water reaches more channels: a trickle at first, a full ditch at the end',
  takes: 5,
  level: -10,
  seconds: 2,
  send: 0.08,
  make({ take, layer }) {
    const much = (take - 1) / 4
    const loud = 8 * much - 8
    layer('water', { as: 'water', at: 0, gain: loud, shift: 4 - 4 * much, thin: 700 - 500 * much, attack: 0.05, seconds: 0.45 + 0.75 * much, release: 0.3 })
    if (take > 2) layer('water', { as: 'more water', at: 0.07, gain: loud - 9 + 5 * much, shift: -4, attack: 0.06, seconds: 0.5 + 0.6 * much, release: 0.3, pan: 0.35 })
  },
})

/** Solved: each vine's leaves, with one guitar string, each higher than the last. In order, not at random. */
const vine = effect({
  name: 'vine',
  about: 'Solved: the vines turn green one after another',
  takes: 10,
  level: -9,
  seconds: 0.55,
  send: 0.2,
  make({ take, layer, note, random }) {
    const pan = take % 2 ? -0.2 : 0.2
    layer('leaves', { as: 'leaves', at: 0, gain: -3, shift: 2 + 0.4 * random.gauss(), thin: 500, attack: 0.012, seconds: 0.25, release: 0.1, pan })
    note('guitar', [62, 64, 66, 69, 71, 74, 76, 78, 81, 83][take - 1], { as: 'guitar', at: 0.01, gain: -4, touch: 0.45, seconds: 0.4, release: 0.1, pan: -pan })
  },
})

export default [turn, stuck, pin, undo, water, vine]
