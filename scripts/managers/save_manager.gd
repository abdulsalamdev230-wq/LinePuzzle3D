extends Node
## Versioned, validated JSON save system. Progress lives in the Godot user data
## directory and survives updates (additive migration, never a blind wipe).

signal progress_changed
signal settings_changed

const SAVE_VERSION := 2
const DEFAULT_SAVE_PATH := "user://line_puzzle_3d_save.json"

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}


func _ready() -> void:
	load_save()


func _default_settings() -> Dictionary:
	return {
		"music_volume": 0.6,
		"sfx_volume": 0.8,
		"music_enabled": true,
		"sfx_enabled": true,
		"vibration": true,
		"quality": 1,
		"language": "en",
	}


func _default_data() -> Dictionary:
	var now := int(Time.get_unix_time_from_system())
	return {
		"version": SAVE_VERSION,
		"created_at": now,
		"updated_at": now,
		"levels": {},
		"settings": _default_settings(),
		"stats": {"total_moves": 0, "total_hints": 0, "total_play_time": 0.0},
	}


func load_save() -> void:
	data = _default_data()
	var raw := _read_json(save_path)
	if raw.is_empty():
		raw = _read_json(save_path + ".bak")
	if raw.is_empty():
		save_now()
		return
	_merge_loaded(raw)
	save_now()


func save_now() -> bool:
	data["version"] = SAVE_VERSION
	data["updated_at"] = int(Time.get_unix_time_from_system())
	var json := JSON.stringify(data, " ")
	var tmp_path := save_path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: cannot write %s" % tmp_path)
		return false
	f.store_string(json)
	f.close()
	# Keep a last-known-good backup and swap atomically-ish (Windows-safe).
	if FileAccess.file_exists(save_path):
		if FileAccess.file_exists(save_path + ".bak"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + ".bak"))
		DirAccess.copy_absolute(ProjectSettings.globalize_path(save_path), ProjectSettings.globalize_path(save_path + ".bak"))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), ProjectSettings.globalize_path(save_path))
	if err != OK:
		push_error("SaveManager: rename failed (%s)" % err)
		return false
	return true


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var trimmed := text.strip_edges()
	if trimmed.is_empty():
		return {}
	if not trimmed.begins_with("{") or not trimmed.ends_with("}"):
		push_warning("SaveManager: ignoring malformed save %s" % path)
		return {}
	var json := JSON.new()
	if json.parse(trimmed) != OK or typeof(json.data) != TYPE_DICTIONARY:
		push_warning("SaveManager: ignoring malformed save %s" % path)
		return {}
	var parsed: Dictionary = json.data
	return parsed


func _merge_loaded(raw: Dictionary) -> void:
	var levels_raw: Variant = raw.get("levels", {})
	if typeof(levels_raw) == TYPE_DICTIONARY:
		var levels: Dictionary = levels_raw
		for key: Variant in levels.keys():
			var id := int(str(key))
			if id < 1 or id > 999:
				continue
			var rec: Variant = levels[key]
			if typeof(rec) != TYPE_DICTIONARY:
				continue
			data["levels"][str(id)] = _sanitize_record(rec)

	var settings_raw: Variant = raw.get("settings", {})
	if typeof(settings_raw) == TYPE_DICTIONARY:
		var settings: Dictionary = settings_raw
		var defaults := _default_settings()
		for key: String in defaults.keys():
			if settings.has(key):
				data["settings"][key] = _coerce_setting(key, settings[key], defaults[key])

	var stats_raw: Variant = raw.get("stats", {})
	if typeof(stats_raw) == TYPE_DICTIONARY:
		var stats: Dictionary = stats_raw
		for key: String in data["stats"].keys():
			if stats.has(key) and (typeof(stats[key]) == TYPE_INT or typeof(stats[key]) == TYPE_FLOAT):
				data["stats"][key] = stats[key]


func _sanitize_record(rec: Dictionary) -> Dictionary:
	return {
		"completed": bool(rec.get("completed", false)),
		"stars": clampi(int(rec.get("stars", 0)), 0, 3),
		"best_moves": maxi(0, int(rec.get("best_moves", 0))),
		"best_time": maxf(0.0, float(rec.get("best_time", 0.0))),
		"hints": maxi(0, int(rec.get("hints", 0))),
		"attempts": maxi(1, int(rec.get("attempts", 1))),
		"completed_at": maxi(0, int(rec.get("completed_at", 0))),
	}


func _coerce_setting(key: String, value: Variant, fallback: Variant) -> Variant:
	match key:
		"music_volume", "sfx_volume":
			return clampf(float(value), 0.0, 1.0)
		"music_enabled", "sfx_enabled", "vibration":
			return bool(value)
		"quality":
			return clampi(int(value), 0, 2)
		"language":
			var lang := str(value)
			return lang if lang.length() in [2, 5] else str(fallback)
	return fallback


# ---------------------------------------------------------------- progress API
func get_level_record(id: int) -> Dictionary:
	return data.get("levels", {}).get(str(id), {})


func is_completed(id: int) -> bool:
	return bool(get_level_record(id).get("completed", false))


func get_stars(id: int) -> int:
	return int(get_level_record(id).get("stars", 0))


func total_stars() -> int:
	var total: int = 0
	for rec: Dictionary in data.get("levels", {}).values():
		total += int(rec.get("stars", 0))
	return total


func completed_count() -> int:
	var count: int = 0
	for rec: Dictionary in data.get("levels", {}).values():
		if bool(rec.get("completed", false)):
			count += 1
	return count


func highest_unlocked() -> int:
	var highest: int = 1
	for key: String in data.get("levels", {}).keys():
		var rec: Dictionary = data["levels"][key]
		if bool(rec.get("completed", false)):
			highest = maxi(highest, int(key) + 1)
	return highest


func record_attempt(id: int) -> void:
	var key := str(id)
	var rec: Dictionary = data["levels"].get(key, {})
	rec["attempts"] = int(rec.get("attempts", 0)) + 1
	if not rec.has("stars"):
		rec["stars"] = 0
		rec["completed"] = false
		rec["best_moves"] = 0
		rec["best_time"] = 0.0
		rec["hints"] = 0
	data["levels"][key] = rec
	progress_changed.emit()


## Returns the stars awarded for this run (may differ from stored best).
func record_completion(id: int, stars: int, moves: int, seconds: float, hints: int) -> int:
	stars = clampi(stars, 1, 3)
	var key := str(id)
	var rec: Dictionary = data["levels"].get(key, {
		"completed": false, "stars": 0, "best_moves": 0, "best_time": 0.0,
		"hints": 0, "attempts": 1,
	})
	# `hints` legitimately reaches 0, so it cannot use 0 as an "unset" sentinel
	# the way best_moves/best_time do. Only take the minimum once the level has
	# actually been completed before; otherwise a first 0-hint solve would be
	# overwritten by a later, worse run.
	var was_completed := bool(rec.get("completed", false))
	rec["completed"] = true
	rec["stars"] = maxi(int(rec.get("stars", 0)), stars)
	rec["best_moves"] = moves if int(rec.get("best_moves", 0)) <= 0 else mini(int(rec["best_moves"]), moves)
	rec["best_time"] = seconds if float(rec.get("best_time", 0.0)) <= 0.0 else minf(float(rec["best_time"]), seconds)
	rec["hints"] = mini(int(rec.get("hints", hints)), hints) if was_completed else hints
	rec["attempts"] = maxi(1, int(rec.get("attempts", 1)))
	rec["completed_at"] = int(Time.get_unix_time_from_system())
	data["levels"][key] = rec
	data["stats"]["total_moves"] = int(data["stats"].get("total_moves", 0)) + moves
	data["stats"]["total_hints"] = int(data["stats"].get("total_hints", 0)) + hints
	data["stats"]["total_play_time"] = float(data["stats"].get("total_play_time", 0.0)) + seconds
	progress_changed.emit()
	save_now()
	return stars


func reset_progress() -> void:
	data["levels"] = {}
	data["stats"] = {"total_moves": 0, "total_hints": 0, "total_play_time": 0.0}
	progress_changed.emit()
	save_now()


# ---------------------------------------------------------------- settings API
func get_setting(key: String, fallback: Variant = null) -> Variant:
	return data.get("settings", {}).get(key, _default_settings().get(key, fallback))


func set_setting(key: String, value: Variant) -> void:
	data["settings"][key] = value
	settings_changed.emit()
	save_now()
