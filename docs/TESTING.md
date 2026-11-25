# Testing report

## Automated suite

Command:

```bash
godot --headless --path . res://tests/test_runner.tscn
```

Result at time of writing (Godot 4.7.2 stable, Windows):

```
Checks: 1909   Failures: 0
RESULT: PASS
```

Coverage:

| Area | What is asserted |
| --- | --- |
| Level library | 200 levels, sequential ids, tier counts 20/30/50/50/30/20, unique drawings, valid grids, start in bounds, trail length equals edge count + 1 |
| Solvability | every level is played step-by-step through `PuzzleSession` and must emit completion, zero strays, full matched count, 3 stars |
| Rules | toggling, zero-length and non-adjacent rejection, undo, stray-line detection and erasure, stray-budget failure, reset counting, hints, hint completion |
| Stars | clean 3 stars, hint caps at 2, repeated resets reduce reward |
| Saves | creation, progress recording, best-result preservation, settings persistence, reset, corrupt-file recovery, backup merge |
| Assets | theme builds, fonts + licenses present, all 24 SVG icons load, all 12 audio files load, launcher + adaptive icons exist |
| Scenes | all 13 scene files load and instantiate |
| UI | menu, level select and settings mount in the tree; pause pauses and releases the tree |
| End-to-end | gameplay scene loads level 1, the solution is applied, completion fires, victory overlay appears, progress is written to a save |

The integration test redirects `SaveManager` to a temporary file and restores the
player's real save afterwards, so running tests does not touch progress.

## Runtime smoke test

- The full game boots (splash → menu), produces no script errors.
- All eight screens were rendered offscreen at 540×960 with
  `tools/capture_screens.tscn`; captures are in `tests/artifacts/` and were
  visually reviewed for clipping, overlap, contrast and font rendering.
- Gameplay was rendered with five lines drawn; target preview, progress, stray
  counter and buttons all update.

## Android build verification

The debug APK was built and inspected in this environment (Godot 4.7.2 stable,
Windows, JDK 17.0.21.1, Android SDK Build-Tools 36.0.0):

```bash
godot --headless --path . --export-debug "Android Debug" build/LinePuzzle3D-debug.apk
```

Verified with `aapt2 dump badging` and `apksigner verify`:

| Field | Value |
| --- | --- |
| Package id | `com.salam.linedrawpuzzle3d` |
| Version code / name | `1` / `1.0.0` |
| `minSdkVersion` | 24 |
| `targetSdkVersion` | 36 (device default; preset declares 35 for Gradle builds) |
| Application label | Line Draw Puzzle 3D |
| APK size | ~59.9 MB |
| Signature | Debug keystore (`CN=Android Debug`), SHA-256 verified |

The AAB path requires Gradle, the Android build template and a release keystore;
see [ANDROID_EXPORT.md](ANDROID_EXPORT.md). Signing credentials are intentionally
not committed.

## Not yet verified

- **Physical Android devices** (low/mid/high tier) were not available in this
  environment. Touch input was exercised through Godot's input path and the
  project is configured for touch, but real-device frame rate, thermal behaviour
  and safe-area insets still need a device pass.
- **Google Play submission** was not performed (credentials, developer account
  and release keystore are the publisher's responsibility).
- 60 FPS targets are a configuration goal, not a measured claim on hardware.

## Manual checklist for a device pass

1. Install the debug APK, launch, confirm portrait lock and adaptive icon.
2. Play levels 1, 20, 50, 100, 150, 180 and 200 with finger drags at edges of the board.
3. Verify drawing is not triggered under the target card or buttons.
4. Force-complete a level; check stars, sound, confetti and Next/Replay/Levels.
5. Deliberately exceed the stray budget; check failure → reset+hint.
6. Pause with the button and with Android back; verify resume and navigation.
7. Toggle music/SFX, set quiet volumes, verify buses independently.
8. Complete a level, kill the app, relaunch; confirm progress and stars persist.
9. Rotate/lock orientation; verify no clipped UI on a tall 20:9 screen.
10. Switch graphics quality; confirm the setting persists and performance changes.
