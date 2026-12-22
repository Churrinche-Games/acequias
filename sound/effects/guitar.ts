import { effect } from 'payada'

/** A hint: two soft notes, a question. */
const hint = effect({
  name: 'hint',
  about: 'Asking for a hint',
  level: -7,
  seconds: 1.3,
  send: 0.4,
  make({ note }) {
    note('guitar', 69, { at: 0, gain: -2, touch: 0.3, pan: -0.1 })
    note('guitar', 74, { at: 0.14, gain: 0, touch: 0.35, pan: 0.1 })
  },
})

/** Solved: the two guitars climb in thirds, and the tonada's players end together. */
const win = effect({
  name: 'win',
  about: 'Solved: after the last vine',
  level: -1,
  seconds: 2.7,
  send: 0.45,
  make({ note, random }) {
    for (const [i, [high, low]] of [[69, 66], [71, 67], [73, 69], [74, 66], [78, 74]].entries()) {
      const at = [0, 0.13, 0.26, 0.39, 0.65][i] + 0.004 * random.gauss()
      note('guitar', high, { as: 'first guitar', at, gain: -3 + 0.6 * i, touch: 0.55 + 0.05 * i, pan: -0.15 })
      note('guitar', low, { as: 'second guitar', at: at + 0.006, gain: -6 + 0.6 * i, touch: 0.5, pan: 0.3 })
    }
    for (const [i, midi] of [50, 57, 62, 66].entries()) note('guitar', midi, { as: 'chord', at: 0.65 + 0.022 * i, gain: -7, touch: 0.55, pan: -0.3 })
    for (const [i, midi] of [66, 69].entries()) note('accordion', midi, { at: 0.68 + 0.015 * i, gain: -13, cut: 4500, attack: 0.05, swell: 0.4, seconds: 1.1, release: 0.12, pan: 0.25 })
    note('bass', 38, { at: 0.65, gain: -4, cut: 4500, seconds: 1.4, release: 0.15 })
  },
})

export default [hint, win]
