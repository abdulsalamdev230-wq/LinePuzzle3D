extends Control
## Friendly failure overlay with retry, lifeline hint and level navigation.

signal retry_requested
signal hint_requested
signal levels_requested
signal home_requested

@onready var panel: PanelContainer = %Panel
@onready var title: Label = %Title
@onready var subtitle: Label = %Subtitle


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	%RetryBtn.pressed.connect(func() -> void: retry_requested.emit())
	%HintBtn.pressed.connect(func() -> void: hint_requested.emit())
	%LevelsBtn.pressed.connect(func() -> void: levels_requested.emit())
	%HomeBtn.pressed.connect(func() -> void: home_requested.emit())
	_animate_in()


func setup(level: LevelData) -> void:
	title.text = "ALMOST!"
	subtitle.text = "Level %d allows %d stray lines at once. Erase one and try a cleaner route — you are close." % [level.id, level.wrong_limit]


func _animate_in() -> void:
	modulate.a = 0.0
	panel.scale = Vector2.ONE * 0.9
	panel.pivot_offset = panel.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.2)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.36) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# A small apologetic wobble.
	tween.chain().tween_property(panel, "rotation", deg_to_rad(-1.2), 0.08)
	tween.tween_property(panel, "rotation", deg_to_rad(1.0), 0.1)
	tween.tween_property(panel, "rotation", 0.0, 0.12)
