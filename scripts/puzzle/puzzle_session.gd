class_name PuzzleSession
extends RefCounted
## Pure puzzle rules for Line Puzzle 3D — no 3D, no UI, fully unit-testable.
##
## Faithful to the original Unity mechanic: the brush walks between adjacent
## cells (8 directions) and every step toggles the connection behind it. The
## puzzle completes when the player's edge set exactly equals the target edge
## set. Two upgrades on top of the original: undo, and a stray-line budget that
## produces the failure state.

signal changed
signal edge_changed(a: Vector2i, b: Vector2i, is_active: bool)
signal completed
signal failed

var level: LevelData
var active: Dictionary = {}      # edge key -> true
var wrong: Dictionary = {}       # edge key -> true (player lines not in target)
var hinted: Dictionary = {}      # edge key -> true (revealed with a hint)
var moves: int = 0
var hints_used: int = 0
var resets: int = 0
var extras_added: int = 0
var completed_once: bool = false
var failed_once: bool = false

var _undo_stack: Array[Dictionary] = []


func _init(p_level: LevelData) -> void:
	level = p_level


func reset() -> void:
	if not active.is_empty() or moves > 0:
		resets += 1
	active.clear()
	wrong.clear()
	hinted.clear()
	_undo_stack.clear()
	moves = 0
	extras_added = 0
	completed_once = false
	failed_once = false
	changed.emit()


func step(from_cell: Vector2i, to_cell: Vector2i) -> void:
	if not level.in_bounds(from_cell) or not level.in_bounds(to_cell):
		return
	if not LevelData.adjacent(from_cell, to_cell):
		return
	moves += 1
	_toggle(from_cell, to_cell, true)


func toggle(a: Vector2i, b: Vector2i) -> void:
	_toggle(a, b, true)


func has_edge(a: Vector2i, b: Vector2i) -> bool:
	return active.has(LevelData.edge_key(a, b))


func is_hinted(a: Vector2i, b: Vector2i) -> bool:
	return hinted.has(LevelData.edge_key(a, b))


func matched_count() -> int:
	var count: int = 0
	for key: String in active.keys():
		if level.target_keys.has(key):
			count += 1
	return count


func progress() -> float:
	if level.target_count() == 0:
		return 0.0
	return clampf(float(matched_count()) / float(level.target_count()), 0.0, 1.0)


func wrong_count() -> int:
	return wrong.size()


func undo() -> bool:
	if _undo_stack.is_empty():
		return false
	var op: Dictionary = _undo_stack.pop_back()
	var a: Vector2i = op["a"]
	var b: Vector2i = op["b"]
	_toggle(a, b, false, false)
	changed.emit()
	return true


func hint(near_cell: Vector2i) -> Dictionary:
	var edge := _find_missing_edge(near_cell)
	if edge.is_empty():
		return {}
	hints_used += 1
	var key := LevelData.edge_key(edge["a"], edge["b"])
	_toggle(edge["a"], edge["b"], true)
	hinted[key] = true
	return edge


func compute_stars() -> int:
	if hints_used == 0 and resets == 0 and extras_added <= 1:
		if moves <= level.target_count() + 4:
			return 3
		return 2
	if hints_used <= 1 and extras_added <= level.wrong_limit + 2:
		return 2
	return 1


func _find_missing_edge(near_cell: Vector2i) -> Dictionary:
	var fallback: Dictionary = {}
	for e: Dictionary in level.edges:
		var key := LevelData.edge_key(e["a"], e["b"])
		if active.has(key):
			continue
		var a: Vector2i = e["a"]
		var b: Vector2i = e["b"]
		if LevelData.adjacent(near_cell, a) or LevelData.adjacent(near_cell, b):
			return e
		if fallback.is_empty():
			fallback = e
	return fallback


func _toggle(a: Vector2i, b: Vector2i, push_undo: bool, emit_edge: bool = true) -> void:
	if not level.in_bounds(a) or not level.in_bounds(b) or not LevelData.adjacent(a, b):
		return
	var key := LevelData.edge_key(a, b)
	# Ignore all play once the puzzle resolved; overlays take over from here.
	if completed_once or failed_once:
		return
	var added: bool
	if active.has(key):
		active.erase(key)
		wrong.erase(key)
		added = false
	else:
		active[key] = true
		added = true
		if not level.target_keys.has(key):
			wrong[key] = true
			extras_added += 1
		else:
			wrong.erase(key)
	if push_undo:
		_undo_stack.append({"a": a, "b": b})
	if emit_edge:
		edge_changed.emit(a, b, added)
	changed.emit()
	_evaluate()


func _evaluate() -> void:
	if completed_once or failed_once:
		return
	if wrong.size() > level.wrong_limit:
		failed_once = true
		failed.emit()
		return
	if active.size() != level.target_keys.size():
		return
	for key: String in active.keys():
		if not level.target_keys.has(key):
			return
	completed_once = true
	completed.emit()
