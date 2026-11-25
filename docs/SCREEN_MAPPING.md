# Screen Mapping — LINE PUZZLE 3D

Every screen, its scene path, the reference it derives from, its composition and
its live interactions. All buttons listed here are wired; none are decorative.

Routing is handled by `SceneManager` (`scripts/managers/scene_manager.gd`):
`splash → menu → level_select / gameplay / settings / how_to_play`, with
`gameplay` hosting the `pause`, `victory` and `failure` overlays.

---

## 1. Splash — `scenes/splash/splash.tscn`

**Reference:** 1 (logo + key art)
**Script:** `scripts/ui/splash.gd`

| Zone | Content |
| --- | --- |
| Background | `sunny` shader: gold mesh gradient, radial glow, fanned rays, sparkles |
| Top third | `GameLogo` (LINE / PUZZLE / 3D) with pop-in |
| Under logo | `Draw the Line. Solve the Puzzle!` white outlined |
| Middle | Real 3D hero: three notebook cards (green square, yellow V + blue bar, red B) and the giant pencil |
| Bottom | `BUILDING PUZZLES` + green progress bar |

**Flow:** starts threaded preloads of menu and gameplay, animates progress to
0.82, waits for both scenes, fills to 1.0 and routes to the menu. Back button
quits.

---

## 2. Main menu — `scenes/menu/main_menu.tscn`

**Reference:** 1 identity + 2/4 pastel backdrop
**Script:** `scripts/ui/main_menu.gd`

- Pastel gradient background (`#6FB4F4 → #C7A3EE → #FFB273 → #F797BE`).
- Top bar: star chip on the left, music and sound toggle circles on the right.
- Centred `GameLogo` and tagline.
- 3D showcase: same hero cards + floating pencil.
- Bottom stack: `CONTINUE · LEVEL n`, large green **PLAY**, cream **LEVELS** and
  **SETTINGS**, cream **HOW TO PLAY**, stats chip.

**Interactions:** PLAY starts `GameManager.continue_level_id()`; LEVELS opens the
grid; SETTINGS opens settings; HOW TO PLAY opens the tutorial; toggles flip and
persist music/SFX; Android back quits.

---

## 3. Level select — `scenes/level_select/level_select.tscn`

**Reference:** extended language (pastel + cream + colourful cards)
**Script:** `scripts/ui/level_select.gd`

- Header: green back circle, `LEVELS`, solved counter, star chip, green progress
  bar and a cream encouragement banner.
- Six tier sections (Beginner → Master), each with a cream header chip and a
  4-column grid of 200 cards.
- Cards: pastel tier tint, coloured number, 3-star row, lock for locked levels,
  green ring + pulse for the current level.
- Footer hint and scrolling with the current card revealed on entry.

**Interactions:** tapping an unlocked card opens `level_info`; locked cards play
an error and do not open. The info sheet starts the level. Android back returns
to the menu.

---

## 4. Gameplay — `scenes/gameplay/gameplay.tscn`

**Reference:** 2 and 4 (highest priority)
**Scripts:** `scripts/gameplay/gameplay.gd`, `drawing_board.gd`,
`board_camera.gd`, `prop_factory.gd`, `mesh_builder.gd`

| Area | Implementation |
| --- | --- |
| Body | Cream 3D environment (`#F7E6BB`), no dark panels |
| Top left | Green circular pause button (white pause icon) |
| Top centre | `LEVEL n` white + navy outline, tier + line count underneath |
| Top right | Gold coin badge with total-star count |
| Target card | 208 px white rounded card, live `TargetPreview` |
| Instruction | `Swipe the Pen to / Drawing` (two lines, white outlined) |
| Workspace | Large notebook page: cream border, white under-sheet, blue-white paper, ruled + vertical + margin lines |
| Drawing | Thick candy tubes with spherical beads, colour cycling green/blue/gold/red |
| Pencil | Full 3D pencil at the drawing tip, eraser up, idle sway and contact shadow |
| Bottom | Toast, progress/stray chip, RETRY / HINT / UNDO |

**Real interactions**

- Finger/mouse drag walks the brush cell-by-cell; diagonals are supported.
- Re-drawing an edge erases it.
- Stray edges add to the stray budget; exceeding it opens failure.
- Every solution edge completed opens victory and saves progress/stars.
- HINT adds one target edge (caps stars at two); UNDO removes the last edge;
  RETRY clears the board; pause opens the overlay.
- The camera fits any board size with margins, softly sways, shakes on strays,
  zooms on success. Android back opens pause.

---

## 5. Victory — `scenes/victory/victory.tscn`

**Reference:** 3
**Script:** `scripts/ui/victory_screen.gd`

- Celebration pastel gradient (blue → pink → lavender → peach) with confetti.
- `LEVEL COMPLETE` outlined heading.
- Procedural cartoon crown.
- Cream reward card with an orange lip:
  - repeated `LEVEL COMPLETE` heading,
  - tier + level subtitle,
  - animated 3-star row (staggered reveal + star SFX),
  - message (“Flawless line work!” etc.),
  - `+15` coins (5 per star) with a gold coin badge,
  - moves/time chip,
  - large green circular NEXT arrow,
  - cream REPLAY and LEVELS pills.
- Pop-in animation (alpha + 0.86 → 1 scale).

**Interactions:** NEXT starts the next level (hidden on the final level, where
REPLAY expands); REPLAY restarts the level; LEVELS returns to the grid.

---

## 6. Pause — `scenes/pause/pause.tscn`

**Reference:** extended language (cream panel over pastel)
**Script:** `scripts/ui/pause_menu.gd`

- Pastel backdrop + cream translucent dim (never dark).
- Cream rounded panel: `PAUSED`, close circle, blurb.
- Music/SFX volume sliders and green toggles.
- Green RESUME, cream RESTART LEVEL, LEVELS and HOME.
- HOME asks for confirmation before leaving.
- Pauses the scene tree; resumes on close or Android back.

---

## 7. Failure — `scenes/failure/failure.tscn`

**Reference:** extended language (friendly cartoon)
**Script:** `scripts/ui/failure_screen.gd`

- Pastel backdrop; cream panel with a tilted pencil illustration.
- `ALMOST!`, explanation of the stray-line budget, a tip.
- Orange TRY AGAIN, cream RESET WITH A HINT, ghost BACK TO LEVELS.
- Panel wobbles apologetically on entry.
- RESET WITH A HINT clears the board, grants one hint and closes the overlay so
  the player continues immediately.

---

## 8. Settings — `scenes/settings/settings.tscn`

**Reference:** not shown; same design language
**Script:** `scripts/ui/settings_screen.gd`

- Pastel gradient, green back circle, `SETTINGS` outlined heading.
- Cream cards: AUDIO (music/SFX volume + green toggles), FEEDBACK (vibration),
  GRAPHICS QUALITY (Low/Medium/High with a live description), LANGUAGE readiness,
  PROGRESS (summary + red RESET PROGRESS with confirmation).
- All values persist through `SettingsManager` → `SaveManager`.
- Android back returns to the menu.

---

## 9. Supporting screens

| Screen | Scene | Reference mapping |
| --- | --- | --- |
| Loading | `scenes/loading/loading.tscn` | pastel + cream card + green progress |
| How to play | `scenes/how_to_play/how_to_play.tscn` | cream cards, outlined heading, illustrated steps |
| Level info | `scenes/level_info/level_info.tscn` | cream sheet with target preview and green play |
| Confirm dialog | `scenes/dialogs/confirm_dialog.tscn` | cream modal, green/cream actions |

---

## 10. Responsive + Android behaviour

- Base canvas 720 × 1280, `canvas_items` stretch, `expand` aspect: 720p, 1080p
  and tall 1080 × 2340 phones all keep the same proportions with extra vertical
  room absorbed by backgrounds.
- Safe-area insets are applied to the top bar, bottom dock, headers and footers
  through `UITheme.apply_safe_area()`.
- All interactive controls are ≥ 64 design px.
- Orientation is locked to portrait; screen stays awake during play.
- Android back: splash quits, gameplay opens pause, pause resumes, level select
  and settings return to menu, overlays close themselves.
- Quality presets control shadows, the extra fill light and particle counts.

---

## 11. Verification hooks

- `tools/capture_screens.gd` renders every screen to `tests/artifacts/` at
  540 × 960 for visual comparison with the reference images.
- `tests/test_suite.gd` builds/instantiates every scene, exercises menu toggles,
  pause confirmation, level-info play, settings reset, a full gameplay
  completion and the victory overlay, plus 200-level solvability and saves.
