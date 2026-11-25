extends Node
## Central settings: volumes, haptics and graphics quality. AudioManager reacts
## through the `changed` signal, gameplay reacts through `quality_preset()`.

signal changed(key: String, value: Variant)

const QUALITY_PRESETS := [
	{
		"name": "Low", "msaa": Viewport.MSAA_DISABLED, "shadows": false,
		"particles": 0.0, "shadow_size": 1024, "extra_lights": false,
		"description": "Best performance on older phones",
	},
	{
		"name": "Medium", "msaa": Viewport.MSAA_4X, "shadows": true,
		"particles": 0.6, "shadow_size": 1536, "extra_lights": true,
		"description": "Balanced visuals and speed",
	},
	{
		"name": "High", "msaa": Viewport.MSAA_4X, "shadows": true,
		"particles": 1.0, "shadow_size": 2048, "extra_lights": true,
		"description": "Sharpest lines and shadows",
	},
]


func _ready() -> void:
	SaveManager.settings_changed.connect(_on_save_settings_changed)
	apply_all.call_deferred()


func music_volume() -> float:
	return float(SaveManager.get_setting("music_volume", 0.6))


func sfx_volume() -> float:
	return float(SaveManager.get_setting("sfx_volume", 0.8))


func music_enabled() -> bool:
	return bool(SaveManager.get_setting("music_enabled", true))


func sfx_enabled() -> bool:
	return bool(SaveManager.get_setting("sfx_enabled", true))


func vibration_enabled() -> bool:
	return bool(SaveManager.get_setting("vibration", true))


func quality_index() -> int:
	return clampi(int(SaveManager.get_setting("quality", 1)), 0, 2)


func quality_preset() -> Dictionary:
	return QUALITY_PRESETS[quality_index()]


func set_music_volume(value: float) -> void:
	SaveManager.set_setting("music_volume", clampf(value, 0.0, 1.0))


func set_sfx_volume(value: float) -> void:
	SaveManager.set_setting("sfx_volume", clampf(value, 0.0, 1.0))


func set_music_enabled(value: bool) -> void:
	SaveManager.set_setting("music_enabled", value)


func set_sfx_enabled(value: bool) -> void:
	SaveManager.set_setting("sfx_enabled", value)


func set_vibration(value: bool) -> void:
	SaveManager.set_setting("vibration", value)
	if value:
		vibrate(30)


func set_quality(index: int) -> void:
	SaveManager.set_setting("quality", clampi(index, 0, 2))


func vibrate(ms: int = 18) -> void:
	if vibration_enabled() and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)


func apply_all() -> void:
	_apply_audio()
	_apply_graphics()


func _apply_audio() -> void:
	var music_db := linear_to_db(maxf(music_volume(), 0.0001))
	var sfx_db := linear_to_db(maxf(sfx_volume(), 0.0001))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), music_db)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), sfx_db)
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not music_enabled())
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not sfx_enabled())


func _apply_graphics() -> void:
	var preset := quality_preset()
	var root := get_tree().root if is_inside_tree() else null
	if root != null:
		root.msaa_3d = int(preset["msaa"])


func _on_save_settings_changed() -> void:
	apply_all()
	changed.emit("", null)
