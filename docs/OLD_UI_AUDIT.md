# Old UI Audit — Line Puzzle 3D

Date: 22 November 2026
Project audited: `D:\Godot\Line_Puzzle_Godot`
Backup created: `D:\Godot\_backup_LinePuzzle_Godot_final` (333 files, excludes
regenerable `.godot/` import cache and `build/` artifacts).

## 1. Actual project entry points

| Item | Path |
| --- | --- |
| Main scene | `res://scenes/splash/splash.tscn` (`project.godot → run/main_scene`) |
| Splash | `res://scenes/splash/splash.tscn` |
| Main menu | `res://scenes/menu/main_menu.tscn` |
| Level select | `res://scenes/level_select/level_select.tscn` |
| Gameplay (all levels) | `res://scenes/gameplay/gameplay.tscn` |
| Level data | `res://resources/levels/levels.json` (200 levels) |
| Settings | `res://scenes/settings/settings.tscn` |
| Victory | `res://scenes/victory/victory.tscn` |
| Failure | `res://scenes/failure/failure.tscn` |
| Pause | `res://scenes/pause/pause.tscn` |
| How to play | `res://scenes/how_to_play/how_to_play.tscn` |
| Level info | `res://scenes/level_info/level_info.tscn` |
| Loading | `res://scenes/loading/loading.tscn` |
| Confirm dialog | `res://scenes/dialogs/confirm_dialog.tscn` |
| Drawing system | `res://scripts/gameplay/drawing_board.gd`, `mesh_builder.gd`, `board_camera.gd` |
| Puzzle validation | `res://scripts/puzzle/puzzle_session.gd`, `level_data.gd` |

## 2. Old UI that was replaced

The pre-redesign UI lived in the backup copy
`D:\Godot\_backup_godot_pre_redesign`. It is **not** referenced by the active
project. The following active files are the replacement implementation:

### Scenes replaced (old dark/neon screens → reference-matched screens)

| Screen | Active scene | Notes |
| --- | --- | --- |
| Splash | `scenes/splash/splash.tscn` | Golden sunny background, code-drawn logo, notebook cards, pencil, loading bar |
| Main menu | `scenes/menu/main_menu.tscn` | Pastel gradient, logo, hero cards, PLAY/LEVELS/SETTINGS/HOW TO PLAY |
| Level select | `scenes/level_select/level_select.tscn` | Cream tier headers, pastel cards, stars, locks, current-level ring |
| Gameplay | `scenes/gameplay/gameplay.tscn` | Cream HUD, green circle, coin badge, target card, notebook paper, pencil |
| Victory | `scenes/victory/victory.tscn` | Pastel celebration gradient, crown, +coins, stars, green circle next |
| Failure | `scenes/failure/failure.tscn` | Cream panel, tilted pencil, retry/hint/levels |
| Pause | `scenes/pause/pause.tscn` | Cream panel over pastel, no dark overlay |
| Settings | `scenes/settings/settings.tscn` | Cream cards, green toggles, gold sliders, quality, reset |

### Scripts replaced

| Script | Role |
| --- | --- |
| `scripts/ui/ui_theme.gd` | Palette `#FFB900 #FF9200 #65D80A #F52E22 #08A8E8 #FFF0C9 #F8FFFF #68C8F3 #987BE8 #172B38`, Fredoka/Baloo typography, styleboxes |
| `scripts/ui/background.gd` | Sunny / rainbow / celebrate / paper gradient washes + sparkles |
| `scripts/ui/game_logo.gd` | **Real code-drawn logo** (extrusion, outline, gloss) — not plain Label text |
| `scripts/ui/game_button.gd` | Chunky cartoon buttons, circle variant, press animation |
| `scripts/ui/main_menu.gd` | Menu wiring |
| `scripts/ui/splash.gd` | Splash entrance + loading |
| `scripts/ui/level_select.gd` | Level grid + tiers |
| `scripts/ui/level_card.gd` | Cream level cards |
| `scripts/ui/settings_screen.gd` | Persistent settings |
| `scripts/ui/victory_screen.gd` | Victory flow |
| `scripts/ui/failure_screen.gd` | Failure flow |
| `scripts/ui/pause_menu.gd` | Pause flow |
| `scripts/ui/target_preview.gd` | White target drawing card |
| `scripts/ui/menu_showcase.gd` | 3D notebook + pencil hero |
| `scripts/ui/star_row.gd` | Gold star row |
| `scripts/ui/coin_badge.gd` | Gold coin HUD badge |
| `scripts/ui/crown_icon.gd` | Procedural golden crown |
| `scripts/ui/confetti.gd` | Victory confetti |
| `scripts/ui/how_to_play.gd` | How-to-play screen |
| `scripts/ui/level_info.gd` | Level info card |
| `scripts/ui/loading_screen.gd` | Loading screen |
| `scripts/ui/confirm_dialog.gd` | Confirm dialog |

### New supporting scenes (reusable, not duplicates)

`scenes/how_to_play/`, `scenes/level_info/`, `scenes/loading/`,
`scenes/dialogs/confirm_dialog.tscn`, plus the shared components under
`scenes/components/`.

## 3. Duplicate / orphan check

- No old scene is referenced by `project.godot` or by any active scene.
- The only other copies of old UI are in `_backup_godot_pre_redesign` and the
  read-only `_redesign_backup_*` folders — outside the active project.
- The older isolated `D:\Godot\Line_Puzzle_Redesign` copy is **not** the
  project used for the shipped APK.

## 4. Main-scene confirmation

```
[application]
run/main_scene="res://scenes/splash/splash.tscn"
```

The active flow is: **Splash → Main Menu → Level Select / Level Info →
Gameplay → Victory / Failure / Pause → Settings / How To Play**.

## 5. Verification

- Headless suite: **11,188 checks, 0 failures — PASS**.
- All screens rendered at 540×960 (`tests/artifacts/`) and compared to the four
  reference images; splash, menu, gameplay, victory, level select and settings
  match the reference design language.
- Debug APK rebuilt from this project (package `com.salam.linedrawpuzzle3d`).

## 6. Second pass — skills and gap closure (23 Nov 2026)

**Skills installed:** `awesome-gamedev-agent-skills` cloned to
`D:\Godot\tools\gamedev-skills` and the relevant skills copied to
`D:\Godot\.opencode\skills` (`godot-gdscript`, `godot-nodes-scenes`,
`godot-signals-groups`, `godot-ui-control`, `godot-animation`,
`godot-3d-essentials`, `godot-shaders`, `godot-resources`, `godot-audio`,
`godot-gdscript-headless-testing`, `godot-export`, `game-ui-ux`, `game-feel`,
`create-game-assets`, `performance-optimization`, `save-systems`,
`audio-design`, `puzzle`, `router`). OpenCode discovers project skills from
`.opencode/skills` at the workspace root.

**Active files changed in this pass (no new duplicate scenes):**

| File | Change |
| --- | --- |
| `project.godot` | 3D MSAA 2× → 4×; light cream clear colour |
| `scripts/gameplay/gameplay.gd` | removed tan table slab; instruction copy; victory/failure HOME routing |
| `scripts/gameplay/board_camera.gd` | 74° elevation, 1.16 fit, lower board |
| `scripts/gameplay/drawing_board.gd` | board-relative pencil scale, no hard pencil shadow, softer ruling |
| `scenes/gameplay/gameplay.tscn` | HUD spacing, smaller target card, new instruction text |
| `scenes/victory/victory.tscn`, `scripts/ui/victory_screen.gd` | added HOME |
| `scenes/failure/failure.tscn`, `scripts/ui/failure_screen.gd` | added HOME |
| `scripts/ui/menu_showcase.gd`, `scenes/splash/splash.tscn` | zoom-out so the eraser and tip are framed |
| `tools/capture_screens.gd` | captures Level 1 and Level 2 gameplay |

**Verification:** 11,188 checks / 0 failures, exit code 0; screens rendered at
540×960, 720×1055 and 480×1040 (20:9); APK rebuilt and signature/package
re-checked.
