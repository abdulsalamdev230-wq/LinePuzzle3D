# Level design guide

## Authoring rules

1. A level is a **trail**: an ordered list of cells, each orthogonally or
   diagonally adjacent to the previous one.
2. The target drawing is the set of unique edges on that trail.
3. The trail must not reuse an edge. Reusing an edge would toggle it off in-game,
   so the drawing would not match.
4. The first cell is the brush start.
5. Every level is compiled and validated. The headless suite additionally plays
   every level through the real `PuzzleSession` and asserts completion.

Levels are stored in `resources/levels/levels.json`; adding content never
requires changing gameplay code.

```json
{
  "id": 1, "name": "First Line", "tier": "beginner",
  "grid": { "w": 3, "h": 3 }, "start": [0, 1],
  "edges": [{ "a": [0, 1], "b": [1, 1] }, { "a": [1, 1], "b": [2, 1] }],
  "solution": [[0, 1], [1, 1], [2, 1]],
  "wrong_limit": 3
}
```

Coordinates are `x` right, `y` up in grid space. On the board, `y` maps to `-z`
so the drawing reads correctly from the camera.

## Difficulty curve

All 200 levels are sorted by line count (then board area) and published in six
tiers. Every level's line count is at least as high as the previous level's.

| Tier | Levels | Lines | Average board |
| --- | --- | --- | --- |
| Beginner (tutorial) | 1–20 | 2–5 | 3×3 – 3×4 |
| Easy | 21–50 | 5–10 | 4×4 – 5×5 |
| Medium | 51–100 | 10–19 | 4×4 – 7×7 |
| Hard | 101–150 | 19–32 | 5×5 – 7×7 |
| Expert | 151–180 | 32–41 | 6×6 – 8×8 |
| Master | 181–200 | 41–48 | 7×7 – 8×8 |

Tier also controls line colour, stray-line allowance and visual intensity:
Beginner/Easy allow 3 simultaneous stray lines; Medium and above allow 2.

The full table of all 200 level names, tiers, grids and line counts is in
[LEVEL_LIST.md](LEVEL_LIST.md).

## Adding levels

The level plan is compiled from `tools/make_levels.ts`. Append a spec to
`SPECS` (or add a motif builder), then regenerate and revalidate:

```bash
node tools/make_levels.ts
```

(`bun tools/make_levels.ts` works identically if Bun is installed.) The compiler
rejects invalid trails, duplicate drawings, regressing difficulty and the wrong
level/tier counts, then rewrites `resources/levels/levels.json` and
`docs/LEVEL_LIST.md`.

## Stars

- **3 stars:** no hints, no resets, at most one stray line, efficient move count.
- **2 stars:** at most one hint, few stray lines.
- **1 star:** solved with heavy hint/reset use.

Best stars and best moves/time persist per level.

## Failure

The original game had no fail state. To create tension and give the failure
screen a purpose, each level has a **stray-line budget** (2–3 simultaneous extra
lines). Exceeding it triggers the failure overlay. Stray lines can always be
erased by drawing over them again, and the failure screen offers a free reset +
hint lifeline.
