# Reference Analysis — LINE PUZZLE 3D

The four PNG files in `D:\Godot\refrence` (`img1.png`–`img4.png`) are the design
authority for this build. This document records what was extracted from each
image and how it was translated into the Godot project. No new art direction was
introduced; where a screen is not shown in the references (settings, level
select), the same visual language is extended.

---

## 1. Reference 1 — Logo, splash identity and hero art

**Composition (portrait-normalised)**

| Zone | Share of height | Content |
| --- | --- | --- |
| Top | 0 – 34 % | `LINE / PUZZLE / 3D` lockup, centred, with a small sparkle field |
| Middle | 30 – 58 % | Empty golden breathing room, soft radial glow and light rays |
| Lower | 52 – 78 % | Three tilted notebook cards (green square, yellow V + blue bar, red rounded shape) |
| Right | 40 – 82 % | Oversized yellow pencil, eraser up-right, tip touching the cards |
| Bottom | 82 – 100 % | Grounded golden gradient, sparkles |

**Extracted details**

- Background: saturated golden yellow, bright centre-top glow
  (`#FFE96B`) fading to deep orange (`#FF9200`) at the bottom corners.
- Glow: a soft radial burst behind the logo with very low-contrast, fanned light
  rays and sparse plus-shaped sparkles.
- Logo: three stacked lines with heavy extrusions. `LINE` is candy green with a
  dark green extrusion; `PUZZLE` is white with a heavy navy outline and a grey
  lower bevel; `3D` is a smaller cyan word with a dark teal extrusion.
- Pencil: hexagonal bright-yellow body, pink-red rounded eraser, silver ferrule,
  pale wood cone and a blue-grey graphite point. Shading is soft and glossy; no
  black ink outline.
- Cards: white/very light blue notebook pages with faint ruled lines, cream
  backing sheet, square-ish corners and a soft drop shadow. Drawings use thick
  rounded tubes with spherical joint beads.
- Line colours in this image: green `#58C22F`, golden `#FFC02E`, blue `#29A9E8`,
  red `#F2504A`.

**Portrait adaptation**

The reference is landscape key art. In the portrait splash the lockup occupies
the top third, the tagline sits directly under it, and the hero cards + pencil
render in a real 3D `SubViewport` below. This preserves the reading order
(logo → tagline → hero art → loading state) without cropping the composition.

---

## 2. Reference 2 — Gameplay and mobile UI

Reference 2 is a composite of two phones on a pastel backdrop.

**Backdrop**

- Top-left blue `#6FB4F4`, top-right lavender `#C7A3EE`, bottom-left peach
  `#FFB273`, bottom-right pink `#F797BE`, with a large teal core glow and a
  smaller pink glow. Soft, almost watercolour; no visible hard edges.

**Phone body (the gameplay screen)**

- The whole screen is warm cream `#F7E6BB`; there are no dark panels.
- Safe-area top row: a green circle button with a white play triangle and a
  darker green ring, a white outlined level title (`Level 4`), and a gold coin
  with a small count underneath.
- Target preview: a **white rounded square card** centred under the top row,
  containing the target drawing as one thick coloured stroke with round nodes.
- Instruction: two centred lines, `Swipe the Pen to / Drawing`, white with a
  thick navy outline and a subtle drop shadow.
- Drawing workspace: a large tilted notebook sheet, very light blue-white,
  with faint ruled lines and vertical guides, occupying roughly 40 % of screen
  height and 84 % of screen width.
- Drawing: one thick candy tube per edge with rounded bead joints; a real 3D
  pencil floats at the drawing tip, eraser up and away from the paper.
- Bottom: cream strip with a large green rounded action button and cream
  secondary controls.

**Inferred proportions (portrait 9:19.5)**

| Element | Height share |
| --- | --- |
| top row | 8 % |
| target card | 17 % |
| instruction | 8 % |
| paper | 42 % |
| bottom controls | 18 % |
| safe margins | 7 % |

---

## 3. Reference 3 — Level complete

- Backdrop: pastel blue → pink → lavender with confetti and sparkles.
- Top: `LEVEL COMPLETE` in white Fredoka ExtraBold with a heavy navy outline.
- Cartoon golden crown: three peaks, orange-red band, cyan gem, pearl tips.
- Reward card: large cream `#FDF3D8` panel with 32 px corner radius, a warm
  orange lip/shadow, and a repeated `LEVEL COMPLETE` heading inside.
- Reward row: large `+15` in navy, next to a gold coin with a pale star face.
- Green circular play/next button centred under the stats.
- Secondary actions: cream pill buttons with navy outlines.

**Proportion notes**

- Crown sits between the outer heading and the card, overlapping neither.
- Card width is ~93 % of the safe width; the green circle is ~18 % of card
  width and sits on the card's lower third.

---

## 4. Reference 4 — Gameplay variants and bottom controls

This reference confirms the system rather than adding new elements:

- Cream body, green circle, white level title, gold coin with count.
- White target card, two-line instruction.
- Light-blue notebook paper with a visible grid and thick rounded lines.
- Pencil at the drawing point, tilted with the eraser up and out.
- Bottom green pill action button (with cream/orange secondary actions).
- Level 1 uses green ink; Level 3 uses blue; the drawing colour changes per
  level while the interface stays constant.

---

## 5. Cross-reference rules extracted

1. **Never dark.** Panels are cream/white, text is navy or white-with-outline.
   There is no dark dashboard, no glassmorphism, no neon.
2. **Rounded everything.** Panels 24–34 px radius, pills 34+ px, cards 20–24 px.
   Buttons have a solid lower lip (2–8 px offset) rather than a blurred shadow.
3. **Thick outlines on text only.** Display type uses white fill + heavy navy
   outline; UI body copy uses solid navy with no outline.
4. **One drawing colour per level.** Green, blue, golden or red, cycling with the
   level id. The target card and the 3D board always match.
5. **Notebook paper is the hero surface.** Horizontal ruling + faint vertical
   guides + a margin rule. No generic cards or dark boards.
6. **The pencil is a character.** It is a full 3D object with body facets,
   ferrule, rounded eraser, wood cone and blue point, and it follows the line.
7. **Backgrounds carry the mood.** Gold for the splash, pastel mesh gradients
   for menus and overlays, cream for gameplay.

## 6. Implementation mapping

| Reference element | Implementation |
| --- | --- |
| Golden key art | `shaders/gradient_bg.gdshader` (`sunny` preset) + `menu_showcase.gd` |
| Pastel backdrop | `background.gd` (`pastel` / `celebrate` presets) |
| Logo | `scripts/ui/game_logo.gd` (drawn extrusion + outline) |
| Cream UI system | `scripts/ui/ui_theme.gd` + `game_button.gd` |
| Notebook paper | `drawing_board.gd` plate, ruling and margin meshes |
| Rounded 3D lines | `mesh_builder.gd` tubes + `PropFactory.bead_mesh()` |
| Pencil | `PropFactory.make_pencil()` |
| Coin / crown | `coin_badge.gd`, `crown_icon.gd` |
| Gameplay composition | `scenes/gameplay/gameplay.tscn` |
| Victory composition | `scenes/victory/victory.tscn` |

## 7. Deliberate deviations

- The reference phones are marketing mock-ups; the game renders edge-to-edge
  with safe-area padding instead of drawing a phone bezel.
- Reference 2/3/4 show no settings or level-select screen. Those screens reuse
  the pastel backdrop, cream cards and outlined headings instead of inventing a
  new theme.
- The target card in the references is decorative; here it is a live preview
  that dims matched edges as the player draws.
- A thin progress/stray chip is kept at the bottom because the gameplay rules
  need feedback; it uses the same cream chip style as the reference HUD.
