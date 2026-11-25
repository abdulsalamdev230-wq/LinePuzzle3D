class_name GameButton
extends Button
## Chunky reference-style button. Variants: primary (green pill), secondary
## (cream pill), soft (gold pill), ghost, danger, circle (filled round icon),
## icon (cream round icon) and toggle (green when on, cream when off).

@export_enum("primary", "secondary", "ghost", "soft", "danger", "icon", "circle", "toggle") var variant: String = "primary"
@export var icon_name: String = ""
@export var accent: Color = UITheme.GREEN
@export var play_click: bool = true

var _scale_tween: Tween
var _toggle_on: bool = true


func _ready() -> void:
	theme = UITheme.get_theme()
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_font_override("font", UITheme.head_font(700))
	add_theme_font_size_override("font_size", 25)
	if icon_name != "":
		icon = UITheme.icon(icon_name)
		expand_icon = true
		add_theme_constant_override("icon_max_width", 32 if variant in ["toggle", "circle", "icon"] else 28)
	_apply_variant()
	pivot_offset = size * 0.5
	resized.connect(_on_resized)
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)
	if play_click:
		pressed.connect(_on_pressed_sound)


func _apply_variant() -> void:
	var text_color := UITheme.INK
	var icon_color := UITheme.INK
	var radius := 34
	var height := 74
	var margin_h := 26
	var margin_v := 16
	var shadow_color := UITheme.ORANGE
	var shadow_offset := 6.0
	match variant:
		"primary":
			_set_box("normal", UITheme.style_box(UITheme.GREEN, radius, UITheme.INK, 4, 0, UITheme.GREEN_DARK, margin_h, margin_v, 7.0))
			_set_box("hover", UITheme.style_box(UITheme.GREEN_LIGHT, radius, UITheme.INK, 4, 0, UITheme.GREEN_DARK, margin_h, margin_v, 9.0))
			_set_box("pressed", UITheme.style_box(UITheme.GREEN.darkened(0.08), radius, UITheme.INK, 4, 0, UITheme.GREEN_DARK, margin_h, margin_v, 2.0))
			text_color = UITheme.WHITE
			icon_color = UITheme.WHITE
			height = 76
		"secondary":
			_set_box("normal", UITheme.style_box(UITheme.CREAM_LIGHT, radius, UITheme.INK, 3, 0, UITheme.ORANGE, margin_h, margin_v, 6.0))
			_set_box("hover", UITheme.style_box(UITheme.PAPER, radius, UITheme.INK, 3, 0, UITheme.ORANGE, margin_h, margin_v, 8.0))
			_set_box("pressed", UITheme.style_box(UITheme.CREAM_DARK, radius, UITheme.INK, 3, 0, UITheme.ORANGE_DARK, margin_h, margin_v, 2.0))
			height = 66
		"ghost":
			_set_box("normal", UITheme.style_box(Color(1, 1, 1, 0.0), radius, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), margin_h, margin_v))
			_set_box("hover", UITheme.style_box(Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.07), radius, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), margin_h, margin_v))
			_set_box("pressed", UITheme.style_box(Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.13), radius, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), margin_h, margin_v))
			text_color = UITheme.INK_SOFT
			icon_color = UITheme.INK
			height = 56
			shadow_offset = 0.0
		"soft":
			var soft_bg := accent if accent != UITheme.GREEN else UITheme.GOLD
			var soft_shadow := soft_bg.darkened(0.28)
			_set_box("normal", UITheme.style_box(soft_bg, radius, UITheme.INK, 3, 0, soft_shadow, margin_h, margin_v, 6.0))
			_set_box("hover", UITheme.style_box(soft_bg.lightened(0.08), radius, UITheme.INK, 3, 0, soft_shadow, margin_h, margin_v, 8.0))
			_set_box("pressed", UITheme.style_box(soft_bg.darkened(0.06), radius, UITheme.INK, 3, 0, soft_shadow, margin_h, margin_v, 2.0))
			text_color = UITheme.INK
			icon_color = UITheme.INK
			height = 66
		"danger":
			_set_box("normal", UITheme.style_box(UITheme.RED, radius, UITheme.INK, 4, 0, UITheme.RED.darkened(0.32), margin_h, margin_v, 6.0))
			_set_box("hover", UITheme.style_box(UITheme.RED.lightened(0.08), radius, UITheme.INK, 4, 0, UITheme.RED.darkened(0.32), margin_h, margin_v, 8.0))
			_set_box("pressed", UITheme.style_box(UITheme.RED.darkened(0.08), radius, UITheme.INK, 4, 0, UITheme.RED.darkened(0.4), margin_h, margin_v, 2.0))
			text_color = UITheme.WHITE
			icon_color = UITheme.WHITE
			height = 66
		"icon":
			radius = 32
			_set_box("normal", UITheme.style_box(UITheme.CREAM_LIGHT, radius, UITheme.INK, 3, 0, UITheme.ORANGE, 12, 12, 5.0))
			_set_box("hover", UITheme.style_box(UITheme.PAPER, radius, UITheme.INK, 3, 0, UITheme.ORANGE, 12, 12, 7.0))
			_set_box("pressed", UITheme.style_box(UITheme.CREAM_DARK, radius, UITheme.INK, 3, 0, UITheme.ORANGE_DARK, 12, 12, 1.0))
			custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 64.0), maxf(custom_minimum_size.y, 64.0))
			height = 64
		"circle":
			radius = 64
			_set_box("normal", UITheme.style_box(accent, radius, UITheme.INK, 4, 0, accent.darkened(0.3), 12, 12, 6.0))
			_set_box("hover", UITheme.style_box(accent.lightened(0.1), radius, UITheme.INK, 4, 0, accent.darkened(0.3), 12, 12, 8.0))
			_set_box("pressed", UITheme.style_box(accent.darkened(0.08), radius, UITheme.INK, 4, 0, accent.darkened(0.35), 12, 12, 2.0))
			text_color = UITheme.WHITE
			icon_color = UITheme.WHITE
			custom_minimum_size = Vector2(maxf(custom_minimum_size.x, 66.0), maxf(custom_minimum_size.y, 66.0))
			height = 66
		"toggle":
			radius = 36
			if _toggle_on:
				_set_box("normal", UITheme.style_box(UITheme.GREEN, radius, UITheme.INK, 3, 0, UITheme.GREEN_DARK, margin_h, margin_v, 5.0))
				_set_box("hover", UITheme.style_box(UITheme.GREEN_LIGHT, radius, UITheme.INK, 3, 0, UITheme.GREEN_DARK, margin_h, margin_v, 7.0))
				_set_box("pressed", UITheme.style_box(UITheme.GREEN.darkened(0.08), radius, UITheme.INK, 3, 0, UITheme.GREEN_DARK, margin_h, margin_v, 1.0))
				text_color = UITheme.WHITE
				icon_color = UITheme.WHITE
			else:
				_set_box("normal", UITheme.style_box(UITheme.CREAM_LIGHT, radius, UITheme.INK, 3, 0, UITheme.ORANGE, margin_h, margin_v, 5.0))
				_set_box("hover", UITheme.style_box(UITheme.PAPER, radius, UITheme.INK, 3, 0, UITheme.ORANGE, margin_h, margin_v, 7.0))
				_set_box("pressed", UITheme.style_box(UITheme.CREAM_DARK, radius, UITheme.INK, 3, 0, UITheme.ORANGE_DARK, margin_h, margin_v, 1.0))
				text_color = UITheme.INK_SOFT
				icon_color = UITheme.INK
			height = 62
	_set_disabled_box(radius)
	add_theme_color_override("font_color", text_color)
	add_theme_color_override("font_hover_color", text_color)
	add_theme_color_override("font_pressed_color", text_color)
	add_theme_color_override("font_disabled_color", Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.4))
	add_theme_color_override("icon_normal_color", icon_color)
	add_theme_color_override("icon_hover_color", icon_color)
	add_theme_color_override("icon_pressed_color", icon_color)
	add_theme_color_override("icon_disabled_color", Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.35))
	add_theme_constant_override("outline_size", 3 if text_color == UITheme.WHITE and variant in ["primary", "danger", "circle", "toggle"] else 0)
	add_theme_color_override("font_outline_color", UITheme.INK)
	if variant not in ["icon", "circle"]:
		custom_minimum_size.y = maxf(custom_minimum_size.y, height)
	if shadow_offset <= 0.0:
		pass


func _set_box(state: String, box: StyleBoxFlat) -> void:
	add_theme_stylebox_override(state, box)


func _set_disabled_box(radius: int) -> void:
	var disabled := UITheme.style_box(UITheme.CREAM_DARK, radius, UITheme.INK_FAINT, 2, 0, Color(0, 0, 0, 0.08), 22, 14)
	add_theme_stylebox_override("disabled", disabled)


func _on_resized() -> void:
	pivot_offset = size * 0.5


func _on_hover(inside: bool) -> void:
	if disabled:
		return
	if OS.has_feature("mobile"):
		return
	_animate_scale(Vector2(1.03, 1.03) if inside else Vector2.ONE, 0.12)


func _on_button_down() -> void:
	if disabled:
		return
	pivot_offset = size * 0.5
	_animate_scale(Vector2(0.94, 0.94), 0.07)


func _on_button_up() -> void:
	_animate_scale(Vector2.ONE, 0.16)


func _animate_scale(target: Vector2, duration: float) -> void:
	if _scale_tween != null and _scale_tween.is_valid():
		_scale_tween.kill()
	_scale_tween = create_tween()
	_scale_tween.tween_property(self, "scale", target, duration) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_pressed_sound() -> void:
	AudioManager.play_sfx("click", -2.0)


func set_active_variant(is_active: bool) -> void:
	variant = "primary" if is_active else "secondary"
	_apply_variant()


func set_toggle_state(is_on: bool) -> void:
	_toggle_on = is_on
	if variant == "toggle":
		_apply_variant()
	else:
		accent = UITheme.GREEN if is_on else UITheme.INK_FAINT
		add_theme_color_override("icon_normal_color", UITheme.WHITE if is_on else UITheme.INK_SOFT)
		modulate = Color(1, 1, 1, 1.0 if is_on else 0.85)
