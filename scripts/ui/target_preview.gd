class_name TargetPreview
extends Control
## Renders the target drawing as the small white reference card seen at the top
## of the gameplay screen: a plain paper square with one thick candy line and
## rounded connection nodes. Pure canvas drawing, so it costs almost nothing.

const INK_CYCLE: Array[Color] = [
	Color("58C22F"), Color("29A9E8"), Color("FFC02E"), Color("F2504A")
]

var level: LevelData
var accent: Color = UITheme.CYAN
var matched: Dictionary = {}
var reveal: float = 0.0:
	set(value):
		reveal = clampf(value, 0.0, 1.0)
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_level(value: LevelData) -> void:
	level = value
	if value != null:
		accent = INK_CYCLE[(value.id - 1) % INK_CYCLE.size()]
	else:
		accent = UITheme.CYAN
	matched.clear()
	reveal = 0.0
	var tween := create_tween()
	tween.tween_property(self, "reveal", 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func set_matched(keys: Dictionary) -> void:
	matched = keys
	queue_redraw()


func _draw() -> void:
	if level == null:
		return
	var pad := 18.0
	var area := size - Vector2(pad * 2.0, pad * 2.0)
	if area.x <= 1.0 or area.y <= 1.0:
		return
	var cell := minf(area.x / float(level.width), area.y / float(level.height))
	var grid_size := Vector2(cell * level.width, cell * level.height)
	var origin := (size - grid_size) * 0.5
	var line_width := clampf(cell * 0.30, 3.0, 12.0)

	var visible_edges := int(ceil(reveal * level.edges.size()))
	var draw_count := 0
	for e: Dictionary in level.edges:
		if draw_count >= visible_edges:
			break
		var a: Vector2 = _cell_pos(e["a"], origin, cell)
		var b: Vector2 = _cell_pos(e["b"], origin, cell)
		var key: String = LevelData.edge_key(e["a"], e["b"])
		var is_matched := matched.has(key)
		var col := accent
		col.a = 1.0 if is_matched else 0.92
		# Rounded candy line: wide stroke plus circular caps at both nodes.
		draw_line(a, b, col, line_width, true)
		draw_circle(a, line_width * 0.5, col)
		draw_circle(b, line_width * 0.5, col)
		draw_count += 1


func _cell_pos(cell: Vector2i, origin: Vector2, cell_size: float) -> Vector2:
	return origin + Vector2((cell.x + 0.5) * cell_size, (level.height - cell.y - 0.5) * cell_size)
