# Reference Design Analysis — Line Puzzle 3D

> Status: **Phase 1–2 complete.** This document is the design authority for the
> full visual redesign. It was written *after* visually inspecting every file in
> `D:\Godot\refrence` and *before* modifying the game.
>
> Source files inspected: `img1.png`, `img2.png`, `img3.png`, `img4.png`.
> Note: the four files are actually **WebP** images with a `.png` extension
> (verified by their `RIFF….WEBP` headers). They were decoded and pixel-sampled
> for the palette below.

---

## 1. Overall visual language

The references define a **bright, warm, "paper-and-pencil" hyper-casual** look —
the visual identity of a top-grossing casual puzzle game, not a dark tech theme.

Core traits:

| Trait | Description |
| --- | --- |
| Mood | Cheerful, tactile, toy-like, optimistic |
| Backgrounds | Vivid pastel rainbow gradients (blue → cyan → green → yellow → orange → pink → purple) with soft glow and sparkles |
| Gameplay surface | Warm **cream/paper** screen with a **light-blue graph-paper** drawing board |
| Objects | Chunky **3D extruded** shapes with thick rounded outlines and soft drop shadows |
| Lines | Very thick, rounded, 3D beveled tubes in saturated green / blue / yellow / red, with circular **node bumps** at vertices |
| Cursor | A 3D **pencil** (yellow hexagonal body, pink/red eraser, dark tip) |
| Typography | Extremely bold, rounded display font; white fill with a **dark navy outline**; ink text on cream |
| Buttons | Chunky rounded rectangles / circles, saturated fill, dark outline, a **solid bottom lip** for a 3D pressable feel |
| Icons | Rounded, filled, playful (play triangle, coin, crown, lock, star) |

The current dark midnight-purple UI is **not** consistent with these references
and is therefore replaced.

---

## 2. Per-image analysis

### `img1.png` — Brand / key art (1950×1300)

**What it shows:** The game logo on a golden-yellow radial background, a large 3D
pencil, and three tilted notepad sheets showing colored 3D line drawings
(green square, yellow V + blue bar, red "B").

**Extracted design facts:**

- Background: warm golden gradient, roughly `#E38201 → #FAB602 → #FFDD0A`,
  with a bright center glow and tiny star sparkles.
- Logo: three-line 3D wordmark:
  - `LINE` — bright green `#40CD17` / `#61EE0B` with a pale top highlight `#B6FE6A`.
  - `PUZZLE` — white `#F1EFF0` with a dark navy outline.
  - `3D` — cyan/blue `#36DFEA`.
  - All letters have thick extrusion and a hard offset shadow.
- Paper sheets: cool white `#E6FBFE` with faint blue rule lines, tilted in 3D.
- Accent shapes: green square, yellow V, blue bar, red B — all thick, rounded,
  3D-extruded with soft shadows.
- Pencil: yellow body, red eraser, blue/graphite tip.

**Use in the game:** brand identity for the **splash** and **main-menu logo**,
and the material/outline language for all 3D objects.

---

### `img2.png` — Gameplay UI + logo (1536×1024)

**What it shows:** Two phone mockups with in-game screens, plus the centered 3D
logo and the tagline “Draw the Line. Solve the Puzzle!”.

**Left phone (Level 4):**

- Screen background: warm **cream** `#F7E5B7` / `#F8E9B9`.
- Top bar: green circular **play/home** button (white triangle), “Level 4” in
  white with a dark outline, gold **coin** icon on the right.
- Target card: small **white** rounded square `#FFFEFF` with a red target shape.
- Instruction: “Swipe the Pen to Drawing” in white with a dark outline.
- Drawing board: light **graph-paper** panel `#E6F9FF` with faint blue grid.
- Drawing: thick red 3D line `#F4392F` forming a rounded rectangle, with circular
  node bumps at the corners.
- Cursor: 3D pencil with red eraser.

**Right phone (Level 3):**

- Same layout; yellow target shape and a thick yellow 3D line.
- A small “3” near the coin.

**Shared:** the app background behind the phones is a pastel rainbow gradient
(blue → cyan → green → yellow → orange → pink → purple), with a soft blur.

**Use in the game:** the **gameplay screen** layout and the **brand logo**.

---

### `img3.png` — Gameplay + Level Complete (1536×1024)

**Left phone (Level 2):**

- Cream screen, green play button, “Level 2”, gold coin with “1”.
- White target card with a blue target shape.
- Graph-paper board with a thick **blue** 3D line `#2AA9E0` shaped like an “M”.
- 3D pencil cursor (yellow body, red eraser).
- Bottom caption: “Swipe the Line Solve the Puzzle!” in white outline.

**Right phone (Level Complete):**

- Background: soft **purple/pink** gradient (not cream).
- Large **gold crown** icon with orange base.
- Cream rounded card with a solid orange bottom lip (3D).
- “LEVEL COMPLETE” in white outline.
- “+15” reward with a gold coin.
- Green circular **next/play** button.

**Use in the game:** the **victory screen** (crown, cream card, +coins, green
next button) and the gameplay board styling.

---

### `img4.png` — Gameplay + Level Complete variants (1536×1024)

**Left phone (Level 1):**

- Cream screen, green play button, “Level 1”, gold coin “0”.
- White target card with a **green square**.
- Graph-paper board with a thick **green** 3D square + green line, node bumps.
- 3D pencil.
- Bottom: a **green** chunky “next” pill button with a white play triangle.

**Right phone (Level 2):**

- Cream screen, green play button, “Level 2”, gold coin “1”.
- White target card with a **blue** shape.
- Graph-paper board with a thick **blue** 3D line.
- Bottom: an **orange/amber** chunky “next” pill button.

**Shared background:** pastel rainbow gradient (blue → purple → pink → orange),
with the light-blue “Line Puzzle 3D” wordmark and the tagline at the top.

**Use in the game:** confirms the **per-level accent color** drives the drawing
color and the bottom action button color (green, blue, yellow, red, orange).

---

## 3. Extracted color palette

Sampled from the WebP pixels (representative values):

| Token | Hex | Use |
| --- | --- | --- |
| `CREAM` | `#F8E9B9` | Gameplay/settings screen background |
| `CREAM_DEEP` | `#F2DFA8` | Card shading / inset |
| `PAPER` | `#F0FBFE` | Graph-paper drawing board |
| `PAPER_LINE` | `#D6ECF7` | Faint grid rule |
| `WHITE` | `#FFFFFF` | Target card, highlights |
| `INK` | `#22335A` | Text outline, dark text, icons |
| `INK_SOFT` | `#4A5B7E` | Secondary text on cream |
| `GREEN` | `#58C13A` | Primary actions, play, success |
| `GREEN_DARK` | `#2E8B2E` | Button 3D lip / outline |
| `GOLD` | `#FFC21A` | Coins, stars, crown |
| `GOLD_DARK` | `#E08A00` | Coin rim, star shadow |
| `ORANGE` | `#F5A623` | Alternate action button |
| `RED` | `#F4392F` | Wrong line / error / target |
| `BLUE` | `#2AA9E0` | Drawing accent (blue levels) |
| `YELLOW` | `#FFC400` | Drawing accent (yellow levels) |
| `PURPLE` | `#9C6BFF` | Victory gradient / accents |
| `PINK` | `#E27D98` | Victory gradient |
| `RAINBOW_A` | `#4E89DE` | Gradient blue |
| `RAINBOW_B` | `#4EACE5` | Gradient cyan |
| `RAINBOW_C` | `#FAB047` | Gradient orange |
| `RAINBOW_D` | `#CA6DA5` | Gradient pink |
| `RAINBOW_E` | `#9664C2` | Gradient purple |

The rainbow gradient is a **diagonal multi-stop** wash, not a flat two-color
gradient, and is always softened with a blur/glow.

---

## 4. Typography

- **Display / headings:** very heavy rounded sans (Fredoka at weight 700–800 is
  the closest redistributable match). White fill + dark navy outline
  (`INK`, outline ~6–10 px) + soft drop shadow.
- **Body / labels:** Nunito at 600–700, ink on cream or white-outlined on
  colored surfaces.
- **Numbers (coins, +15):** heavy rounded, often with a slight yellow/white fill.
- Hierarchy is large and readable on small phones; no thin or decorative fonts.

---

## 5. Shape & component language

- **Cards:** rounded rectangles (radius ~24–32), cream or white, soft shadow,
  optional solid bottom lip in a darker tone (3D).
- **Buttons:**
  - Primary: saturated green `#58C13A`, white text, dark outline, solid darker
    bottom lip `#2E8B2E`, radius ~22–26.
  - Secondary: cream/white with ink outline and ink text.
  - Icon: circular, white or green, ink outline.
  - Pressed: translate down / squash, lip shrinks.
- **Target card:** pure white rounded square with a colored mini-drawing.
- **Coins:** gold circle, darker rim, star or shine highlight.
- **Stars:** chunky gold stars with a darker edge.
- **Crown:** gold/orange 3D crown for victory.
- **Lines:** thick tubes (≈ 0.11–0.16 world units) with rounded caps and
  spherical **node** bumps at every vertex; beveled 3D shading, soft shadow.

---

## 6. Layout rules (portrait)

- Safe-area aware, 20–24 px side margins at the 720×1280 base.
- Gameplay vertical order:
  1. Top bar: green circular home/play, level title, coin counter.
  2. White target card (small, centered).
  3. Instruction line (white outlined).
  4. Large graph-paper board (the visual focus, ~55–60 % of height).
  5. Bottom action pill (green/orange) + secondary controls.
- No UI overlaps the board’s active area.
- Minimum touch target ≈ 56–64 px at base resolution.

---

## 7. Lighting, depth & motion

- Soft key light from top-left; gentle ambient fill; contact shadows under
  cards, tiles and lines.
- 3D objects are extruded with a visible side face and a hard offset shadow.
- Motion: springy scale on press, pop-in for cards, coin/star count-up, confetti
  and crown bounce on victory, pencil trailing the finger.
- Animation must never delay input; gameplay stays responsive.

---

## 8. Design principles (non-negotiable)

1. **Reference is the source of truth** — warm paper + rainbow + chunky 3D.
2. One consistent system across every screen.
3. Gameplay remains the hero and fully functional.
4. No default/unstyled Godot controls.
5. High contrast, large touch targets, no clipped text.
6. Preserve all working mechanics while restyling.

---

## 9. What changes vs. the previous build

| Area | Before | After (reference-matched) |
| --- | --- | --- |
| Palette | Dark midnight purple/cyan | Cream, paper blue, green/gold, rainbow |
| Backgrounds | Dark gradient | Bright rainbow gradient |
| Buttons | Flat neon purple | Chunky 3D green/cream with ink outline + lip |
| Typography | White/lavender on dark | White + ink outline, ink on cream |
| Board | Dark circular disc, circular tiles | Light graph-paper rectangle, square cells, ink dots |
| Lines | Thin glowing neon | Thick 3D beveled colored tubes with node bumps |
| Cursor | Glowing orb | 3D pencil |
| Victory | Dark glass card | Gradient bg + cream card + crown + coins |
