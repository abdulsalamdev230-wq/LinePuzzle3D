class_name LevelData
extends RefCounted
## Immutable puzzle definition loaded from res://resources/levels/levels.json.
## Definitions are data-only: no gameplay code lives here so new levels never
## require touching the game.

var id: int = 0
var title: String = ""
var tier: String = "easy"
var width: int = 3
var height: int = 3
var start: Vector2i = Vector2i.ZERO
var edges: Array[Dictionary] = []
var target_keys: Dictionary = {}
var solution: Array[Vector2i] = []
var wrong_limit: int = 2

const TIER_ORDER: Array[String] = ["beginner", "easy", "medium", "hard", "expert", "master"]

const TIER_COLORS := {
	"easy": Color("71d23b"),
	"beginner": Color("2fb4e8"),
	"medium": Color("ffc93c"),
	"hard": Color("f2504a"),
	"expert": Color("a46be8"),
	"master": Color("e0508a"),
}

const TIER_LABELS := {
	"easy": "Easy",
	"beginner": "Beginner",
	"medium": "Medium",
	"hard": "Hard",
	"expert": "Expert",
	"master": "Master",
}

static func edge_key(a: Vector2i, b: Vector2i) -> String:
	if a.x < b.x or (a.x == b.x and a.y < b.y):
		return "%d,%d|%d,%d" % [a.x, a.y, b.x, b.y]
	return "%d,%d|%d,%d" % [b.x, b.y, a.x, a.y]

static func adjacent(a: Vector2i, b: Vector2i) -> bool:
	var dx: int = absi(a.x - b.x)
	var dy: int = absi(a.y - b.y)
	return dx <= 1 and dy <= 1 and (dx + dy) > 0

static func tier_color(tier_name: String) -> Color:
	return TIER_COLORS.get(tier_name, Color("8b6cff"))

static func tier_label(tier_name: String) -> String:
	return TIER_LABELS.get(tier_name, "Puzzle")

func target_count() -> int:
	return edges.size()

func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height

func accent() -> Color:
	return tier_color(tier)

func is_target_edge(a: Vector2i, b: Vector2i) -> bool:
	return target_keys.has(edge_key(a, b))

static func from_dict(d: Dictionary) -> LevelData:
	var lvl := LevelData.new()
	lvl.id = int(d.get("id", 0))
	lvl.title = str(d.get("name", "Puzzle"))
	lvl.tier = str(d.get("tier", "easy"))
	var grid: Dictionary = d.get("grid", {})
	lvl.width = maxi(2, int(grid.get("w", 3)))
	lvl.height = maxi(2, int(grid.get("h", 3)))
	var start_arr: Array = d.get("start", [0, 0])
	if start_arr.size() >= 2:
		lvl.start = Vector2i(int(start_arr[0]), int(start_arr[1]))
	var edge_list: Array = d.get("edges", [])
	for raw in edge_list:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var e: Dictionary = raw
		var a_arr: Array = e.get("a", [])
		var b_arr: Array = e.get("b", [])
		if a_arr.size() < 2 or b_arr.size() < 2:
			continue
		var a := Vector2i(int(a_arr[0]), int(a_arr[1]))
		var b := Vector2i(int(b_arr[0]), int(b_arr[1]))
		if not lvl.in_bounds(a) or not lvl.in_bounds(b) or not adjacent(a, b):
			continue
		lvl.edges.append({"a": a, "b": b})
		lvl.target_keys[edge_key(a, b)] = true
	var trail: Array = d.get("solution", [])
	for raw in trail:
		if typeof(raw) == TYPE_ARRAY:
			var arr: Array = raw
			if arr.size() >= 2:
				lvl.solution.append(Vector2i(int(arr[0]), int(arr[1])))
	lvl.wrong_limit = maxi(1, int(d.get("wrong_limit", 2)))
	return lvl
