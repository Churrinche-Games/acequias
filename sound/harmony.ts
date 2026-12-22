/** [bar, pulse, note, length in pulses] */
export type Tune = [bar: number, pulse: number, midi: number, length: number][]

export const D_MAJOR = [2, 4, 6, 7, 9, 11, 1]

/** The second voice of a duet: a third below, or a fourth when only that one is in the chord. */
export function under(midi: number, chord: number[], scale: number[]): number {
  const below: number[] = []
  for (let m = midi - 1; below.length < 3; m--) if (scale.includes(m % 12)) below.push(m)
  const [, third, fourth] = below
  const belongs = (m: number) => chord.some((c) => c % 12 === m % 12)
  return !belongs(third) && belongs(fourth) ? fourth : third
}
