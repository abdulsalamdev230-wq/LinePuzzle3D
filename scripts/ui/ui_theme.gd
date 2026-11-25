class_name UITheme
extends RefCounted
## Single source of truth for the game's visual design system: palette, fonts,
## type scale, reusable styleboxes and icon textures.
##
## Redesigned to match the reference art direction: warm paper/cream surfaces,
## light-blue graph paper, saturated green/gold/blue accents, chunky 3D buttons
## with ink outlines, and white display type with a dark navy outline.

# --- Rainbow / brand -------------------------------------------------------
const RAINBOW_BLUE := Color("4E89DE")
const RAINBOW_CYAN := Color("4EACE5")
const RAINBOW_ORANGE := Color("FAB047")
const RAINBOW_PINK := Color("CA6DA5")
const RAINBOW_PURPLE := Color("9664C2")

# --- Paper surfaces (sampled from the reference screenshots) ---------------
const CREAM := Color("F7E6BB")
const CREAM_DEEP := Color("EFD49B")
const PAPER := Color("EAF6FD")
const PAPER_LINE := Color("D4E9F6")
const WHITE := Color("FFFFFF")

# --- Ink / text ------------------------------------------------------------
const INK := Color("22335A")
const INK_SOFT := Color("4A5B7E")

# --- Accents ---------------------------------------------------------------
const GREEN := Color("4CC22C")
const GREEN_DARK := Color("227A17")
const GOLD := Color("FFC32B")
const GOLD_DARK := Color("E08A00")
const ORANGE := Color("F79A2B")
const ORANGE_DARK := Color("C9700A")
const RED := Color("F2504A")
const RED_DARK := Color("B3231B")
const BLUE := Color("29A9E8")
const BLUE_DARK := Color("1B7FB0")
const YELLOW := Color("FFC32B")
const PURPLE := Color("9C6BFF")
const PURPLE_HI := Color("B58CFF")
const CYAN := Color("34C3F0")
const PINK := Color("F27DA0")

# --- Pastel backdrop tokens (references 2-4) -------------------------------
const PASTEL_BLUE := Color("7AB8F4")
const PASTEL_CYAN := Color("8FE4DD")
const PASTEL_GREEN := Color("A8E4A0")
const PASTEL_LAVENDER := Color("C9A6EF")
const PASTEL_PINK := Color("F7A6C8")
const PASTEL_PEACH := Color("FFB877")
const SUNNY_TOP := Color("FFD63C")
const SUNNY_MID := Color("FFC01E")
const SUNNY_LOW := Color("FFA20F")

# --- Backwards-compatible aliases used across the codebase -----------------
const BG_DEEP := Color("4E89DE")
const BG_DEEP_2 := Color("9664C2")
const SURFACE := Color("F7E6BB")
const SURFACE_HI := Color("FDF3D8")
const LAVENDER := Color("6B7BA6")
const MUTED := Color("8A97B5")

# --- Additional tokens used by the redesigned screens ----------------------
const CREAM_LIGHT := Color("FDF3D8")
const CREAM_DARK := CREAM_DEEP
const PAPER_GRID := PAPER_LINE
const INK_FAINT := MUTED
const GREEN_LIGHT := Color("6EDB4A")

const HEAD_FONT_PATH := "res://assets/fonts/Fredoka.ttf"
const BODY_FONT_PATH := "res://assets/fonts/Nunito.ttf"

static var _theme: Theme
static var _fonts: Dictionary = {}
static var _icons: Dictionary = {}
static var _weight_tag: int = -1


## Variable-font axes use numeric OpenType tags; a string key is silently
## ignored by the font server, which made every heading render at Light 300.
static func weight_tag() -> int:
	if _weight_tag < 0:
		var ts := TextServerManager.get_primary_interface()
		_weight_tag = ts.name_to_tag("weight")
	return _weight_tag


static func head_font(weight: int = 700) -> Font:
	var key := "head_%d" % weight
	if _fonts.has(key):
		return _fonts[key]
	var fv := FontVariation.new()
	var base: Font = load(HEAD_FONT_PATH)
	fv.base_font = base
	fv.variation_opentype = {weight_tag(): float(weight)}
	_fonts[key] = fv
	return fv


static func body_font(weight: int = 600) -> Font:
	var key := "body_%d" % weight
	if _fonts.has(key):
		return _fonts[key]
	var fv := FontVariation.new()
	var base: Font = load(BODY_FONT_PATH)
	fv.base_font = base
	fv.variation_opentype = {weight_tag(): float(weight)}
	_fonts[key] = fv
	return fv


static func icon(icon_name: String) -> Texture2D:
	if _icons.has(icon_name):
		return _icons[icon_name]
	var path := "res://assets/icons/%s.svg" % icon_name
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path)
	_icons[icon_name] = tex
	return tex


## Rounded stylebox helper. `shadow_offset_y` draws a solid offset copy behind
## the box, which produces the chunky "3D lip" seen on the reference buttons.
static func style_box(
	bg: Color,
	radius: int = 24,
	border: Color = Color(0, 0, 0, 0),
	border_width: int = 0,
	shadow: int = 0,
	shadow_color: Color = Color(0, 0, 0, 0.35),
	margin_h: int = 22,
	margin_v: int = 14,
	shadow_offset_y: float = 0.0
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_color = border
	sb.border_width_left = border_width
	sb.border_width_right = border_width
	sb.border_width_top = border_width
	sb.border_width_bottom = border_width
	sb.shadow_color = shadow_color
	sb.shadow_size = shadow
	sb.shadow_offset = Vector2(0, shadow_offset_y)
	sb.content_margin_left = margin_h
	sb.content_margin_right = margin_h
	sb.content_margin_top = margin_v
	sb.content_margin_bottom = margin_v
	sb.anti_aliasing = true
	return sb


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = body_font(600)
	t.default_font_size = 20

	# --- Labels ------------------------------------------------------------
	t.set_font("font", "Label", body_font(600))
	t.set_font_size("font_size", "Label", 20)
	t.set_color("font_color", "Label", INK)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))
	t.set_constant("shadow_offset_y", "Label", 0)
	t.set_constant("shadow_offset_x", "Label", 0)

	_add_label_variation(t, "DisplayLabel", head_font(800), 76, WHITE, 14, 4)
	_add_label_variation(t, "H1Label", head_font(800), 46, WHITE, 10, 3)
	_add_label_variation(t, "H2Label", head_font(800), 32, WHITE, 8, 2)
	_add_label_variation(t, "H3Label", head_font(700), 24, INK, 0, 0)
	_add_label_variation(t, "BodyLabel", body_font(600), 20, INK, 0, 0)
	_add_label_variation(t, "CaptionLabel", body_font(700), 16, MUTED, 0, 0)
	_add_label_variation(t, "AccentLabel", head_font(700), 22, GREEN, 0, 0)
	# White type sitting on cream / paper needs a dark outline to stay readable.
	_add_label_variation(t, "OutlineLabel", head_font(800), 28, WHITE, 9, 3)
	_add_label_variation(t, "OutlineBodyLabel", body_font(700), 22, WHITE, 7, 2)
	_add_label_variation(t, "OutlineCaptionLabel", body_font(700), 17, WHITE, 6, 2)
	_add_label_variation(t, "CoinLabel", head_font(800), 24, WHITE, 6, 2)
	_add_label_variation(t, "InkLabel", head_font(700), 22, INK, 0, 0)
	_add_label_variation(t, "InkH1Label", head_font(800), 42, INK, 0, 0)
	_add_label_variation(t, "InkH2Label", head_font(800), 30, INK, 0, 0)
	_add_label_variation(t, "LogoLabel", head_font(800), 84, WHITE, 18, 6)

	# --- Panels ------------------------------------------------------------
	t.set_type_variation("CardPanel", "PanelContainer")
	t.set_stylebox("panel", "CardPanel", style_box(SURFACE_HI, 30, WHITE, 3, 20, Color(0.13, 0.20, 0.35, 0.28), 24, 18))
	t.set_type_variation("GlassPanel", "PanelContainer")
	t.set_stylebox("panel", "GlassPanel", style_box(Color(0.973, 0.965, 0.925, 0.97), 34, WHITE, 3, 26, Color(0.13, 0.20, 0.35, 0.30), 26, 20))
	t.set_type_variation("ChipPanel", "PanelContainer")
	t.set_stylebox("panel", "ChipPanel", style_box(Color(1, 1, 1, 0.82), 40, Color(1, 1, 1, 0.9), 2, 8, Color(0.13, 0.20, 0.35, 0.18), 18, 8))
	t.set_type_variation("TargetPanel", "PanelContainer")
	t.set_stylebox("panel", "TargetPanel", style_box(WHITE, 24, WHITE, 2, 16, Color(0.13, 0.20, 0.35, 0.26), 14, 10))
	t.set_type_variation("PaperPanel", "PanelContainer")
	t.set_stylebox("panel", "PaperPanel", style_box(PAPER, 26, WHITE, 3, 18, Color(0.13, 0.20, 0.35, 0.22), 20, 16))
	t.set_type_variation("ToastPanel", "PanelContainer")
	t.set_stylebox("panel", "ToastPanel", style_box(INK, 24, Color(1, 1, 1, 0.15), 2, 12, Color(0, 0, 0, 0.35), 18, 8))

	# --- Progress ----------------------------------------------------------
	t.set_type_variation("PuzzleProgress", "ProgressBar")
	t.set_stylebox("background", "PuzzleProgress", style_box(CREAM_DEEP, 12, Color(0.13, 0.20, 0.35, 0.18), 2, 0, Color(0, 0, 0, 0), 0, 0))
	t.set_stylebox("fill", "PuzzleProgress", style_box(GREEN, 12, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 0))

	# --- Sliders -----------------------------------------------------------
	t.set_type_variation("VolumeSlider", "HSlider")
	var slider_bg := style_box(CREAM_DEEP, 8, Color(0.13, 0.20, 0.35, 0.16), 2, 0, Color(0, 0, 0, 0), 0, 7)
	var slider_fill := style_box(GREEN, 8, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 7)
	var slider_fill_hi := style_box(GREEN.lightened(0.1), 8, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 7)
	t.set_stylebox("slider", "VolumeSlider", slider_bg)
	t.set_stylebox("grabber_area", "VolumeSlider", slider_fill)
	t.set_stylebox("grabber_area_highlight", "VolumeSlider", slider_fill_hi)
	var grabber_tex: Texture2D = load("res://assets/icons/grabber.svg")
	if grabber_tex != null:
		t.set_icon("grabber", "VolumeSlider", grabber_tex)
		t.set_icon("grabber_highlight", "VolumeSlider", grabber_tex)

	# --- Scrollbars --------------------------------------------------------
	t.set_stylebox("scroll", "VScrollBar", style_box(Color(0.13, 0.20, 0.35, 0.10), 6, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 0))
	t.set_stylebox("grabber", "VScrollBar", style_box(Color(0.345, 0.757, 0.227, 0.55), 6, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 0))
	t.set_stylebox("grabber_highlight", "VScrollBar", style_box(Color(0.345, 0.757, 0.227, 0.85), 6, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 0))
	t.set_stylebox("grabber_pressed", "VScrollBar", style_box(GREEN, 6, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), 0, 0))
	t.set_constant("minimum_grab_length", "VScrollBar", 48)

	t.set_stylebox("panel", "PanelContainer", style_box(SURFACE_HI, 28, WHITE, 2, 16, Color(0.13, 0.20, 0.35, 0.24), 20, 16))

	# --- Default buttons (chunky 3D) --------------------------------------
	t.set_stylebox("normal", "Button", style_box(GREEN, 26, INK, 3, 0, GREEN_DARK, 24, 14, 6))
	t.set_stylebox("hover", "Button", style_box(GREEN.lightened(0.08), 26, INK, 3, 0, GREEN_DARK, 24, 14, 7))
	t.set_stylebox("pressed", "Button", style_box(GREEN.darkened(0.08), 26, INK, 3, 0, GREEN_DARK.darkened(0.1), 24, 14, 2))
	t.set_font("font", "Button", head_font(700))
	t.set_font_size("font_size", "Button", 26)
	t.set_color("font_color", "Button", WHITE)
	t.set_color("font_hover_color", "Button", WHITE)
	t.set_color("font_pressed_color", "Button", WHITE)
	t.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.55))
	t.set_color("font_outline_color", "Button", GREEN_DARK.darkened(0.25))
	t.set_constant("outline_size", "Button", 4)

	t.set_stylebox("panel", "PopupMenu", style_box(SURFACE_HI, 20, WHITE, 2, 20))
	t.set_stylebox("panel", "AcceptDialog", style_box(SURFACE_HI, 30, WHITE, 3, 26))
	t.set_stylebox("panel", "ConfirmationDialog", style_box(SURFACE_HI, 30, WHITE, 3, 26))
	t.set_font("font", "AcceptDialog", body_font(600))
	t.set_font("font", "ConfirmationDialog", body_font(600))
	t.set_color("font_color", "AcceptDialog", INK)
	t.set_color("font_color", "ConfirmationDialog", INK)

	t.set_constant("separation", "VBoxContainer", 12)
	t.set_constant("separation", "HBoxContainer", 12)
	t.set_constant("h_separation", "GridContainer", 14)
	t.set_constant("v_separation", "GridContainer", 14)

	_theme = t
	return t


static func _add_label_variation(
	t: Theme,
	variation: String,
	font: Font,
	size: int,
	color: Color,
	outline: int = 0,
	shadow: int = 0
) -> void:
	t.set_type_variation(variation, "Label")
	t.set_font("font", variation, font)
	t.set_font_size("font_size", variation, size)
	t.set_color("font_color", variation, color)
	if outline > 0:
		t.set_color("font_outline_color", variation, INK)
		t.set_constant("outline_size", variation, outline)
	if shadow > 0:
		t.set_color("font_shadow_color", variation, Color(0.08, 0.13, 0.25, 0.35))
		t.set_constant("shadow_offset_x", variation, 0)
		t.set_constant("shadow_offset_y", variation, shadow)
		t.set_constant("shadow_outline_size", variation, 1)


static func apply_safe_area(control: Control, base: int = 18) -> void:
	if control == null:
		return
	var window_size := Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0 or window_size.y <= 0:
		return
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return
	var scale_x := 720.0 / maxf(window_size.x, 1.0)
	var scale_y := 1280.0 / maxf(window_size.y, 1.0)
	var top := float(safe.position.y) * scale_y
	var left := float(safe.position.x) * scale_x
	var bottom := float(window_size.y - safe.end.y) * scale_y
	control.add_theme_constant_override("margin_top", int(maxf(top, float(base))))
	control.add_theme_constant_override("margin_left", int(maxf(left, float(base))))
	control.add_theme_constant_override("margin_right", int(maxf(left, float(base))))
	control.add_theme_constant_override("margin_bottom", int(maxf(bottom, float(base))))


static func format_time(seconds: float) -> String:
	var total := int(round(seconds))
	var mins := total / 60
	var secs := total % 60
	return "%d:%02d" % [mins, secs]
