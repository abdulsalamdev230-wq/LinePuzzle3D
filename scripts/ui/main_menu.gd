extends Control
## Main menu: logo entrance, 3D showcase backdrop, play/levels/settings and
## quick audio toggles.

@onready var logo_group: Control = %LogoGroup
@onready var play_btn: GameButton = %PlayBtn
@onready var levels_btn: GameButton = %LevelsBtn
@onready var settings_btn: GameButton = %SettingsBtn
@onready var continue_label: Label = %ContinueLabel
@onready var stats_label: Label = %StatsLabel
@onready var music_toggle: GameButton = %MusicToggle
@onready var sound_toggle: GameButton = %SoundToggle
@onready var buttons_column: VBoxContainer = %ButtonsColumn
@onready var how_to_btn: GameButton = %HowToBtn
@onready var top_stars: Label = %TopStars


func _ready() -> void:
	theme = UITheme.get_theme()
	UITheme.apply_safe_area(%TopBar, 18)
	UITheme.apply_safe_area(%BottomArea, 18)
	AudioManager.play_music("menu")
	_refresh_state()
	play_btn.pressed.connect(_on_play)
	levels_btn.pressed.connect(func() -> void: SceneManager.goto("level_select"))
	settings_btn.pressed.connect(func() -> void: SceneManager.goto("settings"))
	how_to_btn.pressed.connect(func() -> void: SceneManager.goto("how_to_play"))
	music_toggle.pressed.connect(_toggle_music)
	sound_toggle.pressed.connect(_toggle_sound)
	_animate_in()


func _refresh_state() -> void:
	var next_id := GameManager.continue_level_id()
	var next_level := LevelManager.get_level(next_id)
	continue_label.text = "CONTINUE · LEVEL %d" % next_id
	if next_level != null:
		continue_label.add_theme_color_override("font_color", UITheme.WHITE)
	var stars := SaveManager.total_stars()
	var total_levels := LevelManager.total_levels()
	stats_label.text = "%d / %d SOLVED     ·     %d STARS" % [SaveManager.completed_count(), total_levels, stars]
	top_stars.text = "%d STARS" % stars
	play_btn.disabled = total_levels == 0
	_refresh_audio_buttons()


func _refresh_audio_buttons() -> void:
	var music_on := SettingsManager.music_enabled()
	music_toggle.icon_name = "music_on" if music_on else "music_off"
	music_toggle.icon = UITheme.icon(music_toggle.icon_name)
	music_toggle.set_toggle_state(music_on)
	var sfx_on := SettingsManager.sfx_enabled()
	sound_toggle.icon_name = "sound_on" if sfx_on else "sound_off"
	sound_toggle.icon = UITheme.icon(sound_toggle.icon_name)
	sound_toggle.set_toggle_state(sfx_on)


func _toggle_music() -> void:
	SettingsManager.set_music_enabled(not SettingsManager.music_enabled())
	_refresh_audio_buttons()
	if SettingsManager.music_enabled():
		AudioManager.play_music("menu")


func _toggle_sound() -> void:
	SettingsManager.set_sfx_enabled(not SettingsManager.sfx_enabled())
	_refresh_audio_buttons()
	AudioManager.play_sfx("click", -4.0)


func _on_play() -> void:
	if SceneManager.is_transitioning():
		return
	var level_id := GameManager.continue_level_id()
	GameManager.start_level(level_id)
	SceneManager.goto("gameplay")


func _animate_in() -> void:
	logo_group.modulate.a = 0.0
	logo_group.scale = Vector2.ONE * 0.92
	logo_group.pivot_offset = logo_group.size * 0.5
	buttons_column.modulate.a = 0.0
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(logo_group, "modulate:a", 1.0, 0.5)
	tween.tween_property(logo_group, "scale", Vector2.ONE, 0.6) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(buttons_column, "modulate:a", 1.0, 0.5).set_delay(0.2)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
