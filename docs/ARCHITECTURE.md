# Architecture

## Scene graph

```
project.godot
├─ autoloads (order matters)
│   SaveManager      user:// JSON persistence, validation, migration
│   SettingsManager  audio/haptics/quality, reacts to save changes
│   AudioManager     music crossfade + pooled SFX, buses
│   LevelManager     loads levels.json, unlock rules, tier metadata
│   GameManager      active level, run result, session helpers
│   SceneManager     fade/spinner transitions + screen registry
├─ scenes/splash      warm-up + logo animation → menu
├─ scenes/menu        animated shader background + 3D showcase
├─ scenes/level_select tier sections, 200 cards, unlock state
├─ scenes/gameplay    3D board + HUD + overlays
│   ├─ scenes/pause   CanvasLayer overlay, pauses the tree
│   ├─ scenes/victory overlay, stars/confetti
│   └─ scenes/failure overlay, retry/hint
└─ scenes/settings    audio, feedback, quality, language, reset
```

Reusable components: `game_button.tscn`, `level_card.tscn`, `star_row.tscn`,
`target_preview.tscn`, `menu_showcase.tscn`.

## Puzzle data flow

```
levels.json
  → LevelManager (validates + indexes)
    → LevelData (immutable model, target_keys dictionary)
      → PuzzleSession (pure rules, no nodes)
        → DrawingBoard (3D visuals + pointer input)
          → gameplay.gd (HUD, save, overlays)
```

`PuzzleSession` is deliberately free of Godot nodes and rendering, so it can be
unit-tested headlessly. It owns the active edge set, stray edges, hint/undo/reset
bookkeeping, completion/failure signals and star scoring. `DrawingBoard` is the
only class that knows about meshes and rays.

### Level definition

Each level is authored as a **solution trail** — an ordered list of adjacent
cells. The target edge set is the unique edges of that trail. Because the trail
itself is a legal sequence of brush steps, the puzzle is solvable by
construction. The compiler (`tools/make_levels.ts`) rejects non-adjacent steps,
duplicate edges, out-of-bounds cells and duplicate drawings.

Completion requires `active == target` exactly (count + key set), matching the
original Unity behaviour.

## 3D rendering decisions

- **Compatibility renderer** for broad Android GPU support.
- **One board plate** (elliptical `CylinderMesh`) + **one MultiMesh** for all
  tiles (one draw call) + one MultiMesh for cell dots.
- **Lines** are triangular tubes batched into one `ImmediateMesh` per layer
  (solid + additive glow). Rebuilds only when the edge set changes.
- **No post-processing glow** — emissive/additive geometry instead, which is much
  cheaper on mobile.
- **CPUParticles3D** instead of GPU particles for reliable low-end support.
- **Quality presets** control MSAA, shadows, extra lights and particle counts.
- Camera auto-fits any 4:3 → 20:9 portrait viewport using the vertical/horizontal
  FOV and board span.

## Input

`DrawingBoard._unhandled_input` receives only events not consumed by the HUD.
- Mobile: `InputEventScreenTouch` / `InputEventScreenDrag`.
- Desktop: mouse button/motion.
- `_input` acts as a safety net to end a drag if a UI control eats the release.
- Screen position is ray-cast onto the board plane; the hit is snapped to a cell.
- Drag movement walks the grid one cell at a time (max 24 steps per event) so
  fast swipes do not skip edges. Each step toggles that connection.
- Tapping a non-adjacent cell repositions the brush without drawing.

## Save format (`user://line_puzzle_3d_save.json`)

```json
{
  "version": 2,
  "created_at": 0,
  "updated_at": 0,
  "levels": {
    "12": {
      "completed": true,
      "stars": 3,
      "best_moves": 9,
      "best_time": 21.4,
      "hints": 0,
      "attempts": 2,
      "completed_at": 0
    }
  },
  "settings": {
    "music_volume": 0.6, "sfx_volume": 0.8,
    "music_enabled": true, "sfx_enabled": true,
    "vibration": true, "quality": 1, "language": "en"
  },
  "stats": { "total_moves": 0, "total_hints": 0, "total_play_time": 0.0 }
}
```

Writes go to a temp file, the previous save is copied to `.bak`, then the temp is
renamed. Loading validates types, clamps values and recovers from `.bak` when the
main file is malformed. Progress is additive; updates never wipe unknown future
fields blindly (the loader merges known keys).

## Visual design system

`UITheme` (static) owns palette, type scale, fonts, styleboxes, icons and safe
area insets. `GameButton` derives six variants from it; screens only set variant,
accent and icon. This keeps every screen consistent and removes duplicated style
code.

## Android specifics

- Portrait locked in project settings; canvas stretch `canvas_items` + `expand`
  for tall phones and tablets.
- Safe-area insets applied to header/footer margins.
- Back button handled per screen (`NOTIFICATION_WM_GO_BACK_REQUEST`); pause owns
  back while open.
- Haptics go through `SettingsManager.vibrate` and are disabled off-device.
- Screen kept awake during play.
