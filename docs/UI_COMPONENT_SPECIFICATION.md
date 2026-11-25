# UI Component Specification — LINE PUZZLE 3D

Design canvas: **720 × 1280 portrait** (`canvas_items` stretch, `expand` aspect).
All sizes below are design pixels at that canvas. Touch targets never drop below
64 × 64 design px (≈ 48 dp on a 1080 × 1920 phone).

---

## 1. Typography

| Token | Font | Size | Fill | Outline | Use |
| --- | --- | --- | --- | --- | --- |
| `DisplayLabel` | Fredoka 800 | 76 | White | 14 px `#22335A` | hero display (unused on the current screens) |
| `H1Label` | Fredoka 800 | 46–50 | White | 10 px | screen titles, level complete |
| `H2Label` | Fredoka 800 | 32 | White | 8 px | large card headings |
| `H3Label` | Fredoka 700 | 24 | Ink | none | card section headings |
| `BodyLabel` | Nunito 600 | 20 | Ink | none | body copy |
| `CaptionLabel` | Nunito 700 | 16 | Muted | none | captions, counters |
| `OutlineLabel` | Fredoka 800 | 31 | White | 9 px | gameplay instruction |
| `OutlineBodyLabel` | Nunito 700 | 22 | White | 7 px | tagline |
| `OutlineCaptionLabel` | Nunito 700 | 17 | White | 6 px | small labels on gradients |
| `InkH1Label` | Fredoka 800 | 36–52 | Ink | none | cream-card headings, rewards |
| `CoinLabel` | Fredoka 800 | 24 | White | 6 px | coin counters |

Licences: `assets/fonts/OFL-Fredoka.txt`, `assets/fonts/OFL-Nunito.txt`.
No default Godot font is used anywhere.

---

## 2. Logo — `GameLogo` (`scripts/ui/game_logo.gd`)

- Control, minimum 520 × 300; auto-fits both width and height.
- Three lines, drawn with `draw_string` + `draw_string_outline`:
  - `LINE` green extrusion, dark green outline.
  - `PUZZLE` white fill, grey lower bevel, heavy navy outline.
  - `3D` cyan fill, dark teal extrusion, 74 % of the main size.
- Extrusion depth = 7.5 % of font size (clamped 3–12 px), offset
  (0.55, 0.85) per step; outline = 15 % of font size (clamped 3–26 px).
- A soft navy drop shadow sits `1.35 × depth` below.
- A 2 % white highlight copy is nudged up for a glossy top edge.
- Entrance: scale 0.82 → 1.0 with `TRANS_BACK`, alpha 0 → 1 over 0.7 s.

---

## 3. Buttons — `GameButton` (`scripts/ui/game_button.gd`)

All buttons use a rounded `StyleBoxFlat` with a solid "lip" drawn as a shadow
offset, plus an ink border. Hover/press move the lip by ±2 px and scale the
whole button.

| Variant | Height | Radius | Fill | Border | Lip | Text |
| --- | --- | --- | --- | --- | --- | --- |
| `primary` | 76 | 34 | `#4CC22C` | 4 px ink | 7 px `#227A17` | white + dark green outline |
| `secondary` | 66 | 34 | `#FDF3D8` | 3 px ink | 6 px `#F79A2B` | ink |
| `soft` | 66 | 34 | accent / gold | 3 px ink | 6 px darkened | ink |
| `ghost` | 56 | 34 | transparent | none | none | ink soft |
| `danger` | 66 | 34 | `#F2504A` | 4 px ink | 6 px dark red | white |
| `icon` | 64 | 32 | cream | 3 px ink | 5 px orange | ink icon |
| `circle` | ≥ 66 | half | accent (green by default) | 4 px ink | 6 px | white icon |
| `toggle` | 62 | 36 | green (on) / cream (off) | 3 px ink | 5 px | white / ink soft |

- Icon width: 28 px standard, 32 px circle/toggle/icon.
- Press: scale 0.94 in 70 ms; release: 1.0 with `TRANS_BACK` in 160 ms.
- Hover (desktop only): 1.03 in 120 ms.
- Disabled: cream deep fill, 40 % ink type, no lip highlight.

---

## 4. Panels

| Component | Radius | Fill | Border | Shadow / lip |
| --- | --- | --- | --- | --- |
| `CardPanel` | 30 | `#FDF3D8` | 3 px white | 20 px soft navy, +18 y |
| `GlassPanel` | 34 | `#FDF3D8` @ 97 % | 3 px white | 26 px soft navy |
| `ChipPanel` | 40 | white @ 82 % | 2 px white | 8 px soft navy |
| `TargetPanel` | 24 | `#FFFFFF` | 2 px white | 16 px soft navy |
| `PaperPanel` | 26 | `#EAF6FD` | 3 px white | 18 px soft navy |
| Victory card | 34 | `#FDF3D8` | — | 14 px orange `#F79A2B`, +11 y |

Content margins: 24 × 18 (cards), 26 × 20 (glass), 18 × 8 (chips).

---

## 5. Special controls

### `CoinBadge`
- Coin diameter 54–58 px, rim `#C97C00`, face `#FFC32B`, inner `#FFD75A`.
- Pale star face `#FFF2B8` with a `#E09A00` outline; white arc highlight.
- Optional count below in Fredoka 800, size 42 % of coin, white with 6 px ink
  outline.
- Drop shadow at +4 y, 22 % warm brown.

### `CrownIcon`
- 146 × 122 px. Three gold peaks, red-orange band, cyan diamond gem, yellow
  studs, pearl tips, 2.5 % dark outline and a soft ground shadow.
- Drawn as polygons so it stays sharp on every DPI.

### `StarRow`
- 5-point procedural stars; gold `#FFC32B` fill, ink outline, soft ink shadow.
- Sizes: 16 px (level cards), 20 px (gameplay), 48 px (victory).
- Reveal animation 0.55 s `TRANS_BACK`, one star at a time with SFX.

### `TargetPreview`
- Plain white card, no grid dots; one thick candy line per edge with circular
  caps at nodes. Line width = 30 % of the cell (clamped 3–12 px).
- Matched edges are drawn at 100 % opacity, unmatched at 92 % (a subtle hint of
  what is still missing without breaking the reference look).
- 0.35 s reveal from centre.

### `VolumeSlider`
- Track 14 px tall, `#EFD49B`, 8 px radius; fill green `#4CC22C`; gold grabber.
- 44 px touch height.

### `LevelCard`
- 104 px tall, 22 px radius, 4-column grid, 10 px gaps.
- Fill = tier accent mixed 42 % into white; border = darkened accent 4 px;
  orange lip 5 px. Current level: 88 % white mix removed, green border 5 px,
  gentle 1.025 pulse. Locked: cream deep, 2 px muted border, lock icon.
- Stars show progress; the completed state keeps the card colourful but lighter.

---

## 6. Gameplay HUD (720 × 1280)

| Element | Position / size | Notes |
| --- | --- | --- |
| Top row | y 14–96, x 22–698 | green circle 78, level block, coin 58 |
| Level title | Fredoka 800, 46 px | white + navy outline |
| Tier line | Nunito 700, 15 px | `BEGINNER · 3 LINES`, white outline |
| Target card | 208 × 208, centred, y 100 | white, 24 radius, soft shadow |
| Target preview | 194 × 194 | live reveal + matched dimming |
| Instruction | y 296–376 | `Swipe the Pen to\nDrawing`, 31 px outline |
| Paper board | world-space, ~84 % width | camera fit × 1.22, elevation 64° |
| Bottom dock | y 1124–1262 | toast, progress chip, 3 buttons |
| Buttons | 3 × 208 × 66 | RETRY · HINT (green) · UNDO |

The 3D paper is framed so it sits between the instruction and the bottom dock:
roughly 34–80 % of the screen height.

---

## 7. 3D component specifications

| Asset | Geometry | Material |
| --- | --- | --- |
| Notebook paper | 2 stacked boxes + cream border; cell 1.0 unit, paper = grid + 0.78 | rough 0.96, albedo `#D3EAF8` |
| Ruling | tubes at every row, radius 0.012; vertical 0.007; margin 0.018 | unshaded vertex colour |
| Drawing line | tube radius 0.145, 8 sides, round bead 0.152 at each node | unshaded candy colour |
| Line shadow | duplicate offset (+0.02, −0.028, +0.03), radius 0.175 | 16 % brown |
| Pencil | graphite 0.16, wood cone 0.46, body 1.26 × 0.43, ferrule 0.15, eraser 0.30 + cap | glossy 0.32–0.55, ferrule metallic 0.75 |
| Start ring | torus 0.27/0.33 in the level ink colour | unshaded, pulsing 5 % |
| Table | 40 × 40 plane, cream | rough 1.0 |

Pencil is placed at the brush tip (local origin), rotated (−12°, −8°, −34°) and
idles with a ±1.4° sway. It scales to 1.1 (≈ 2.5 cells long on the board).

---

## 8. Motion and feedback

| Event | Motion |
| --- | --- |
| Screen enter | HUD alpha 0 → 1 in 0.5 s; board scale 0.92 → 1 with `TRANS_BACK` 0.65 s |
| Camera intro | 1.22× distance → fit in 0.9 s cubic out; gentle sway afterwards |
| Draw step | brush tweens 75 ms; trail particles; connect SFX + 14 ms vibration |
| Match line | line bead + tube rebuild instantly, progress bar 0.22 s tween |
| Stray line | camera shake 0.05; red line; error SFX; toast |
| Stray budget exceeded | shake 0.14, fail SFX, failure overlay |
| Complete | success zoom, particle burst, expanding ring, star SFX, victory card pop |
| Button | 0.94 press / 1.0 release back |
| Pause / overlays | alpha + scale 0.9 → 1 back, 0.34 s |

All effects respect the graphics-quality presets (particle count, extra lights,
shadow quality) and are capped for 60 FPS on mobile.
