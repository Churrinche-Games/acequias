import { type Tune, D_MAJOR, under } from '../harmony.ts'
import { song } from 'payada'

// A calm tonada cuyana in D major, 40 bars in three parts, for the guitars of Mendoza. First two guitars
// sing together in thirds, the sound of Cuyo; then, in B minor, the accordion takes the tune and a guitar
// answers in its rests; last, one guitar plays low on its bass strings, and climbs back to the start.
//
// The bars go in two ways at once, as a tonada does: six pulses as 3+3 in the tune, and as 2+2+2 in
// every other bar of the accompaniment.

const D = [50, 57, 62, 66, 69]
const D7 = [50, 57, 60, 66, 69]
const G = [43, 55, 59, 62, 67]
const A7 = [45, 52, 57, 61, 67]
const Bm = [47, 54, 59, 62, 66]
const B7 = [47, 54, 57, 63, 66]
const Em = [40, 52, 55, 59, 64]
const F7 = [42, 54, 58, 61, 64]

const DUET = [D, D, A7, A7, A7, A7, D, D7, G, G, D, Bm, Em, A7, D, D]
const SUNG = [Bm, Bm, F7, F7, F7, F7, Bm, B7, Em, Em, A7, A7, D, G, Em, A7]
const LOW = [D, D, G, D, A7, A7, D, A7]
const CHORDS = [...DUET, ...SUNG, ...LOW]
const SUNG_AT = DUET.length
const LOW_AT = SUNG_AT + SUNG.length

/** The two guitars' tune (the upper one). */
const DUET_TUNE: Tune = [
  [0, 0, 78, 2], [0, 2, 79, 1], [0, 3, 81, 2], [0, 5, 79, 1], [1, 0, 78, 3], [1, 3, 74, 3],
  [2, 0, 76, 2], [2, 2, 78, 1], [2, 3, 79, 2], [2, 5, 78, 1], [3, 0, 76, 5],
  [4, 0, 76, 2], [4, 2, 78, 1], [4, 3, 79, 2], [4, 5, 81, 1], [5, 0, 79, 3], [5, 3, 76, 2], [5, 5, 73, 1],
  [6, 0, 78, 2], [6, 2, 76, 1], [6, 3, 74, 3], [7, 0, 74, 4], [7, 4, 76, 1], [7, 5, 78, 1],
  [8, 0, 79, 2], [8, 2, 81, 1], [8, 3, 83, 3], [9, 0, 83, 2], [9, 2, 81, 1], [9, 3, 79, 3],
  [10, 0, 81, 2], [10, 2, 79, 1], [10, 3, 78, 3], [11, 0, 78, 2], [11, 2, 76, 1], [11, 3, 74, 3],
  [12, 0, 76, 2], [12, 2, 78, 1], [12, 3, 79, 3], [13, 0, 76, 2], [13, 2, 74, 1], [13, 3, 73, 3],
  [14, 0, 74, 6],
]
/** What the accordion sings, and the guitar's answers in its long notes. */
const SONG: Tune = [
  [0, 0, 71, 3], [0, 3, 74, 3], [1, 0, 78, 5.5], [2, 0, 76, 3], [2, 3, 73, 3], [3, 0, 70, 5.5],
  [4, 0, 73, 3], [4, 3, 76, 3], [5, 0, 78, 2], [5, 2, 76, 1], [5, 3, 73, 3], [6, 0, 74, 3], [6, 3, 73, 3], [7, 0, 71, 5],
  [8, 0, 79, 3], [8, 3, 76, 3], [9, 0, 71, 5.5], [10, 0, 73, 3], [10, 3, 76, 3], [11, 0, 79, 5],
  [12, 0, 78, 5], [13, 0, 74, 3], [13, 3, 71, 3], [14, 0, 76, 3], [14, 3, 79, 3], [15, 0, 76, 3], [15, 3, 73, 2],
]
const ANSWERS: Tune = [
  [1, 2, 71, 1], [1, 3, 74, 1], [1, 4, 78, 1], [1, 5, 83, 1], [3, 2, 70, 1], [3, 3, 73, 1], [3, 4, 76, 1], [3, 5, 82, 1],
  [7, 2, 71, 1], [7, 3, 75, 1], [7, 4, 78, 1], [7, 5, 81, 1], [9, 2, 76, 1], [9, 3, 79, 1], [9, 4, 83, 1], [9, 5, 79, 1],
  [11, 2, 73, 1], [11, 3, 76, 1], [11, 4, 79, 1], [11, 5, 81, 1], [12, 2, 74, 1], [12, 3, 78, 1], [12, 4, 81, 1], [12, 5, 78, 1],
]
/** One guitar, on its bass strings. */
const BASS_STRINGS: Tune = [
  [0, 0, 50, 1], [0, 1, 54, 1], [0, 2, 57, 1], [0, 3, 62, 3], [1, 0, 61, 1], [1, 1, 59, 1], [1, 2, 57, 1], [1, 3, 54, 3],
  [2, 0, 55, 1], [2, 1, 59, 1], [2, 2, 62, 1], [2, 3, 67, 3], [3, 0, 66, 1], [3, 1, 64, 1], [3, 2, 62, 1], [3, 3, 57, 3],
  [4, 0, 57, 1], [4, 1, 61, 1], [4, 2, 64, 1], [4, 3, 67, 3], [5, 0, 66, 1], [5, 1, 64, 1], [5, 2, 61, 1], [5, 3, 57, 3],
  [6, 0, 62, 2], [6, 2, 57, 1], [6, 3, 54, 3], [7, 0, 57, 1], [7, 1, 61, 1], [7, 2, 64, 1], [7, 3, 67, 1], [7, 4, 69, 1], [7, 5, 73, 1],
]

/** The accompaniment's right hand: 3+3 in even bars, 2+2+2 in odd ones. */
const PICKED = [
  [[0, 0, 0.56], [1, 2, 0.26], [2, 3, 0.3], [3, 1, 0.44], [4, 3, 0.28], [5, 2, 0.24]],
  [[0, 0, 0.54], [2, 2, 0.34], [2, 3, 0.34], [3, 1, 0.24], [4, 2, 0.36], [4, 3, 0.36], [5, 4, 0.22]],
]

const inPart = (tune: Tune, from: number, bar: number) => tune.filter(([at]) => at === bar - from)

export default song({
  name: 'tonada',
  about: 'While playing',
  pulse: 0.215,
  pulses: 6,
  bars: CHORDS.length,
  instruments: {
    first: { use: 'guitar', level: -1.5, pan: -0.05 },
    second: { use: 'guitar', level: -3.5, pan: 0.32 },
    chords: { use: 'guitar', level: -4, pan: -0.38 },
    accordion: { use: 'accordion', level: -6.5 },
    bass: { use: 'bass', level: -2.5 },
  },
  play({ first, second, chords, accordion, bass }) {
    CHORDS.forEach((chord, bar) => {
      const sung = bar >= SUNG_AT && bar < LOW_AT
      const low = bar >= LOW_AT

      for (const [, pulse, midi] of inPart(DUET_TUNE, 0, bar)) {
        const touch = pulse % 3 === 0 ? 0.68 : 0.54
        first.note({ bar, pulse, midi, string: 6, touch })
        second.note({ bar, pulse, midi: under(midi, chord, D_MAJOR), string: 6, touch: touch - 0.08, nudge: 0.006 })
      }
      for (const [, pulse, midi, length] of inPart(SONG, SUNG_AT, bar)) accordion.note({ bar, pulse, midi, length: length * 0.95, touch: 0.6 })
      for (const [, pulse, midi] of inPart(ANSWERS, SUNG_AT, bar)) first.note({ bar, pulse, midi, string: pulse % 2 ? 6 : 5, touch: 0.5 })
      for (const [, pulse, midi] of inPart(BASS_STRINGS, LOW_AT, bar)) first.note({ bar, pulse, midi, string: 1, touch: pulse % 3 === 0 ? 0.72 : 0.58 })

      if (low) {
        // Only light touches above the low tune.
        for (const pulse of [2, 4]) for (const voice of [3, 4]) chords.note({ bar, pulse, midi: chord[voice], string: voice, touch: 0.3, nudge: 0.006 * (voice - 3) })
        // The accordion breathes in again before the start.
        if (bar >= LOW_AT + 4) for (const voice of [3, 4]) accordion.note({ bar, pulse: 0, midi: chord[voice], length: 5.7, touch: 0.24 + 0.03 * (bar - LOW_AT - 4), nudge: 0.02 * (voice - 3) })
      } else {
        for (const [pulse, voice, touch] of PICKED[bar % 2]) chords.note({ bar, pulse, midi: chord[voice], string: voice, touch, nudge: voice > 1 ? 0.005 * (voice - 1) : 0 })
      }

      const root = chord[0] > 43 ? chord[0] - 12 : chord[0]
      const fifth = root + (root > 35 ? -5 : 7)
      bass.note({ bar, pulse: 0, midi: root, string: 0, touch: low ? 0.6 : 0.78, length: low || bar % 2 ? 5.6 : 2.8 })
      if (!low && bar % 2 === 0) bass.note({ bar, pulse: 3, midi: fifth, string: 0, touch: sung ? 0.6 : 0.5, length: 2.7 })
    })
  },
})
