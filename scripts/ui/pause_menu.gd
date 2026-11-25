extends Control
## Pause overlay. Pauses the tree, keeps processing itself, offers resume,
## restart, navigation and quick sound controls.

signal resume_requested
signal restart_requested
signal levels_requested
signal menu_requested

const CONFIRM_SCENE := preload("res://scenes/dialogs/confirm_dialog.tscn")

@onready var panel: PanelContainer = %Panel
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var music_value: Label = %MusicValue
@onready var sfx_value: Label = %SfxValue
@onready var music_toggle: GameButton = %MusicToggle
@onready var sfx_toggle: GameButton = %SfxToggle

var _closing: bool = false
var _confirm: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().paused = true
	AudioManager.play_sfx("pause", -3.0)
	music_slider.value = SettingsManager.music_volume() * 100.0
	sfx_slider.value = SettingsManager.sfx_volume() * 100.0
	_update_value_labels()
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	_refresh_toggles()
	music_toggle.pressed.connect(_toggle_music)
	sfx_toggle.pressed.connect(_toggle_sfx)
	%ResumeBtn.pressed.connect(_request_resume)
	%RestartBtn.pressed.connect(func() -> void: restart_requested.emit())
	%LevelsBtn.pressed.connect(func() -> void: levels_requested.emit())
	%HomeBtn.pressed.connect(_confirm_home)
	%CloseBtn.pressed.connect(_request_resume)
	_animate_in()


func _animate_in() -> void:
	modulate.a = 0.0
	panel.scale = Vector2.ONE * 0.9
	panel.pivot_offset = panel.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.18)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.34) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _request_resume() -> void:
	if _closing:
		return
	_closing = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.14)
	await tween.finished
	resume_requested.emit()


func _confirm_home() -> void:
	if _confirm != null and is_instance_valid(_confirm):
		return
	_confirm = CONFIRM_SCENE.instantiate()
	add_child(_confirm)
	_confirm.setup(
		"LEAVE THE PUZZLE?",
		"Your current line will be lost. Completed levels and stars are already saved.",
		"GO HOME",
		"KEEP PLAYING"
	)
	_confirm.confirmed.connect(func() -> void: menu_requested.emit())
	_confirm.tree_exited.connect(func() -> void: _confirm = null)


func _on_music_changed(value: float) -> void:
	SettingsManager.set_music_volume(value * 0.01)
	_update_value_labels()


func _on_sfx_changed(value: float) -> void:
	SettingsManager.set_sfx_volume(value * 0.01)
	_update_value_labels()


func _update_value_labels() -> void:
	music_value.text = "%d%%" % int(round(music_slider.value))
	sfx_value.text = "%d%%" % int(round(sfx_slider.value))


func _toggle_music() -> void:
	SettingsManager.set_music_enabled(not SettingsManager.music_enabled())
	_refresh_toggles()
	if SettingsManager.music_enabled():
		AudioManager.play_music("game")


func _toggle_sfx() -> void:
	SettingsManager.set_sfx_enabled(not SettingsManager.sfx_enabled())
	_refresh_toggles()


func _refresh_toggles() -> void:
	var music_on := SettingsManager.music_enabled()
	music_toggle.text = "MUSIC ON" if music_on else "MUSIC OFF"
	music_toggle.icon_name = "music_on" if music_on else "music_off"
	music_toggle.icon = UITheme.icon(music_toggle.icon_name)
	music_toggle.set_toggle_state(music_on)
	var sfx_on := SettingsManager.sfx_enabled()
	sfx_toggle.text = "SOUND ON" if sfx_on else "SOUND OFF"
	sfx_toggle.icon_name = "sound_on" if sfx_on else "sound_off"
	sfx_toggle.icon = UITheme.icon(sfx_toggle.icon_name)
	sfx_toggle.set_toggle_state(sfx_on)


func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# The leave-confirmation sheet owns back while it is open.
		if _confirm != null and is_instance_valid(_confirm):
			return
		_request_resume()
