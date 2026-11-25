extends Control
## Level information sheet: target preview, tier, best result and a real play
## button. Opened from a level card; closes itself or starts the level.

signal play_requested(level_id: int)

@onready var panel: PanelContainer = %Panel
@onready var title: Label = %Title
@onready var tier_label: Label = %TierLabel
@onready var preview: TargetPreview = %Preview
@onready var stars_row: StarRow = %Stars
@onready var stats: Label = %Stats

var level: LevelData


func _ready() -> void:
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	%CloseBtn.pressed.connect(_close)
	%BackBtn.pressed.connect(_close)
	%PlayBtn.pressed.connect(_play)
	_animate_in()


func setup(p_level: LevelData) -> void:
	level = p_level
	if title == null:
		return
	title.text = "LEVEL %d" % level.id
	tier_label.text = "%s  ·  %d LINES" % [LevelData.tier_label(level.tier).to_upper(), level.target_count()]
	preview.set_level(level)
	var stars := SaveManager.get_stars(level.id)
	stars_row.set_stars(stars, false)
	stars_row.reveal = 1.0
	var data := SaveManager.get_level_record(level.id)
	if data.is_empty():
		stats.text = "Not played yet"
	else:
		var moves := int(data.get("best_moves", 0))
		var seconds := float(data.get("best_time", 0.0))
		stats.text = "Best: %d stars  ·  %d moves  ·  %s" % [stars, moves, UITheme.format_time(seconds)]


func _play() -> void:
	if level == null:
		return
	AudioManager.play_sfx("click", -2.0)
	play_requested.emit(level.id)


var _closing: bool = false


func _close() -> void:
	if _closing:
		return
	_closing = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.14)
	await tween.finished
	queue_free()


func _animate_in() -> void:
	modulate.a = 0.0
	panel.scale = Vector2.ONE * 0.9
	panel.pivot_offset = panel.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.18)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.36) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_close()
