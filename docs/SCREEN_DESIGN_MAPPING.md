# Screen Design Mapping — Reference → Game

> Companion to [REFERENCE_DESIGN_ANALYSIS.md](REFERENCE_DESIGN_ANALYSIS.md).
> Written before implementation. Every screen maps to a reference; screens that
> are not shown in the references inherit the same system and are marked
> **[derived]** with the reasoning documented.

## Reference inventory

| File | Actual format | Resolution | Primary content |
| --- | --- | --- | --- |
| `img1.png` | WebP | 1950×1300 | Brand key art: logo, pencil, notepad line shapes |
| `img2.png` | WebP | 1536×1024 | Gameplay UI (Level 4 / Level 3) + logo + tagline |
| `img3.png` | WebP | 1536×1024 | Gameplay UI (Level 2) + **Level Complete** screen |
| `img4.png` | WebP | 1536×1024 | Gameplay UI (Level 1 / Level 2) + next buttons |

## Screen → reference mapping

### 1. Splash
- **Primary reference:** `img1.png` (logo, golden glow, pencil, paper).
- **Derived details:** animated logo entrance, sparkles, rainbow/paper backdrop.
- **Implementation:** rainbow gradient background, chunky multi-color logo,
  3D pencil + floating paper tiles, loading bar in green with ink outline.

### 2. Main Menu
- **Primary reference:** `img1.png` + the logo/tagline treatment in `img2.png`.
- **Layout:** logo top-center; green **PLAY** pill; cream **LEVELS** /
  **SETTINGS** buttons; coin + star stats; music/sound icon toggles; 3D pencil
  and notepad showcase.
- **Derived details:** settings/music toggles as white circular icon buttons
  (consistent with the green play circle in `img2`/`img4`).

### 3. Level Selection
- **Derived from:** card + button language in `img1`/`img3`/`img4`.
- **Layout:** cream/rainbow background; 4-column grid of chunky level cards;
  completed = green with gold stars; current = green ring + bounce; locked =
  muted cream with ink lock.
- **Rationale:** the references show one level at a time; the grid reuses the
  exact card/star/coin vocabulary so it feels native.

### 4. Gameplay
- **Primary reference:** `img2.png` (Level 4), `img3.png` (Level 2),
  `img4.png` (Level 1/2).
- **Layout (top → bottom):**
  1. Green circular back/home button, “LEVEL N” white-outlined title, gold coin
     counter with count.
  2. Small white **target card** with the mini target drawing.
  3. White-outlined instruction (“Swipe the pen to draw”).
  4. Large **graph-paper** board with ink dots, thick 3D colored lines and node
     bumps, and a **3D pencil** cursor.
  5. Progress chip (filled green), then a chunky bottom action row: green
     **HINT**/next pill, secondary **UNDO**, circular **RESET**.
- **Preserved:** free finger drag, diagonal support, tap-to-reposition, undo,
  reset, hints, stray-line budget, exact-set validation, celebration.

### 5. Pause
- **Derived from:** cream card + chunky button language (`img3` victory card).
- **Layout:** dimmed gameplay behind; cream card with “PAUSED”, green **RESUME**,
  cream **RESTART**, cream **LEVELS**, white **SETTINGS**; ink text.

### 6. Level Complete (Victory)
- **Primary reference:** `img3.png` right phone.
- **Layout:** purple/pink gradient background; gold **crown**; cream card with
  solid orange bottom lip; “LEVEL COMPLETE”; three gold stars; **+coins**;
  green circular/next button; secondary **REPLAY** and **LEVELS**.
- **Motion:** crown bounce, star pop, coin count-up, confetti.

### 7. Level Failed
- **Derived from:** victory card + red error language.
- **Layout:** soft gradient/dimmed background; cream card; red circular “X”;
  “OUT OF LINES”; friendly explanation; green **RETRY**; amber **RESET WITH
  HINT**; cream **BACK TO LEVELS**.

### 8. Settings
- **Derived from:** cream panels + chunky toggles/sliders.
- **Layout:** cream background; white/cream section cards; green toggle pills;
  green sliders with gold grabber; quality segmented control (green selected);
  reset progress in red; ink text; back button as green circle.

### 9. Level Info / How to Play / Confirmation dialogs
- **Derived.** Reuse the cream card + ink text + green primary button system.
  These are implemented as reusable dialog components and share the theme.

## Component mapping

| Component | Reference source | Notes |
| --- | --- | --- |
| Primary button | `img4` green/orange pills | green fill, ink outline, darker bottom lip |
| Secondary button | `img3` cream card | cream fill, ink outline/text |
| Icon button | `img2`/`img4` green circle | white or green circle, ink outline |
| Target card | `img2`/`img3`/`img4` | white rounded square + colored mini drawing |
| Level card | derived | cream/green card, gold stars, ink lock |
| Coin counter | `img2`/`img3`/`img4` | gold coin + count |
| Star row | `img3` | chunky gold stars |
| Progress bar | derived | cream track, green fill, ink outline |
| Board | `img2`/`img3`/`img4` | light-blue graph paper, ink dots |
| Line | `img2`/`img3`/`img4` | thick 3D tube + node bumps, per-level accent |
| Pencil cursor | `img1`/`img2`/`img4` | yellow body, pink eraser, dark tip |
| Crown | `img3` | gold/orange 3D crown |

## Ambiguities and interpretations

1. **Board geometry:** references show a flat rectangular graph-paper sheet.
   The game’s mechanic is grid-based, so the board becomes a light-blue
   rectangular paper with square cells and ink dots — same interaction, new skin.
2. **Per-level colors:** references show green, blue, yellow and red lines and
   green/orange action buttons. Interpretation: the level’s accent color drives
   the drawing color and the primary action button, cycling through the palette.
3. **Screens not pictured** (level select, settings, pause, failure, dialogs):
   no reference exists, so they are built from the same tokens and documented as
   derived rather than invented from a different theme.
4. **Logo:** the references use a raster 3D wordmark. The game rebuilds it with
   layered text (Fredoka heavy + ink outline + offset shadow) so it scales
   crisply on every Android density.
