# Color Palette — LINE PUZZLE 3D

All colours are sRGB hex values sampled/derived from the four reference images.
The single source of truth in code is `scripts/ui/ui_theme.gd`; the world
counterparts live in `scripts/gameplay/prop_factory.gd` and
`scripts/gameplay/drawing_board.gd`.

---

## 1. Backdrops

### Sunny splash (Reference 1)

| Role | Hex | Shader uniform |
| --- | --- | --- |
| Top left | `#FFD63C` | `top_left` |
| Top right | `#FFC51F` | `top_right` |
| Bottom left | `#FFAD12` | `bottom_left` |
| Bottom right | `#FF9200` | `bottom_right` |
| Radial glow | `#FFE96B` | `glow_color` |
| Secondary glow | `#FFF6D0` | `glow_color_2` |
| Rays | `#FFFFE6` @ 16 % | shader |
| Sparkles | `#FFFFFF` @ ≤ 55 % | shader |

### Pastel screens (References 2 and 4)

| Role | Hex |
| --- | --- |
| Top left | `#6FB4F4` |
| Top right | `#C7A3EE` |
| Bottom left | `#FFB273` |
| Bottom right | `#F797BE` |
| Core glow | `#8FE4DD` |
| Edge glow | `#FFE0EE` |

### Victory celebration (Reference 3)

| Role | Hex |
| --- | --- |
| Top left | `#8CC7F5` |
| Top right | `#F7A6C8` |
| Bottom left | `#C9A6EF` |
| Bottom right | `#FFB877` |
| Glow | `#FFD9F0` / `#FFF1D0` |

### Warm paper wash

`#FFF3D6 → #FCE9B8 → #F6D99B → #F3D294`

---

## 2. Surfaces

| Token | Hex | Usage |
| --- | --- | --- |
| `CREAM` | `#F7E6BB` | gameplay body, default panel base |
| `CREAM_LIGHT` | `#FDF3D8` | reward card, secondary buttons, paper border |
| `CREAM_DEEP` | `#EFD49B` | disabled states, slider track, locked cards |
| `SURFACE_HI` | `#FDF3D8` | panels |
| `PAPER` | `#EAF6FD` | notebook target cards, menu cards |
| `PAPER_LINE` | `#D4E9F6` | ruled lines |
| `WHITE` | `#FFFFFF` | target card, logo fill, type |

### 3D paper (lit)

| Role | Hex |
| --- | --- |
| Plate albedo | `#D3EAF8` |
| Ruled lines | `#BFDCEE` |
| Vertical guides | `#CFE6F4` |
| Margin rule | `#B5D6EA` |
| White under-sheet | `#FFFFFF` |
| Cream border slab | `#FDF3D8` |

---

## 3. Ink and type

| Token | Hex | Usage |
| --- | --- | --- |
| `INK` | `#22335A` | body type, outlines, icon strokes |
| `INK_SOFT` | `#4A5B7E` | secondary type |
| `MUTED` | `#8A97B5` | captions |
| White display | `#FFFFFF` + `#22335A` outline | headings, instructions |

---

## 4. Action colours

| Token | Hex | Usage |
| --- | --- | --- |
| `GREEN` | `#4CC22C` | PLAY, HINT, toggles ON, progress fill |
| `GREEN_LIGHT` | `#6EDB4A` | hover |
| `GREEN_DARK` | `#227A17` | button lip, selected ring |
| `GOLD` | `#FFC32B` | coins, stars, accents |
| `GOLD_DARK` | `#E08A00` | coin rim |
| `ORANGE` | `#F79A2B` | cream-button lip, card shadow |
| `RED` | `#F2504A` | stray lines, danger buttons |
| `BLUE` | `#29A9E8` | beginner tier, blue ink |
| `YELLOW` | `#FFC32B` | stars |
| `PURPLE` | `#9C6BFF` | expert tier |
| `CYAN` | `#34C3F0` | target accent fallback |
| `PINK` | `#F27DA0` | master tier |

---

## 5. Level ink cycle

The board, target card and brush all use the same colour, cycling by level id:

| Level id mod 4 | Hex | Reference match |
| --- | --- | --- |
| 1 | `#58C22F` (green) | Reference 4, Level 1 |
| 2 | `#29A9E8` (blue) | Reference 3, Level 2 |
| 3 | `#FFC02E` (gold) | Reference 2, Level 3 |
| 0 | `#F2504A` (red) | Reference 2, Level 4 |

Tier badges keep their own tier colour (`LevelData.TIER_COLORS`); ink colour is
purely cosmetic so a player can read the board at a glance.

---

## 6. Logo palette

| Part | Fill | Highlight | Extrusion | Outline |
| --- | --- | --- | --- | --- |
| `LINE` | `#7FD63C` | `#A8EC62` | `#2F7A1D` | `#17430F` |
| `PUZZLE` | `#FFFFFF` | `#FFFFFF` | `#AEB7C6` | `#22335A` |
| `3D` | `#3AC6F2` | `#9BE8FF` | `#0F6E9B` | `#0B3D5C` |

---

## 7. 3D props

| Part | Hex | Roughness / metallic |
| --- | --- | --- |
| Pencil body | `#FFC61E` | 0.32 / 0 |
| Facet stripes | `#DFA011` | 0.45 / 0 |
| Wood cone | `#E4AE68` | 0.55 / 0 |
| Wood collar | `#C98F4E` | 0.55 / 0 |
| Graphite point | `#2F6FB0` | 0.35 / 0 |
| Ferrule | `#C9D2DD` | 0.22 / 0.75 |
| Eraser | `#FF5470` | 0.48 / 0 |
| Coin rim | `#C97C00` | — |
| Coin face | `#FFC32B` → `#FFD75A` | — |
| Coin star | `#FFF2B8` | — |
| Crown gold | `#FFC32B` | — |
| Crown band | `#F05A28` | — |
| Crown gem | `#7DE3FF` | — |

---

## 8. Contrast rules

- Body copy is `INK` on `CREAM`/`WHITE` (≈ 9:1).
- Display copy is `WHITE` with a `#22335A` outline ≥ 6 px at 720p design size.
- Green buttons use white text with a dark green outline.
- Cream buttons use `INK` text; never white without an outline.
- No panel may use a colour darker than `#4A5B7E`; dark surfaces are limited to
  type and thin outlines.
