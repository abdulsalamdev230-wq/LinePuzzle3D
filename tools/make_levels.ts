/**
 * Line Puzzle 3D — level compiler / validator.
 *
 * Every level is authored as a *solution trail* (an ordered walk of adjacent grid
 * cells). The target drawing is the set of unique edges that trail visits. This
 * guarantees two things by construction:
 *   - the drawing is solvable from the brush start (the authored trail is a solution)
 *   - the exact-set completion rule from the original Unity game can be satisfied
 *
 * 200 levels are produced: a hand-authored set of recognisable motifs (frames,
 * spirals, serpentines, hearts, crowns, stairs) plus deterministic, seeded
 * "doodle" trails that fill the mid/late game. Every trail is unique, every
 * drawing is compiled and validated, and the whole set is sorted by line count
 * so difficulty rises steadily.
 *
 * Run: bun tools/make_levels.ts
 */
import { writeFileSync, mkdirSync } from "node:fs";

type Pt = [number, number];

interface LevelSpec {
  name: string;
  grid: [number, number];
  path: string;
}

interface Edge { a: Pt; b: Pt }

// --------------------------------------------------------------- hand motifs
const SPECS: LevelSpec[] = [
  // Tutorial shapes (small, easy to read).
  { name: "First Line", grid: [3, 3], path: "0,1 1,1 2,1" },
  { name: "Valley", grid: [3, 3], path: "0,2 1,1 2,2" },
  { name: "Tiny Triangle", grid: [3, 3], path: "0,0 1,0 1,1 2,1" },
  { name: "Little L", grid: [3, 3], path: "0,0 1,0 2,0 2,1 2,2" },
  { name: "Stair Up", grid: [3, 3], path: "0,0 1,0 1,1 2,1 2,2" },
  { name: "Little Square", grid: [3, 3], path: "0,0 1,0 1,1 0,1 0,0" },
  { name: "Diamond", grid: [3, 3], path: "1,0 2,1 1,2 0,1 1,0" },
  { name: "Corner Hook", grid: [3, 3], path: "0,2 0,1 1,1 2,1 2,2" },
  { name: "Wiggle", grid: [3, 3], path: "0,0 1,0 0,1 1,1 0,2" },
  { name: "Tiny Spiral", grid: [3, 3], path: "0,0 1,0 2,0 2,1 2,2 1,2 0,2 0,1" },

  // Beginner / early easy drawings.
  { name: "River Bend", grid: [4, 4], path: "0,1 1,1 1,2 2,2 3,2 3,1 2,1" },
  { name: "Wide Zig", grid: [4, 4], path: "0,0 1,0 2,1 3,1 2,2 3,3" },
  { name: "Twin Wave", grid: [4, 4], path: "0,0 1,1 2,0 3,1 3,2 2,3 1,2 0,3" },
  { name: "Woven", grid: [4, 4], path: "0,0 1,0 0,1 1,1 0,2 1,2" },
  { name: "Spiral Four", grid: [4, 4], path: "0,0 1,0 2,0 3,0 3,1 3,2 2,2 1,2 1,1" },
  { name: "Square Tail", grid: [4, 4], path: "0,0 1,0 1,1 0,1 0,0 1,1 2,2 3,3" },
  { name: "Hook Drop", grid: [4, 4], path: "3,0 3,1 2,1 2,0 1,0 0,0 0,1 1,2 2,3" },
  { name: "Hex Ring", grid: [4, 4], path: "0,1 1,0 2,1 3,2 2,3 1,2 0,1" },
  { name: "Bow", grid: [4, 4], path: "0,0 1,1 2,0 2,1 1,1 0,2" },
  { name: "Maze Step", grid: [4, 4], path: "0,3 0,2 1,2 1,3 2,3 2,2 3,2 3,1 2,1" },
  { name: "Lightning", grid: [4, 4], path: "0,0 1,0 2,1 1,1 2,2 2,3 1,3 0,2" },
  { name: "Labyrinth", grid: [4, 4], path: "0,0 0,1 1,1 2,1 2,0 3,0 3,1 3,2 2,2 1,2 0,2 0,3 1,3 2,3 3,3" },
  { name: "Big Outline", grid: [4, 4], path: "0,0 1,0 2,0 3,0 3,1 3,2 3,3 2,3 1,3 0,3 0,2 0,1" },

  // Medium motifs.
  { name: "Heart", grid: [5, 5], path: "1,0 2,1 3,0 4,1 3,2 2,3 1,2 0,1 1,0" },
  { name: "Crown Big", grid: [5, 5], path: "0,2 1,2 2,1 3,2 4,2 4,3 3,3 2,3 1,3 0,3 0,2 1,1 2,0 3,1" },
  { name: "House", grid: [5, 5], path: "0,0 1,0 2,0 3,0 4,0 4,1 4,2 3,3 2,4 1,3 0,2 0,1 0,0" },
  { name: "Keyhole", grid: [5, 5], path: "1,0 2,1 2,2 1,3 0,2 1,2 2,2 3,2 4,3" },
  { name: "Peak", grid: [5, 5], path: "0,4 1,3 2,2 3,3 4,4 3,4 2,4 1,4 0,4" },
  { name: "Compass", grid: [5, 5], path: "0,2 1,2 2,2 3,2 4,2 4,3 3,3 2,3 1,3 0,3 0,2" },
  { name: "Double Arch", grid: [5, 5], path: "0,3 1,3 2,2 3,1 4,2 3,3 2,3 1,2 0,1 1,1 2,1 3,0 4,0" },
  { name: "Double Diamond", grid: [5, 5], path: "0,2 1,1 2,0 3,1 4,2 3,3 2,4 1,3 0,2 1,2 2,2 3,2" },
  { name: "Ribbon", grid: [5, 5], path: "0,1 1,1 2,2 3,2 4,3 3,3 2,3 1,2 0,2 0,1 1,0 2,0 3,0 4,0" },
  { name: "Pocket Maze", grid: [5, 5], path: "0,0 1,0 2,0 2,1 1,1 1,2 2,2 3,2 4,2 4,3 3,3 2,3 2,4 1,4 0,4" },
  { name: "Star Maze", grid: [5, 5], path: "2,0 1,1 0,0 1,0 2,1 3,2 4,3 4,4 3,4 2,4 2,3 3,3 3,2 2,2 1,2" },
  { name: "Nest", grid: [5, 5], path: "0,0 1,0 2,0 3,0 4,0 4,1 4,2 4,3 4,4 3,4 2,4 1,4 0,4 0,3 0,2 0,1 1,1 2,1 3,1 3,2 2,2 1,2 1,3 2,3 3,3" },

  // Large motifs.
  { name: "Twin Towers", grid: [5, 5], path: "0,0 0,1 1,1 1,0 2,0 2,1 3,1 3,0 4,0 4,1 4,2 3,2 2,2 1,2 0,2 0,3 1,3 2,3 3,3 4,3" },
  { name: "Big Spiral", grid: [5, 5], path: "0,0 1,0 2,0 3,0 4,0 4,1 4,2 4,3 4,4 3,4 2,4 1,4 0,4 0,3 0,2 0,1 1,1 2,1 3,1 3,2 3,3 2,3 1,3 1,2 2,2" },
  { name: "Twin Peaks XL", grid: [6, 6], path: "0,0 1,1 2,2 3,1 4,0 5,1 5,2 4,3 3,4 2,5 1,4 0,3 0,2 1,3 2,4 3,3 4,2 5,3" },
  { name: "Double Helix", grid: [6, 6], path: "0,0 1,0 0,1 1,1 0,2 1,2 0,3 1,3 0,4 1,4 0,5 1,5 2,5 2,4 3,4 3,5 4,5 4,4 5,4 5,5" },
  { name: "Zig Maze", grid: [6, 6], path: "0,0 1,1 2,0 3,1 4,0 5,1 5,2 4,3 3,2 2,3 1,2 0,3 0,4 1,5 2,4 3,5 4,4 5,5" },
  { name: "Master Piece", grid: [6, 6], path: "0,0 1,0 2,0 3,0 4,0 5,0 5,1 4,1 4,2 5,2 5,3 4,3 3,3 3,2 2,2 2,1 1,1 1,2 2,3 1,3 1,4 2,4 3,4 3,5 2,5 1,5 0,5 0,4 0,3 0,2 0,1" },
];

// --------------------------------------------------------------- motif builds
function rectangleRing(w: number, h: number): Pt[] {
  const pts: Pt[] = [];
  for (let x = 0; x < w; x++) pts.push([x, 0]);
  for (let y = 1; y < h; y++) pts.push([w - 1, y]);
  for (let x = w - 2; x >= 0; x--) pts.push([x, h - 1]);
  for (let y = h - 2; y >= 1; y--) pts.push([0, y]);
  return pts;
}

function diamondRing(n: number): Pt[] {
  const c = Math.floor(n / 2);
  const pts: Pt[] = [];
  for (let i = 0; i <= c; i++) pts.push([c + i, i]);
  for (let i = 1; i <= c; i++) pts.push([n - 1 - i, c + i]);
  for (let i = 1; i <= c; i++) pts.push([c - i, n - 1 - i]);
  for (let i = 1; i <= c; i++) pts.push([i, c - i]);
  return pts;
}

function squareSpiral(n: number): Pt[] {
  // One continuous inward coil. Each finished ring ends one cell above the
  // inner ring, so stepping right reconnects without repeating an edge.
  const pts: Pt[] = [[0, 0]];
  for (let k = 0; k * 2 < n; k++) {
    const x0 = k, x1 = n - 1 - k, y0 = k, y1 = n - 1 - k;
    for (let x = x0 + 1; x <= x1; x++) pts.push([x, y0]);
    for (let y = y0 + 1; y <= y1; y++) pts.push([x1, y]);
    for (let x = x1 - 1; x >= x0; x--) pts.push([x, y1]);
    for (let y = y1 - 1; y > y0; y--) pts.push([x0, y]);
    if (k + 1 <= x1 - 1 && k + 1 <= y1 - 1) pts.push([k + 1, k + 1]);
  }
  return pts;
}

function serpentine(w: number, h: number): Pt[] {
  const pts: Pt[] = [];
  for (let y = 0; y < h; y++) {
    if (y % 2 === 0) {
      for (let x = 0; x < w; x++) pts.push([x, y]);
    } else {
      for (let x = w - 1; x >= 0; x--) pts.push([x, y]);
    }
  }
  return pts;
}

function staircase(n: number): Pt[] {
  const pts: Pt[] = [];
  for (let i = 0; i < n; i++) {
    pts.push([i, i]);
    if (i + 1 < n) pts.push([i + 1, i]);
  }
  return pts;
}

function chevron(w: number, h: number): Pt[] {
  // Zig-zag down the board with diagonal turns: a braided ribbon.
  const pts: Pt[] = [];
  for (let y = 0; y < h; y++) {
    const row = y % 2 === 0 ? [...Array(w).keys()] : [...Array(w).keys()].reverse();
    for (const x of row) pts.push([x, y]);
  }
  return pts;
}

const motifBuilders: { name: string; w: number; h: number; pts: Pt[] }[] = [];
for (const n of [3, 4, 5, 6]) {
  motifBuilders.push({ name: `Frame ${n}`, w: n, h: n, pts: rectangleRing(n, n) });
}
for (const [w, h] of [[4, 5], [5, 4], [5, 6], [6, 5], [6, 7], [7, 6]]) {
  motifBuilders.push({ name: `Window ${w}x${h}`, w, h, pts: rectangleRing(w, h) });
}
for (const n of [3, 5, 7]) {
  motifBuilders.push({ name: `Gem ${n}`, w: n, h: n, pts: diamondRing(n) });
}
for (const n of [3, 4, 5, 6, 7]) {
  motifBuilders.push({ name: `Coil ${n}`, w: n, h: n, pts: squareSpiral(n) });
}
for (let w = 3; w <= 6; w++) {
  for (let h = 3; h <= 6; h++) {
    motifBuilders.push({ name: `Snake ${w}x${h}`, w, h, pts: serpentine(w, h) });
  }
}
for (const n of [4, 5, 6, 7]) {
  motifBuilders.push({ name: `Steps ${n}`, w: n, h: n, pts: staircase(n) });
}
for (const [w, h] of [[4, 4], [5, 4], [5, 5], [6, 5], [6, 6], [7, 6], [7, 7]]) {
  motifBuilders.push({ name: `Braids ${w}x${h}`, w, h, pts: chevron(w, h) });
}

const keyOfEdge = (a: Pt, b: Pt): string => {
  const ka = `${a[0]},${a[1]}`;
  const kb = `${b[0]},${b[1]}`;
  return ka < kb ? `${ka}|${kb}` : `${kb}|${ka}`;
};

function parsePath(s: string): Pt[] {
  return s.trim().split(/\s+/).map((tok) => {
    const [x, y] = tok.split(",").map(Number);
    return [x, y] as Pt;
  });
}

function validate(name: string, w: number, h: number, path: Pt[], index: number): Edge[] {
  const fail = (msg: string): never => {
    throw new Error(`Level ${index + 1} "${name}": ${msg}`);
  };
  if (path.length < 2) fail("path needs at least two cells");
  for (const [x, y] of path) {
    if (x < 0 || y < 0 || x >= w || y >= h) fail(`cell ${x},${y} outside ${w}x${h} grid`);
  }
  const seen = new Set<string>();
  const edges: Edge[] = [];
  for (let i = 1; i < path.length; i++) {
    const a = path[i - 1];
    const b = path[i];
    const dx = Math.abs(a[0] - b[0]);
    const dy = Math.abs(a[1] - b[1]);
    if (!(dx <= 1 && dy <= 1) || (dx === 0 && dy === 0)) {
      fail(`non-adjacent step ${a} -> ${b}`);
    }
    const k = keyOfEdge(a, b);
    if (seen.has(k)) fail(`edge ${a}-${b} is traversed twice (would cancel in game)`);
    seen.add(k);
    edges.push({ a, b });
  }
  if (edges.length < 2) fail("needs at least 2 edges");
  return edges;
}

// ------------------------------------------------------- deterministic trails
function mulberry32(seed: number): () => number {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function edgeKeyPt(a: Pt, b: Pt): string {
  return keyOfEdge(a, b);
}

function generateTrail(w: number, h: number, target: number, seed: number): Pt[] | null {
  const rng = mulberry32(seed);
  let x = Math.floor(rng() * w);
  let y = Math.floor(rng() * h);
  const path: Pt[] = [[x, y]];
  const used = new Set<string>();
  let dx = 0;
  let dy = 0;
  let guard = 0;
  const maxGuard = target * 120 + 400;

  const optionsFor = (cx: number, cy: number): { nx: number; ny: number; score: number; ddx: number; ddy: number }[] => {
    const out: { nx: number; ny: number; score: number; ddx: number; ddy: number }[] = [];
    for (let ddx = -1; ddx <= 1; ddx++) {
      for (let ddy = -1; ddy <= 1; ddy++) {
        if (ddx === 0 && ddy === 0) continue;
        const nx = cx + ddx;
        const ny = cy + ddy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        if (used.has(edgeKeyPt([cx, cy], [nx, ny]))) continue;
        let score = rng() * 0.85;
        // Momentum: doodles read as flowing strokes, not static noise.
        if (dx !== 0 || dy !== 0) {
          if (ddx === dx && ddy === dy) score += 1.5;
          else if (ddx * dx + ddy * dy >= 0) score += 0.42;
          else score -= 0.75;
        }
        // Prefer moves that keep future options open.
        let open = 0;
        for (let ax = -1; ax <= 1; ax++) {
          for (let ay = -1; ay <= 1; ay++) {
            if (ax === 0 && ay === 0) continue;
            const ex = nx + ax;
            const ey = ny + ay;
            if (ex < 0 || ey < 0 || ex >= w || ey >= h) continue;
            if (!used.has(edgeKeyPt([nx, ny], [ex, ey]))) open++;
          }
        }
        // Also avoid cutting the walk off from unvisited edges: corner cells are cheaper.
        if (open <= 1) score -= 0.9;
        else if (open <= 2) score -= 0.25;
        out.push({ nx, ny, score, ddx, ddy });
      }
    }
    return out;
  };

  while (used.size < target && guard < maxGuard) {
    guard++;
    const opts = optionsFor(x, y);
    if (opts.length === 0) return null;
    opts.sort((a, b) => b.score - a.score);
    const pick = opts[0];
    used.add(edgeKeyPt([x, y], [pick.nx, pick.ny]));
    path.push([pick.nx, pick.ny]);
    dx = pick.ddx;
    dy = pick.ddy;
    x = pick.nx;
    y = pick.ny;
  }
  if (used.size < target) return null;
  return path;
}

// --------------------------------------------------------------- assemble
const candidates: { name: string; grid: [number, number]; path: Pt[] }[] = [];
const namesUsed = new Set<string>();
const signatures = new Set<string>();

function addCandidate(name: string, grid: [number, number], path: Pt[]): void {
  const w = grid[0];
  const h = grid[1];
  const edges = validate(name, w, h, path, candidates.length);
  const sig = `${w}x${h}:` + edges.map((e) => keyOfEdge(e.a, e.b)).sort().join(";");
  if (signatures.has(sig)) return;
  signatures.add(sig);
  let uniqueName = name;
  let n = 2;
  while (namesUsed.has(uniqueName)) uniqueName = `${name} ${n++}`;
  namesUsed.add(uniqueName);
  candidates.push({ name: uniqueName, grid, path });
}

// 1) Hand-authored drawings.
for (const spec of SPECS) {
  addCandidate(spec.name, spec.grid, parsePath(spec.path));
}

// 2) Programmatic motifs (rings, spirals, serpentines, staircases, braids).
for (const m of motifBuilders) {
  addCandidate(m.name, [m.w, m.h], m.pts);
}

// 3) Seeded doodle trails spread across the difficulty curve.
const adjectives = [
  "Sunny", "Candy", "Paper", "Cocoa", "Mint", "Coral", "Golden", "Sleepy", "Happy", "Wiggly",
  "Breezy", "Doodle", "Marble", "Velvet", "Lucky", "Tiny", "Bold", "Cozy", "Jelly", "Puzzle",
];
const nouns = [
  "Loop", "Trail", "Snake", "Ribbon", "Squiggle", "Path", "Zigzag", "Twist", "Knot", "Swing",
  "Dash", "Curve", "Wiggle", "Spiral", "Line", "Track", "Hop", "Turn", "Bend", "Doodle",
];
let nameCursor = 0;
function nextName(): string {
  const adjective = adjectives[nameCursor % adjectives.length];
  const noun = nouns[Math.floor(nameCursor / adjectives.length) % nouns.length];
  nameCursor++;
  return `${adjective} ${noun}`;
}

const TARGETS: number[] = [];
for (let t = 2; t <= 46; t++) {
  TARGETS.push(t, t, t, t);
}
const proceduralFailures: number[] = [];
for (const target of TARGETS) {
  const size = Math.max(3, Math.min(8, Math.ceil(Math.sqrt(target)) + 1));
  const wide = target % 2 === 0;
  const w = wide ? size : Math.max(3, size - 1);
  const h = size;
  let added = false;
  for (let attempt = 0; attempt < 40; attempt++) {
    const seed = 9700 + target * 131 + attempt * 7919 + w * 37 + h * 53;
    const before = candidates.length;
    const trail = generateTrail(w, h, target, seed);
    if (trail == null) continue;
    addCandidate(nextName(), [w, h], trail);
    if (candidates.length > before) {
      added = true;
      break;
    }
  }
  if (!added) proceduralFailures.push(target);
}
if (proceduralFailures.length > 0) {
  console.error(`procedural targets with no unique result: ${proceduralFailures.join(",")}`);
}
console.error(`candidates: specs+motifs+procedural = ${candidates.length}`);

// Sort by line count (then board area, then name) for a smooth difficulty curve.
const ordered = [...candidates].sort((a, b) => {
  const ea = validate(a.name, a.grid[0], a.grid[1], a.path, 0).length;
  const eb = validate(b.name, b.grid[0], b.grid[1], b.path, 0).length;
  if (ea !== eb) return ea - eb;
  const aa = a.grid[0] * a.grid[1];
  const ab = b.grid[0] * b.grid[1];
  if (aa !== ab) return aa - ab;
  return a.name.localeCompare(b.name);
});

if (ordered.length < 200) {
  throw new Error(`not enough unique candidates: ${ordered.length}`);
}
// Take 200 levels evenly across the sorted pool so the final puzzle is as hard
// as the hardest candidate (not just the 200 easiest).
const selected = ordered.length <= 200
  ? ordered
  : Array.from({ length: 200 }, (_, i) => ordered[Math.round((i * (ordered.length - 1)) / 199)]);

const tierForId = (id: number): string => {
  if (id <= 20) return "beginner";
  if (id <= 50) return "easy";
  if (id <= 100) return "medium";
  if (id <= 150) return "hard";
  if (id <= 180) return "expert";
  return "master";
};

const levels = selected.map((spec, i) => {
  const id = i + 1;
  const tier = tierForId(id);
  const edges = validate(spec.name, spec.grid[0], spec.grid[1], spec.path, i);
  const extraSlack = tier === "beginner" || tier === "easy" ? 3 : 2;
  return {
    id,
    name: spec.name,
    tier,
    grid: { w: spec.grid[0], h: spec.grid[1] },
    start: spec.path[0],
    edges,
    solution: spec.path,
    wrong_limit: extraSlack,
  };
});

// Integrity: unique drawings, 200 levels, exactly 200 ids, tier ranges.
if (levels.length !== 200) throw new Error(`expected 200 levels, got ${levels.length}`);
const finalSignatures = new Set<string>();
for (const lvl of levels) {
  const sig = lvl.grid.w + "x" + lvl.grid.h + ":" + lvl.edges.map((e) => keyOfEdge(e.a, e.b)).sort().join(";");
  if (finalSignatures.has(sig)) throw new Error(`duplicate drawing in level ${lvl.id}`);
  finalSignatures.add(sig);
}
let previous = 0;
for (const lvl of levels) {
  if (lvl.edges.length < previous) throw new Error(`difficulty regresses at level ${lvl.id}`);
  previous = lvl.edges.length;
}
const expected: Record<string, [number, number]> = {
  beginner: [1, 20],
  easy: [21, 50],
  medium: [51, 100],
  hard: [101, 150],
  expert: [151, 180],
  master: [181, 200],
};
for (const [tier, [from, to]] of Object.entries(expected)) {
  for (let id = from; id <= to; id++) {
    if (levels[id - 1].tier !== tier) throw new Error(`level ${id} should be ${tier}`);
  }
}

const out = {
  version: 1,
  game: "Line Puzzle 3D",
  generated_by: "tools/make_levels.ts",
  levels,
};
mkdirSync("resources/levels", { recursive: true });
writeFileSync("resources/levels/levels.json", JSON.stringify(out, null, 1));

// Human-readable list for documentation / QA.
const tierNames = ["beginner", "easy", "medium", "hard", "expert", "master"];
const rangeLabel: Record<string, string> = {
  beginner: "1–20", easy: "21–50", medium: "51–100", hard: "101–150", expert: "151–180", master: "181–200",
};
let md = "# Level list\n\nAll 200 levels are compiled from `tools/make_levels.ts` and validated by the\nheadless test suite (every puzzle completes through the real game rules).\n\n| Tier | Levels | Lines |\n| --- | --- | --- |\n";
for (const tier of tierNames) {
  const ls = levels.filter((l) => l.tier === tier);
  const min = Math.min(...ls.map((l) => l.edges.length));
  const max = Math.max(...ls.map((l) => l.edges.length));
  md += `| ${tier[0].toUpperCase() + tier.slice(1)} | ${rangeLabel[tier]} | ${min}–${max} |\n`;
}
md += "\n| # | Name | Tier | Grid | Lines |\n|---|------|------|------|-------|\n";
for (const lvl of levels) {
  md += `| ${lvl.id} | ${lvl.name} | ${lvl.tier[0].toUpperCase() + lvl.tier.slice(1)} | ${lvl.grid.w}×${lvl.grid.h} | ${lvl.edges.length} |\n`;
}
mkdirSync("docs", { recursive: true });
writeFileSync("docs/LEVEL_LIST.md", md);

console.log(`OK: ${levels.length} levels validated and written.`);
for (const tier of tierNames) {
  const ls = levels.filter((l) => l.tier === tier);
  const avg = (ls.reduce((n, l) => n + l.edges.length, 0) / ls.length).toFixed(1);
  console.log(`  ${tier.padEnd(9)} ${String(ls[0].id).padStart(3)}-${String(ls[ls.length - 1].id).padStart(3)}  avg lines ${avg}  avg grid ${(ls.reduce((n, l) => n + l.grid.w * l.grid.h, 0) / ls.length).toFixed(1)}`);
}
