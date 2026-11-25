extends Control
## Lightweight canvas confetti: 70 paper rectangles with simple gravity. Drawn
## above the victory card so it stays visible over the gradient background.

var _pieces: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var palette := [UITheme.GREEN, UITheme.BLUE, UITheme.GOLD, UITheme.RED, UITheme.PINK, UITheme.PURPLE, UITheme.WHITE]
	for i in 70:
		_pieces.append({
			"pos": Vector2(randf_range(0.0, 1.0), randf_range(-1.0, 0.0)),
			"vel": Vector2(randf_range(-0.03, 0.03), randf_range(0.10, 0.28)),
			"rot": randf_range(0.0, TAU),
			"spin": randf_range(-4.0, 4.0),
			"size": Vector2(randf_range(5.0, 10.0), randf_range(8.0, 15.0)),
			"color": palette[i % palette.size()],
		})
	set_process(true)


func _process(delta: float) -> void:
	var w := maxf(size.x, 1.0)
	var h := maxf(size.y, 1.0)
	for piece: Dictionary in _pieces:
		var pos: Vector2 = piece["pos"]
		var vel: Vector2 = piece["vel"]
		vel.y += 0.10 * delta
		pos.x += vel.x * delta
		pos.y += vel.y * delta
		piece["pos"] = pos
		piece["vel"] = vel
		piece["rot"] = float(piece["rot"]) + float(piece["spin"]) * delta
		if pos.y > 1.05:
			piece["pos"] = Vector2(randf_range(0.0, 1.0), -0.05)
			piece["vel"] = Vector2(randf_range(-0.03, 0.03), randf_range(0.10, 0.28))
	queue_redraw()


func _draw() -> void:
	var w := maxf(size.x, 1.0)
	var h := maxf(size.y, 1.0)
	for piece: Dictionary in _pieces:
		var pos: Vector2 = piece["pos"]
		draw_set_transform(Vector2(pos.x * w, pos.y * h), float(piece["rot"]), Vector2.ONE)
		var sz: Vector2 = piece["size"]
		var col: Color = piece["color"]
		draw_rect(Rect2(-sz.x * 0.5, -sz.y * 0.5, sz.x, sz.y), col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
