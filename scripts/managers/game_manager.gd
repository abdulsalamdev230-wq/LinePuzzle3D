extends Node
## Session-level state shared across screens: active level, last result and
## small convenience helpers used by the UI.

signal level_started(level_id: int)
signal level_finished(result: Dictionary)

var current_level_id: int = 1
var last_result: Dictionary = {}
var current_screen: String = "splash"
var play_started_ms: int = 0


func _ready() -> void:
	current_level_id = clampi(SaveManager.highest_unlocked(), 1, maxi(1, LevelManager.total_levels()))


func start_level(id: int) -> void:
	if LevelManager.total_levels() == 0:
		return
	current_level_id = clampi(id, 1, LevelManager.total_levels())
	play_started_ms = Time.get_ticks_msec()
	SaveManager.record_attempt(current_level_id)
	level_started.emit(current_level_id)


func elapsed_seconds() -> float:
	if play_started_ms <= 0:
		return 0.0
	return float(Time.get_ticks_msec() - play_started_ms) / 1000.0


func finish_level(stars: int, moves: int, hints: int) -> Dictionary:
	var seconds := elapsed_seconds()
	var stored_stars := SaveManager.record_completion(current_level_id, stars, moves, seconds, hints)
	if stored_stars > stars:
		stars = stored_stars
	last_result = {
		"level_id": current_level_id,
		"stars": stars,
		"moves": moves,
		"seconds": seconds,
		"hints": hints,
		"next_id": LevelManager.next_level_id(current_level_id),
	}
	level_finished.emit(last_result)
	return last_result


func vibrate(ms: int = 16) -> void:
	SettingsManager.vibrate(ms)


func continue_level_id() -> int:
	return clampi(SaveManager.highest_unlocked(), 1, maxi(1, LevelManager.total_levels()))


func has_next_level() -> bool:
	return LevelManager.next_level_id(current_level_id) > 0


func audio_play_music(track: String) -> void:
	AudioManager.play_music(track)
