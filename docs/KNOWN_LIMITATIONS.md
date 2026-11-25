# Known limitations

1. **No physical Android device testing.** The game was validated headlessly and
   by rendering every screen on desktop. Touch input, thermal throttling, haptic
   feel, safe-area cutouts and real frame rates have not been measured on phones
   or tablets. Do a device pass before publishing.
2. **Performance targets are configuration goals, not benchmarks.** The
   Compatibility renderer, batched meshes, CPUParticles and quality presets are
   designed for low-end phones, but no profiler capture on target hardware is
   included.
3. **APK / AAB depend on a local Android toolchain.** Godot export templates,
   JDK 17, the Android SDK and a release keystore must be present. Signing keys
   are intentionally absent from the repository and must be supplied by the
   publisher.
4. **The original APK was not executed.** The conversion is based on the Unity
   package's C# source and level assets. Minor feel details of the original
   (exact swipe threshold, menu art, notepad styling) may differ. See
   [CONVERSION_REPORT.md](CONVERSION_REPORT.md).
5. **Upgraded rules are design decisions, not original mechanics.** Stars, the
   stray-line failure budget, hints, undo, tap-to-reposition and level select
   were added deliberately; the original game had none of them.
6. **English only.** The UI uses Godot's translation-aware text and a language
   field, but only English strings ship. Adding languages requires a
   `.translation` resource and a language picker.
7. **Audio is synthesized, not composed studio music.** It is original and
   royalty-free, but intentionally simple. Replace WAVs in `assets/audio/` if
   desired (the manager loads by name).
8. **Difficulty is validated, not hand-tuned on all 200 levels.** Every level is
   compiled and machine-played through the real rules, and line count plus board
   size rise steadily, but only representative levels were played manually.
9. **Package id** is set to `com.salam.linedrawpuzzle3d`. Change it in both
   presets before the first Play upload if you publish under another studio id.
10. **Saves are plain JSON** in the app's private user directory. They are
    validated but not encrypted or tamper-proof; this is normal for casual games
    with no competitive economy.
11. **No cloud sync, achievements, leaderboards, ads or in-app purchases.**
    Those were not requested and are not implemented.
12. **Tablet layout** uses the same responsive portrait layout; no dedicated
    tablet composition or landscape mode is provided.
13. **2D MSAA is unavailable on the Compatibility renderer.** Godot 4.7 logs
    `2D MSAA is not yet supported for GLES3`, so only 3D MSAA 4× is enabled.
    2D crispness comes from MSDF fonts and antialiased vector drawing instead.
14. **Tall-screen splash spacing.** On 20:9 phones the splash hero keeps its
    square composition and leaves extra golden space above the loading bar; the
    composition is intentionally fixed so the 3D art is never stretched.
15. **Android back-button behavior is configured but not device-tested.**
    `config/quit_on_go_back=false` is set in `project.godot` so screens receive
    `NOTIFICATION_WM_GO_BACK_REQUEST` and can dismiss sheets/dialogs before
    exiting. This could not be exercised on a real device (no phone attached);
    verify the Android back stack on hardware before publishing.
