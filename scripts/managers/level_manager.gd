extends Node
## Loads and indexes the external puzzle definitions, exposes unlock rules and
## tier metadata. Adding levels needs only a JSON edit.

const LEVELS_PATH := "res://resources/levels/levels.json"

var levels: Array[LevelData] = []
var load_error: String = ""


func _ready() -> void:
	load_levels()


func load_levels() -> bool:
	levels.clear()
	load_error = ""
	if not FileAccess.file_exists(LEVELS_PATH):
		load_error = "Missing level file: %s" % LEVELS_PATH
		push_error(load_error)
		return false
	var f := FileAccess.open(LEVELS_PATH, FileAccess.READ)
	if f == null:
		load_error = "Cannot open level file"
		push_error(load_error)
		return false
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		load_error = "Level file is not valid JSON"
		push_error(load_error)
		return false
	var root: Dictionary = parsed
	var raw_levels: Variant = root.get("levels", [])
	if typeof(raw_levels) != TYPE_ARRAY:
		load_error = "Level file has no levels array"
		push_error(load_error)
		return false
	for raw: Variant in raw_levels:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		levels.append(LevelData.from_dict(raw))
	levels.sort_custom(func(a: LevelData, b: LevelData) -> bool: return a.id < b.id)
	if levels.is_empty():
		load_error = "No levels parsed"
		push_error(load_error)
		return false
	return true


func total_levels() -> int:
	return levels.size()


func get_level(id: int) -> LevelData:
	if id < 1 or id > levels.size():
		return null
	return levels[id - 1]


func get_level_clamped(id: int) -> LevelData:
	if levels.is_empty():
		return null
	return levels[clampi(id, 1, levels.size()) - 1]


func is_unlocked(id: int) -> bool:
	if id <= 1:
		return true
	if id > levels.size():
		return false
	return SaveManager.highest_unlocked() >= id


func is_completed(id: int) -> bool:
	return SaveManager.is_completed(id)


func next_level_id(id: int) -> int:
	if id < levels.size():
		return id + 1
	return 0


func first_unfinished_level() -> int:
	for lvl: LevelData in levels:
		if not SaveManager.is_completed(lvl.id):
			return lvl.id
	return levels.size() if not levels.is_empty() else 1


func count_in_tier(tier: String) -> int:
	var count: int = 0
	for lvl: LevelData in levels:
		if lvl.tier == tier:
			count += 1
	return count


func tier_progress(tier: String) -> Vector2i:
	var done: int = 0
	var total: int = 0
	for lvl: LevelData in levels:
		if lvl.tier != tier:
			continue
		total += 1
		if SaveManager.is_completed(lvl.id):
			done += 1
	return Vector2i(done, total)
