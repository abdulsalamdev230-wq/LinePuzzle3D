extends Control
## Level completed overlay: crown, stars, saved star reward, stats and routing.

signal next_requested
signal replay_requested
signal menu_requested
signal home_requested

@onready var panel: PanelContainer = %Panel
@onready var title: Label = %Title
@onready var subtitle: Label = %Subtitle
@onready var message: Label = %Message
@onready var stars_row: StarRow = %Stars
@onready var stats: Label = %Stats
@onready var reward: Label = %Reward
@onready var next_btn: GameButton = %NextBtn

var _result: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	next_btn.pressed.connect(func() -> void: next_requested.emit())
	%ReplayBtn.pressed.connect(func() -> void: replay_requested.emit())
	%MenuBtn.pressed.connect(func() -> void: menu_requested.emit())
	%HomeBtn.pressed.connect(func() -> void: home_requested.emit())
	_animate_in()


func setup(result: Dictionary, level: LevelData) -> void:
	_result = result
	var stars := int(result.get("stars", 1))
	title.text = "LEVEL COMPLETE"
	subtitle.text = "%s  ·  Level %d" % [LevelData.tier_label(level.tier), level.id]
	message.text = _message_for(stars)
	message.add_theme_color_override("font_color", UITheme.INK)
	reward.text = "+%d" % (stars * 5)
	stars_row.set_stars(0, false)
	stars_row.reveal = 0.0
	stats.text = "MOVES  %d      TIME  %s" % [int(result.get("moves", 0)), UITheme.format_time(float(result.get("seconds", 0.0)))]
	next_btn.visible = int(result.get("next_id", 0)) > 0
	if not next_btn.visible:
		%ReplayBtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_animate_stars(stars)


func _message_for(stars: int) -> String:
	match stars:
		3:
			return "Flawless line work!"
		2:
			return "Beautifully done!"
		_:
			return "Solved — keep sharpening that line"


func _animate_in() -> void:
	modulate.a = 0.0
	panel.scale = Vector2.ONE * 0.86
	panel.pivot_offset = panel.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.25)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.45) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _animate_stars(stars: int) -> void:
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return
	stars_row.set_stars(stars, true)
	for i in stars:
		AudioManager.play_sfx("star", -5.0, 1.0 + i * 0.08)
		await get_tree().create_timer(0.18).timeout
