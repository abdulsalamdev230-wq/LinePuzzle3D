class_name LevelCard
extends Button
## Level selection card: candy-colored by tier, with stars, lock and a green
## outline for the current level.

@export var level_id: int = 1

var level: LevelData
var unlocked: bool = true
var is_current: bool = false
var stars: int = 0

@onready var number_label: Label = %Number
@onready var stars_row: StarRow = %Stars
@onready var lock_icon: TextureRect = %Lock

var _pulse_tween: Tween


func _ready() -> void:
	theme = UITheme.get_theme()
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pivot_offset = size * 0.5
	resized.connect(func() -> void: pivot_offset = size * 0.5)
	button_down.connect(_on_down)
	button_up.connect(_on_up)
	_apply()


func configure(p_level: LevelData, p_unlocked: bool, p_current: bool) -> void:
	level = p_level
	level_id = p_level.id
	unlocked = p_unlocked
	is_current = p_current
	stars = SaveManager.get_stars(level_id)
	if is_node_ready():
		_apply()


func _apply() -> void:
	if level == null:
		return
	var accent := level.accent()
	if accent == UITheme.GOLD:
		accent = Color("e6b12e")
	disabled = not unlocked
	number_label.text = str(level_id)
	number_label.add_theme_font_size_override("font_size", 32)
	number_label.add_theme_color_override("font_color", UITheme.WHITE if unlocked else Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.4))
	number_label.add_theme_constant_override("outline_size", 5 if unlocked else 0)
	stars_row.visible = unlocked
	stars_row.stars = stars
	stars_row.reveal = 1.0
	lock_icon.visible = not unlocked
	lock_icon.modulate = Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.35)

	# Soft pastel tier tint keeps the cards colourful without going dark.
	var bg := accent.lerp(Color.WHITE, 0.42)
	var border := accent.darkened(0.12)
	var border_width := 4
	var shadow := 5.0
	if stars > 0:
		bg = accent.lerp(Color.WHITE, 0.34)
	if is_current and unlocked:
		bg = accent.lerp(Color.WHITE, 0.12)
		border = UITheme.GREEN_DARK
		border_width = 5
		shadow = 8.0
	var normal := UITheme.style_box(bg, 22, border, border_width, 0, UITheme.ORANGE, 6, 6, shadow)
	var hover := UITheme.style_box(bg.lightened(0.08), 22, border, border_width, 0, UITheme.ORANGE, 6, 6, shadow + 2.0)
	var pressed := UITheme.style_box(bg.darkened(0.06), 22, border, border_width, 0, UITheme.ORANGE_DARK, 6, 6, 1.0)
	var disabled_box := UITheme.style_box(UITheme.CREAM_DARK, 22, UITheme.INK_FAINT, 2, 0, Color(0, 0, 0, 0.10), 6, 6, 3.0)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("pressed", pressed)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	add_theme_stylebox_override("disabled", disabled_box)
	modulate = Color.WHITE
	if is_current and unlocked:
		_start_pulse()


func _start_pulse() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		return
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(self, "scale", Vector2.ONE * 1.025, 0.8).set_trans(Tween.TRANS_SINE)
	_pulse_tween.tween_property(self, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_SINE)


func _on_down() -> void:
	if disabled:
		return
	pivot_offset = size * 0.5
	_animate_scale(0.93, 0.07)


func _on_up() -> void:
	_animate_scale(1.0, 0.18)


func _animate_scale(target: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE * target, duration) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func play_reveal(delay: float) -> void:
	modulate.a = 0.0
	scale = Vector2.ONE * 0.86
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "scale", Vector2.ONE, 0.42) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
