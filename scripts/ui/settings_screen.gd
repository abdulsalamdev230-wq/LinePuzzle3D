extends Control
## Settings: audio, feedback, graphics quality, language readiness and a
## confirmed progress reset.

@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var music_value: Label = %MusicValue
@onready var sfx_value: Label = %SfxValue
@onready var music_toggle: GameButton = %MusicToggle
@onready var sfx_toggle: GameButton = %SfxToggle
@onready var vibration_btn: GameButton = %VibrationBtn
@onready var quality_desc: Label = %QualityDesc
@onready var progress_summary: Label = %ProgressSummary

const CONFIRM_SCENE := preload("res://scenes/dialogs/confirm_dialog.tscn")

var _quality_buttons: Array[GameButton] = []
var _confirm: Control


func _ready() -> void:
	theme = UITheme.get_theme()
	UITheme.apply_safe_area(%Header, 18)
	AudioManager.play_music("menu")
	%BackBtn.pressed.connect(_go_back)
	%ResetBtn.pressed.connect(_ask_reset)
	music_slider.value = SettingsManager.music_volume() * 100.0
	sfx_slider.value = SettingsManager.sfx_volume() * 100.0
	_update_value_labels()
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	music_toggle.pressed.connect(_toggle_music)
	sfx_toggle.pressed.connect(_toggle_sfx)
	vibration_btn.pressed.connect(_toggle_vibration)
	_quality_buttons.clear()
	_quality_buttons.append(%QualityLow)
	_quality_buttons.append(%QualityMedium)
	_quality_buttons.append(%QualityHigh)
	for i in _quality_buttons.size():
		_quality_buttons[i].pressed.connect(_set_quality.bind(i))
	_refresh_all()


func _refresh_all() -> void:
	_refresh_audio_buttons()
	var vibrates := SettingsManager.vibration_enabled()
	vibration_btn.text = "VIBRATION ON" if vibrates else "VIBRATION OFF"
	vibration_btn.set_toggle_state(vibrates)
	vibration_btn.icon = UITheme.icon("vibration")
	_refresh_quality()
	_refresh_progress()


func _refresh_audio_buttons() -> void:
	var music_on := SettingsManager.music_enabled()
	music_toggle.text = "MUSIC ON" if music_on else "MUSIC OFF"
	music_toggle.icon = UITheme.icon("music_on" if music_on else "music_off")
	music_toggle.set_toggle_state(music_on)
	var sfx_on := SettingsManager.sfx_enabled()
	sfx_toggle.text = "SOUND ON" if sfx_on else "SOUND OFF"
	sfx_toggle.icon = UITheme.icon("sound_on" if sfx_on else "sound_off")
	sfx_toggle.set_toggle_state(sfx_on)


func _refresh_quality() -> void:
	var index := SettingsManager.quality_index()
	for i in _quality_buttons.size():
		_quality_buttons[i].set_active_variant(i == index)
	quality_desc.text = str(SettingsManager.QUALITY_PRESETS[index]["description"])


func _refresh_progress() -> void:
	progress_summary.text = "%d of %d levels solved  ·  %d stars earned" % [
		SaveManager.completed_count(), LevelManager.total_levels(), SaveManager.total_stars()
	]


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
	_refresh_audio_buttons()
	if SettingsManager.music_enabled():
		AudioManager.play_music("menu")


func _toggle_sfx() -> void:
	SettingsManager.set_sfx_enabled(not SettingsManager.sfx_enabled())
	_refresh_audio_buttons()
	AudioManager.play_sfx("click", -3.0)


func _toggle_vibration() -> void:
	SettingsManager.set_vibration(not SettingsManager.vibration_enabled())
	_refresh_all()


func _set_quality(index: int) -> void:
	SettingsManager.set_quality(index)
	_refresh_quality()
	AudioManager.play_sfx("click", -3.0)


func _ask_reset() -> void:
	if _confirm != null and is_instance_valid(_confirm):
		return
	_confirm = CONFIRM_SCENE.instantiate()
	add_child(_confirm)
	_confirm.setup(
		"RESET ALL PROGRESS?",
		"This erases every completed level, star and unlocked puzzle. It cannot be undone.",
		"RESET EVERYTHING",
		"KEEP MY STARS",
		true
	)
	_confirm.confirmed.connect(_reset_progress)
	_confirm.tree_exited.connect(func() -> void: _confirm = null)


func _reset_progress() -> void:
	SaveManager.reset_progress()
	GameManager.current_level_id = 1
	_refresh_progress()
	AudioManager.play_sfx("unlock", -4.0)


func _go_back() -> void:
	SceneManager.goto("menu")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# The reset confirmation sheet owns back while it is open.
		if _confirm != null and is_instance_valid(_confirm):
			return
		_go_back()
