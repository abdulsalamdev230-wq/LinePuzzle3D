# Unity → Godot conversion report

## What was actually available

The workspace contained one file:

```
Line Puzzle 3D - Complete Puzzle Mobile Game Template v1.0 (17 Apr 2025).unitypackage
```

It was unpacked read-only into `Line_Puzzle/_original_unity` and inspected file
by file. The package is a Unity **asset-store template export**, not the full
editable Unity project:

- `Assets/Line Puzzle 3D/Scenes/Game Play.unity` — a single gameplay scene.
- 15 C# scripts, a `Grid` model, ScriptableObject level data, prefabs, materials,
  textures, an FBX/OBJ model, sprites and one font.
- 27 `LevelData*.asset` ScriptableObjects (`LevelData1` … `LevelData27`).
- `ProjectSettings/*.asset` snapshots and `Packages/manifest.json`.
- No `.csproj`, `ProjectVersion.txt`, library, build settings, art source files
  or third-party audio clips.

The linked APK was **not** executed. The Google Drive link requires an
interactive download; no APK was present locally. All behavioural conclusions
below come from the decompiled-as-text C# and the serialized level assets.
The original Unity assets were **not modified**; a byte-identical backup of the
package is in `Line_Puzzle/_backup/`, and the extracted reference stays outside
the Godot project.

## Original mechanic (verified in source)

`LevelDataScriptable`:

```csharp
public int width, height;
public Vector2Int brushStartCoords;
public List<ConnectedLine> completePattern;
```

`ConnectedLine` is an unordered pair of adjacent grid cells.

`SwipeControl_paint`:

- On pointer down/up, compute a swipe angle.
- Quantise into 8 directions (`Up, Down, Left, Right, TopLeft, TopRight,
  BottomLeft, BottomRight`).

`LevelManager_paint.MoveBrush`:

- Move the brush one cell; reject moves outside the grid.
- Toggle the connection behind the brush: if that edge already exists, remove
  it; otherwise add it.
- Track the active edges in `inProgressPattern`.
- When the active edge count equals the target count, compare sets. Success
  requires **exactly** the target edges.
- On success: increment the level, award 15 diamonds, save `CurrentLevel` and
  `TotalDiamonds` in `PlayerPrefs`, and show the completion menu.

`CompleteBoard` renders the target pattern on a second orthographic camera to a
`RenderTexture` (the notepad reference in the UI).

The core loop is therefore **"walk the brush, toggle unit-grid connections,
match the target drawing exactly"** — not freehand vector drawing.

## What was preserved

| Original | Godot remake |
| --- | --- |
| Grid + brush start + edge list level schema | `LevelData` + `levels.json` (same semantics) |
| 8-direction brush movement | Drag/tap brush movement, including diagonals |
| Toggle edge on every step | `PuzzleSession.step` toggles the edge |
| Remove an edge by drawing it again | Preserved |
| Exact-set completion (count + set equality) | Preserved in `PuzzleSession._evaluate` |
| Solution reference shown in a small notepad | `TargetPreview` card with live matched-edge dimming |
| Progress saved across sessions | Versioned JSON save instead of `PlayerPrefs` |
| 27 hand-authored grid drawings | 200 hand-authored and generated, validated drawings |

## What was upgraded

- **200 levels** instead of 27, sorted by line count into six tiers, each
  verified solvable by the game's own rules in the automated suite.
- **Free finger drawing** (drag through cells) in addition to swipe steps;
  tap-anywhere repositioning; input blocked over UI.
- **Undo**, **reset**, and a **hint** that reveals one target edge (with a star
  penalty).
- **Stray-line budget** and a failure screen — the original had no fail state.
- **Stars** (3/2/1) based on hints, resets, stray lines and efficiency.
- **Full Godot scene architecture**: splash, menu, level select, gameplay,
  pause, victory, failure, settings, reusable components.
- **3D presentation**: rounded procedural board, glowing tube lines, soft
  shadows, gradient sky, ambient dust, brush light, particle trail, success
  burst, confetti and animated menu showcase.
- **Audio system** with original synthesized music/SFX, separate buses and
  volume/toggle settings. The original package referenced audio clips that were
  not included, so nothing could be reused.
- **Android readiness**: portrait lock, adaptive icons, safe areas, back
  handling, haptics, quality presets, ARMv7/ARM64 export presets.

## Assets and licensing

- **Original Unity assets:** not redistributed in the Godot project. The
  template's font (`SupplyCenter`) has a permissive readme in the package, but
  it was not reused; the remake uses OFL fonts instead.
- **Fonts:** Fredoka and Nunito, SIL Open Font License, license files included.
- **Audio:** 100% original, synthesized by `tools/make_audio.ts`; no third-party
  samples.
- **Icons:** original SVG icon set drawn for this project; launcher art generated
  for this project.
- **Geometry:** all procedural (no imported models), so no third-party model
  license applies.

## Honest gaps

- The original APK was not run, so subtle feel details (exact swipe threshold,
  UI copy, notepad styling) were inferred from code rather than observed.
- The original template's menu scenes were not part of the package (only the
  gameplay scene), so the remake's menus are new designs rather than ports.
- The original had no failure, stars, hints or level map; those are deliberate
  product upgrades, not conversion claims.
