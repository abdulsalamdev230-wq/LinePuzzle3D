/**
 * Line Puzzle 3D — original audio synthesis.
 * All sounds in this project are generated here from simple oscillators, so the
 * game ships with 100% original, royalty-free audio.
 *
 * Run: bun tools/make_audio.ts
 */
import { mkdirSync, writeFileSync } from "node:fs";

const SR = 22050; // mono, small footprint for Android
const OUT = "assets/audio";
mkdirSync(OUT, { recursive: true });

const TAU = Math.PI * 2;
const clamp = (v: number, a: number, b: number) => Math.max(a, Math.min(b, v));
const lerp = (a: number, b: number, t: number) => a + (b - a) * t;

class Buf {
  data: Float32Array;
  constructor(public seconds: number, sr = SR) {
    this.data = new Float32Array(Math.ceil(seconds * sr));
  }
  add(i: number, v: number) {
    if (i >= 0 && i < this.data.length) this.data[i] += v;
  }
  addAt(t: number, v: number, sr = SR) {
    this.add(Math.round(t * sr), v);
  }
}

/** Simple one-pole low-pass filter. */
function lowpass(buf: Buf, cutoffHz: number) {
  const dt = 1 / SR;
  const rc = 1 / (TAU * cutoffHz);
  const alpha = dt / (rc + dt);
  let prev = 0;
  for (let i = 0; i < buf.data.length; i++) {
    prev = prev + alpha * (buf.data[i] - prev);
    buf.data[i] = prev;
  }
}

/** Feedback delay for airy space. */
function delay(buf: Buf, timeSec: number, feedback: number, wet: number) {
  const d = Math.round(timeSec * SR);
  const out = new Float32Array(buf.data.length);
  for (let i = 0; i < buf.data.length; i++) {
    const echo = i >= d ? out[i - d] * feedback : 0;
    out[i] = buf.data[i] + echo;
    buf.data[i] = buf.data[i] * (1 - wet) + out[i] * wet;
  }
}

/** Fade the loop boundaries so the WAV loops without clicks. */
function loopify(buf: Buf, fadeSec = 0.35) {
  const n = Math.round(fadeSec * SR);
  const len = buf.data.length;
  for (let i = 0; i < n; i++) {
    const g = i / n;
    // crossfade the end into the beginning
    buf.data[i] = buf.data[i] * g + buf.data[len - n + i] * (1 - g);
  }
}

function normalize(buf: Buf, peak = 0.85) {
  let max = 0;
  for (const s of buf.data) max = Math.max(max, Math.abs(s));
  if (max < 1e-6) return;
  const g = peak / max;
  for (let i = 0; i < buf.data.length; i++) buf.data[i] *= g;
}

function writeWav(name: string, buf: Buf, sr = SR) {
  const n = buf.data.length;
  const bytes = Buffer.alloc(44 + n * 2);
  bytes.write("RIFF", 0);
  bytes.writeUInt32LE(36 + n * 2, 4);
  bytes.write("WAVE", 8);
  bytes.write("fmt ", 12);
  bytes.writeUInt32LE(16, 16);
  bytes.writeUInt16LE(1, 20); // PCM
  bytes.writeUInt16LE(1, 22); // mono
  bytes.writeUInt32LE(sr, 24);
  bytes.writeUInt32LE(sr * 2, 28);
  bytes.writeUInt16LE(2, 32);
  bytes.writeUInt16LE(16, 34);
  bytes.write("data", 36);
  bytes.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) {
    let v = clamp(buf.data[i], -1, 1);
    // gentle saturation for warmth
    v = Math.tanh(v * 1.1) * 0.95;
    bytes.writeInt16LE(Math.round(v * 32767), 44 + i * 2);
  }
  writeFileSync(`${OUT}/${name}.wav`, bytes);
  console.log(`  ${name}.wav  ${(bytes.length / 1024).toFixed(0)} kB  ${(n / sr).toFixed(2)} s`);
}

function tone(
  buf: Buf,
  t0: number,
  dur: number,
  freq: number,
  amp: number,
  opts: { attack?: number; decay?: number; harmonic?: number; detune?: number; bend?: number } = {}
) {
  const attack = opts.attack ?? 0.01;
  const decay = opts.decay ?? dur;
  const harmonic = opts.harmonic ?? 0.25;
  const detune = opts.detune ?? 0;
  const bend = opts.bend ?? 0;
  const start = Math.round(t0 * SR);
  const n = Math.round(dur * SR);
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const f = freq * (1 + bend * (t / dur));
    const env = Math.min(1, t / Math.max(attack, 1e-4)) * Math.exp(-t / (decay * 0.5));
    const s =
      Math.sin(TAU * f * t) +
      harmonic * Math.sin(TAU * f * 2 * t + 0.3) +
      harmonic * 0.4 * Math.sin(TAU * f * 3 * t + 0.7) +
      (detune ? 0.5 * Math.sin(TAU * (f + detune) * t) : 0);
    buf.add(start + i, s * env * amp);
  }
}

function pluck(buf: Buf, t0: number, freq: number, amp = 0.25, dur = 0.9) {
  tone(buf, t0, dur, freq, amp, { attack: 0.004, decay: dur * 0.35, harmonic: 0.45 });
}

function pad(buf: Buf, t0: number, dur: number, freq: number, amp: number) {
  const start = Math.round(t0 * SR);
  const n = Math.round(dur * SR);
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const fade = Math.min(1, t / 0.6) * Math.min(1, (dur - t) / 0.8);
    const vib = 1 + 0.0025 * Math.sin(TAU * 0.18 * t);
    const s =
      Math.sin(TAU * freq * vib * t) * 0.5 +
      Math.sin(TAU * freq * 1.005 * t + 1.1) * 0.28 +
      Math.sin(TAU * freq * 2 * t + 0.4) * 0.11 +
      Math.sin(TAU * freq * 0.5 * t) * 0.16;
    buf.add(start + i, s * fade * amp);
  }
}

function kick(buf: Buf, t0: number, amp = 0.5) {
  const n = Math.round(0.35 * SR);
  const start = Math.round(t0 * SR);
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const f = 120 * Math.exp(-t * 16) + 45;
    buf.add(start + i, Math.sin(TAU * f * t) * Math.exp(-t * 9) * amp);
  }
}

function shaker(buf: Buf, t0: number, amp = 0.08) {
  const n = Math.round(0.09 * SR);
  const start = Math.round(t0 * SR);
  let last = 0;
  for (let i = 0; i < n; i++) {
    const t = i / SR;
    const noise = Math.random() * 2 - 1;
    const hp = noise - last * 0.85;
    last = noise;
    buf.add(start + i, hp * Math.exp(-t * 55) * amp);
  }
}

const note = (semi: number) => 440 * Math.pow(2, semi / 12);
// A minor / C major pentatonic palette
const N = {
  A2: note(-24), C3: note(-21), E3: note(-17), F3: note(-16), G3: note(-14),
  A3: note(-12), B3: note(-10), C4: note(-9), D4: note(-7), E4: note(-5),
  F4: note(-4), G4: note(-2), A4: note(0), B4: note(2), C5: note(3), D5: note(5),
  E5: note(7), G5: note(10), A5: note(12), C6: note(15), E6: note(19),
};

// ---------------------------------------------------------------- menu music
function menuMusic() {
  const bars = 4;
  const barLen = 4.0;
  const buf = new Buf(bars * barLen);
  const chords: number[][] = [
    [N.A3, N.C4, N.E4],
    [N.F3, N.A3, N.C4],
    [N.C4, N.E4, N.G4],
    [N.G3, N.B3, N.D4],
  ];
  chords.forEach((chord, b) => {
    const t = b * barLen;
    chord.forEach((f, i) => pad(buf, t, barLen, f, 0.11 - i * 0.015));
    pad(buf, t, barLen, chord[0] / 2, 0.08);
    const arp = [0, 2, 1, 2, 0, 2, 1, 2];
    for (let s = 0; s < 8; s++) {
      const f = chord[arp[s]] * (s >= 4 ? 2 : 1);
      pluck(buf, t + s * 0.5, f, 0.075, 1.1);
    }
    if (b % 2 === 0) kick(buf, t, 0.16);
    for (let s = 0; s < 8; s++) shaker(buf, t + s * 0.5 + 0.25, 0.025);
  });
  const sparkle = [N.E5, N.G5, N.A5, N.C6, N.E6];
  for (let i = 0; i < 9; i++) {
    pluck(buf, 2.0 + i * 1.35, sparkle[i % sparkle.length], 0.06, 1.6);
  }
  lowpass(buf, 4200);
  delay(buf, 0.375, 0.28, 0.22);
  loopify(buf, 0.45);
  normalize(buf, 0.72);
  writeWav("music_menu", buf);
}

// ------------------------------------------------------------ gameplay music
function gameplayMusic() {
  const bars = 4;
  const barLen = 3.2;
  const buf = new Buf(bars * barLen);
  const chords: number[][] = [
    [N.C4, N.E4, N.G4],
    [N.A3, N.C4, N.E4],
    [N.F3, N.A3, N.C4],
    [N.G3, N.B3, N.D4],
  ];
  chords.forEach((chord, b) => {
    const t = b * barLen;
    chord.forEach((f, i) => pad(buf, t, barLen, f, 0.07 - i * 0.01));
    for (let s = 0; s < 8; s++) {
      const f = chord[s % 3] * 2;
      pluck(buf, t + s * 0.4, f, 0.05, 0.6);
    }
    for (let s = 0; s < 4; s++) kick(buf, t + s * 0.8, 0.1);
    for (let s = 0; s < 8; s++) shaker(buf, t + s * 0.4 + 0.2, 0.02);
  });
  lowpass(buf, 3400);
  delay(buf, 0.3, 0.22, 0.18);
  loopify(buf, 0.35);
  normalize(buf, 0.6);
  writeWav("music_game", buf);
}

// ----------------------------------------------------------------------- SFX
function click() {
  const buf = new Buf(0.18);
  tone(buf, 0, 0.08, 880, 0.5, { attack: 0.002, decay: 0.12, harmonic: 0.2 });
  tone(buf, 0.01, 0.1, 1320, 0.2, { attack: 0.002, decay: 0.05 });
  lowpass(buf, 6000);
  normalize(buf, 0.65);
  writeWav("sfx_click", buf);
}

function draw() {
  const buf = new Buf(0.12);
  const freqs = [520, 610, 700];
  for (let i = 0; i < 3; i++) {
    tone(buf, i * 0.012, 0.07, freqs[i], 0.35, { attack: 0.003, decay: 0.06, harmonic: 0.6 });
  }
  lowpass(buf, 5000);
  normalize(buf, 0.55);
  writeWav("sfx_draw", buf);
}

function connect() {
  const buf = new Buf(0.35);
  tone(buf, 0, 0.28, N.E5, 0.35, { attack: 0.004, decay: 0.18, harmonic: 0.3 });
  tone(buf, 0.02, 0.24, N.E6, 0.18, { attack: 0.004, decay: 0.14, harmonic: 0.2 });
  delay(buf, 0.09, 0.2, 0.15);
  normalize(buf, 0.6);
  writeWav("sfx_connect", buf);
}

function error() {
  const buf = new Buf(0.45);
  tone(buf, 0, 0.35, 196, 0.4, { attack: 0.005, decay: 0.22, harmonic: 0.5, bend: -0.08 });
  tone(buf, 0.05, 0.3, 174, 0.25, { attack: 0.005, decay: 0.2, harmonic: 0.4 });
  lowpass(buf, 2200);
  normalize(buf, 0.6);
  writeWav("sfx_error", buf);
}

function success() {
  const buf = new Buf(1.6);
  [N.C5, N.E5, N.G5, N.C6].forEach((f, i) => {
    tone(buf, i * 0.09, 0.9 - i * 0.08, f, 0.3, { attack: 0.01, decay: 0.35, harmonic: 0.35 });
  });
  pluck(buf, 0.36, N.E6, 0.18, 1.2);
  delay(buf, 0.21, 0.3, 0.25);
  normalize(buf, 0.7);
  writeWav("sfx_success", buf);
}

function star() {
  const buf = new Buf(0.55);
  [N.A5, N.C6, N.E6].forEach((f, i) => {
    tone(buf, i * 0.07, 0.35, f, 0.28, { attack: 0.004, decay: 0.16, harmonic: 0.2 });
  });
  delay(buf, 0.12, 0.25, 0.2);
  normalize(buf, 0.6);
  writeWav("sfx_star", buf);
}

function complete() {
  const buf = new Buf(2.4);
  const seq = [N.C4, N.E4, N.G4, N.C5, N.E5, N.G5, N.C6];
  seq.forEach((f, i) => {
    tone(buf, i * 0.11, 1.4 - i * 0.12, f, 0.26, { attack: 0.008, decay: 0.4, harmonic: 0.4 });
  });
  tone(buf, 0.66, 1.4, N.C3, 0.22, { attack: 0.02, decay: 0.7, harmonic: 0.1 });
  delay(buf, 0.24, 0.3, 0.24);
  normalize(buf, 0.72);
  writeWav("sfx_complete", buf);
}

function unlock() {
  const buf = new Buf(0.9);
  [N.G4, N.C5, N.E5, N.G5].forEach((f, i) => {
    tone(buf, i * 0.06, 0.7, f, 0.25, { attack: 0.006, decay: 0.25, harmonic: 0.25 });
  });
  delay(buf, 0.15, 0.24, 0.2);
  normalize(buf, 0.6);
  writeWav("sfx_unlock", buf);
}

function pause() {
  const buf = new Buf(0.4);
  tone(buf, 0, 0.3, N.C5, 0.28, { attack: 0.006, decay: 0.18, harmonic: 0.15, bend: -0.05 });
  tone(buf, 0.06, 0.3, N.G4, 0.22, { attack: 0.006, decay: 0.18, harmonic: 0.15 });
  lowpass(buf, 3200);
  normalize(buf, 0.55);
  writeWav("sfx_pause", buf);
}

function fail() {
  const buf = new Buf(1.1);
  [N.G4, N.E4, N.C4].forEach((f, i) => {
    tone(buf, i * 0.16, 0.7, f, 0.28, { attack: 0.01, decay: 0.3, harmonic: 0.3, bend: -0.03 });
  });
  lowpass(buf, 2600);
  normalize(buf, 0.6);
  writeWav("sfx_fail", buf);
}

console.log("Synthesizing original audio…");
menuMusic();
gameplayMusic();
click();
draw();
connect();
error();
success();
star();
complete();
unlock();
pause();
fail();
console.log("Audio complete.");
