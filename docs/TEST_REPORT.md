# Test report

**Project:** Line Puzzle 3D (Godot 4.7.2)
**Date:** 22 November 2026
**Build tested:** `build/LinePuzzle3D-debug.apk` (package `com.salam.linedrawpuzzle3d`, version 1.0.0)

## 1. Automated test suite

Command:

```bash
"../Godot_v4.7.2-stable_win64_console.exe" --headless --path . res://tests/test_runner.tscn
```

Result:

```
Checks: 11188   Failures: 0
RESULT: PASS
```

Coverage includes:

| Area | What is asserted |
| --- | --- |
| Level library | 200 levels, sequential ids, six tier counts (20/30/50/50/30/20), unique drawing per level, no duplicate edges, valid grids, start in bounds, trail length = edges + 1 |
| Every level solvable | All 200 puzzles are replayed through the real `PuzzleSession`; each completes with 0 stray lines and 3 stars |
| Puzzle rules | Toggle drawing, zero-length and non-adjacent rejection, undo, reset, stray budget, failure, hint completion |
| Star scoring | Clean solve = 3 stars, hint caps at 2, resets reduce stars |
| Save system | Round-trip, best-score preservation, settings persistence, reset, corrupt-file recovery |
| Theme and assets | Theme builds, fonts, 24 icons, 12 audio files, launcher and adaptive icons |
| Scenes | All 17 screens/components exist, load and instantiate; menu, level select, settings and pause mount without errors |
| UI flows | Pause-home confirmation, settings-reset confirmation, level-info PLAY signal, how-to-play route |
| Gameplay integration | Level 1 completed in the real gameplay scene, victory overlay appears and progress is saved |

No script parse errors or test failures. The engine reports four ObjectDB
instances and two resources still alive at process exit, caused by the test
harness instantiating screens and freeing them at shutdown; the suite exits 0
and gameplay is unaffected. Empty line meshes are now skipped, so the previous
"No vertices were added" engine error no longer appears.

## 2. Project import

```bash
"../Godot_v4.7.2-stable_win64_console.exe" --headless --path . --editor --quit
```

Exit code **0**; all 200 level data entries and scenes imported.

## 3. Android build

```bash
"../Godot_v4.7.2-stable_win64_console.exe" --headless --path . \
  --export-debug "Android Debug" build/LinePuzzle3D-debug.apk
```

Exit code **0**, APK signed with the debug keystore.

Verified with `aapt2 dump badging`:

```
package: name='com.salam.linedrawpuzzle3d' versionCode='1' versionName='1.0.0'
minSdkVersion:'24'
targetSdkVersion:'36'
application-label:'Line Puzzle 3D'
```

Verified with `apksigner verify --print-certs`:

```
Signer #1 certificate DN: CN=Android Debug, O=Android, C=US
```

Artifact: `build/LinePuzzle3D-debug.apk` (58 MB, universal debug build with
ARMv7 and ARM64 libraries). The AAB preset is configured (Gradle build, format
1, target SDK 35) but was **not** exported because a production upload keystore
was not supplied.

## 4. Device testing

`adb devices` reported **no attached device** at the time of the build, so the
APK has not been installed or played on physical hardware. The following remain
for the owner's device pass:

- Install with `adb install -r build/LinePuzzle3D-debug.apk`.
- Verify touch drawing at the board edges and through the HUD-safe area.
- Check pause/resume, back button, audio focus and vibration.
- Measure frame rate on a low-end phone and confirm safe-area layout.
- Confirm saving survives an app kill/restart.

## 5. Reference-redesign verification

All screens were re-rendered after the redesign and compared side by side with
the four reference images.

**Renders inspected** (`tests/artifacts/`, 540×960 desktop harness):

| Screen | Result |
| --- | --- |
| Splash | Golden mesh gradient with rays/sparkles, code-drawn LINE/PUZZLE/3D lockup, three ruled notebook cards, large glossy pencil, loading bar |
| Menu | Pastel gradient, logo + tagline, 3D hero cards/pencil, green PLAY, cream LEVELS/SETTINGS/HOW TO PLAY, star chips |
| Gameplay | Cream body, green circle, outlined level title, coin badge, white target card, two-line `Swipe the Pencil to Solve!`, blue notebook paper with grid, thick candy line, 3D pencil scaled to the board, RETRY/HINT/UNDO |
| Victory | Celebration gradient, outlined heading, procedural crown, wide cream card with orange lip, stars, +15 coins, green circle next |
| Level select | Pastel gradient, cream tier headers, pastel tier cards, gold stars, locks, green current-level ring |
| Settings | Pastel gradient, cream cards, green toggles, gold slider knobs, quality selector, reset flow |
| Pause | Cream panel over pastel, no dark overlay, green resume, cream restart, nav row |
| Failure | Cream panel, tilted pencil, orange retry, cream hint reset, ghost levels |

**Corrected during comparison:**

- First gameplay render had the paper blown out to white and cropped by the
  HUD; the camera fit was widened (×1.22), the board lowered, and the paper
  albedo/ruling darkened to read as blue notebook paper.
- First showcase renders cropped the hero cards; camera position/target and FOV
  were retuned to frame all three sheets and the pencil.
- Circular buttons ignored their larger scene sizes (66 px floor); the floor is
  now respected, so the pause circle is 78 px and victory next circle 96 px.
- The menu continue label used orange on pastel (low contrast) and now uses
  white with the reference outline.
- `3D` in the logo was undersized and has been enlarged; outline/extrusion
  weights were raised to match the reference lockup.

**Responsive checks:** every screen is built on the 720×1280 canvas with
`canvas_items` + `expand`; 432×960, 540×960, 720×1280 and 1080×2340 captures
exist under `tests/artifacts/responsive/`. Safe-area insets are applied to top
bars, bottom docks, headers and footers.

**Not visually verified:** physical-device screenshots (no phone attached) and
the Android system-bar/safe-area rendering on real hardware.

## 8. Verification pass — second QA cycle (23 November 2026)

Seven real bugs were found and fixed directly in the project files. All fixes were
re-verified by re-running the headless suite and rebuilding the APK.

### 8.1 Bugs found and fixed

| # | File | Bug | Fix |
| --- | --- | --- | --- |
| 1 | `project.godot` | `config/quit_on_go_back` was not set, so on Android the default `true` made the system back button quit the app before any screen's `_notification` handler could run — every back guard below was unreachable on device. | Added `config/quit_on_go_back=false` under `[application]`. |
| 2 | `scripts/gameplay/gameplay.gd` | Once back handlers became reachable, pressing back during gameplay was broken: `_open_pause()` ran inside `NOTIFICATION_WM_GO_BACK_REQUEST`, but Godot's `Window::_propagate_window_notification` walks **live** children, so the pause overlay added during the callback received the same back event and immediately resumed — the menu flashed and vanished. | Back now calls `_open_pause.call_deferred()`, so the overlay is created after the notification finishes propagating. Regression test `_test_back_button_pause()` asserts it is not opened synchronously but is opened on the next idle frame. |
| 3 | `scripts/ui/level_select.gd` | Back while the level-info sheet was open closed the whole screen instead of the sheet, because `_notification(NOTIFICATION_WM_GO_BACK_REQUEST)` always called `_go_back()`. | `_notification` now returns early when `_info` is still valid, so back closes the sheet first. |
| 4 | `scripts/ui/level_info.gd` | `_close()` could be invoked twice (close button + back notification), producing a double-free / double tween. | Added a `_closing` guard that short-circuits the second call. |
| 5 | `scripts/ui/settings_screen.gd` | `_ask_reset()` had no duplicate guard and `_notification` always went back, so pressing reset twice stacked two confirm dialogs and back while one was open returned to the menu instead of dismissing it. | Added `_confirm` ref, duplicate guard, `tree_exited` clear, and `_notification` now returns while the dialog is open. |
| 6 | `scripts/ui/pause_menu.gd` | Same double-confirm / back-pass-through defect as settings. | Added `_confirm` ref, duplicate guard, `tree_exited` clear, and `_notification` now returns while the dialog is open. |
| 7 | `scripts/managers/settings_manager.gd` | The default **Medium** quality preset set `MSAA_2X`, and `apply_all()` runs at boot, silently overriding the project's documented 4× setting — the shipped game rendered at 2× MSAA, not the designed 4×. | Medium preset changed to `Viewport.MSAA_4X`; Low stays disabled and High stays 4×. Regression checks added to `_test_theme_and_assets()`. |

A further save-logic defect was corrected:

| # | File | Bug | Fix |
| --- | --- | --- | --- |
| 8 | `scripts/managers/save_manager.gd` | `record_completion()` treated `hints == 0` as "unset" (`int(rec["hints"]) > 0`), so a first clean 0-hint solve was later overwritten by a worse run. | `was_completed` is captured before `completed = true`; once a level has been completed, the stored hint count is the true minimum, including 0. Regression check added to `_test_save_system()`. |

### 8.2 Normalisation, not bugs

Two earlier items in this section were originally logged as bugs but were **not**
real defects after direct probing:

- **`scripts/managers/audio_manager.gd`** — `for i in 2:` and `for i in SFX_POOL_SIZE:`
  are valid integer iteration in Godot 4.7.2 (a probe script prints the expected
  counts). The loops were rewritten to `range(...)` for readability only; the
  autoload loaded and the audio pools built correctly beforehand. (An intermediate
  `for _ in range(...)` edit was a parse error I introduced and immediately
  reverted; `_` is not a legal loop variable name in GDScript.)
- **`scripts/gameplay/drawing_board.gd`** — `_walk_to()`'s original `guard < 24`
  was already sufficient: the largest board is 8×8, and each `_walk_to()` call
  steps at most 7 Chebyshev steps. The guard was raised to `100` purely as a
  defensive ceiling; no level was ever blocked.

### 8.3 Re-verification

- Headless suite: **11,194 checks, 0 failures, exit code 0**, `RESULT: PASS`.
  New regression coverage: back-defers-pause, Low/Medium/High MSAA values, and
  zero-hint best preservation.
- APK rebuilt: `build/LinePuzzle3D-debug.apk`, 59,941,020 bytes, signed with the
  debug keystore (`CN=Android Debug`), copied to
  `C:\Users\SALAM\Desktop\LinePuzzle3D.apk`. `apksigner verify --print-certs`
  passes; `aapt2 dump badging` confirms `com.salam.linedrawpuzzle3d`,
  versionName `1.0.0`, minSdk 24, targetSdk 36.

## 6. Known gaps

See [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md). The most important are the
missing physical-device pass, no release signing key, and no measured frame-rate
profile on target hardware.

## 7. Verification pass — premium redesign closure

Date: 23 November 2026. Skills installed and used: `godot-ui-control`,
`godot-3d-essentials`, `game-ui-ux`, `godot-animation`, `godot-export` (from
`awesome-gamedev-agent-skills`, installed under `D:\Godot\.opencode\skills`).

Changes made in this pass:

- **Anti-aliasing:** `msaa_3d` raised from 2× to **4×**; anisotropic filtering
  stays at 4×; the default clear colour changed from dark navy to cream so no
  dark frame can flash behind the light UI. 2D MSAA was tested but the
  Compatibility (GLES3) renderer reports `2D MSAA is not yet supported for
  GLES3`, so it was removed rather than left as a warning; 2D art is MSDF text
  plus antialiased vector drawing.
- **Gameplay backdrop:** the lit table slab was tinting the screen tan; it was
  removed so the reference cream (`#FFF1CF`) shows exactly.
- **Gameplay framing:** camera elevation raised 64° → 74° (less trapezoid),
  fit tightened 1.22 → 1.16, board nudged down; the top HUD was lifted so the
  tier label no longer sits under the target card's shadow.
- **Instruction copy:** `Swipe the Pen to Drawing` → **`Swipe the Pencil to
  Solve!`**.
- **Pencil:** world-space pencil now scales with the board (`span / 7`, clamped
  0.5–1.15), so Levels 1–2 no longer show a pencil larger than the sheet; the
  pencil's hard cast shadow was disabled (soft contact disc kept) and the disc
  was shrunk.
- **Notebook ruling:** horizontal rules slightly darker, vertical guides
  thinner/lighter.
- **Victory:** added a working **HOME** button next to REPLAY and LEVELS; the
  green circle remains NEXT LEVEL.
- **Failure:** added a working **HOME** button next to BACK TO LEVELS.
- **Splash:** added `camera_distance` to the hero showcase and set 1.14 on the
  splash so the pink eraser is fully framed and the wooden tip meets the red
  card, matching reference 1.

Verification:

- Headless suite: **11,188 checks, 0 failures, exit code 0**.
- Screens rendered at 540×960 (`tests/artifacts/540x960/`), 720×1055
  (`720x1280/`) and a true tall 20:9 viewport 480×1040
  (`tests/artifacts/tall/`), plus gameplay captures for **Level 1** and
  **Level 2**.
- No off-screen clipping, no overlapping HUD, all overlay buttons fit at 540×960
  and 480×1040.
- APK rebuilt after the changes and re-verified with `aapt2`/`apksigner`.
