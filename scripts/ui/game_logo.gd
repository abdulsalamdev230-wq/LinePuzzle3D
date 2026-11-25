class_name GameLogo
extends Control
## The reference wordmark, drawn in code so it stays crisp at every resolution.
##
## Each line uses a chunky extrusion, a thick dark outline and a flat candy fill,
## reproducing the "LINE / PUZZLE / 3D" lockup from the supplied key art:
##   LINE   – 3D green letters
##   PUZZLE – white letters with a heavy navy outline
##   3D     – bright blue/cyan dimensional letters

const SPECS := [
	{
		"text": "LINE",
		"fill": Color("7FD63C"),
		"light": Color("A8EC62"),
		"depth": Color("2F7A1D"),
		"outline": Color("17430F"),
		"scale": 1.0,
	},
	{
		"text": "PUZZLE",
		"fill": Color("FFFFFF"),
		"light": Color("FFFFFF"),
		"depth": Color("AEB7C6"),
		"outline": Color("22335A"),
		"scale": 1.0,
	},
	{
		"text": "3D",
		"fill": Color("3AC6F2"),
		"light": Color("9BE8FF"),
		"depth": Color("0F6E9B"),
		"outline": Color("0B3D5C"),
		"scale": 0.74,
	},
]

@export var outline_scale: float = 1.15
@export var depth_scale: float = 1.15
@export var hover_amount: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(520, 300)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var font: Font = UITheme.head_font(800)
	if font == null:
		return
	var pad_x := size.x * 0.015
	var max_width := maxf(1.0, size.x - pad_x * 2.0)
	var probe := 100
	var widest := 1.0
	for spec: Dictionary in SPECS:
		var w := font.get_string_size(str(spec["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, probe).x
		widest = maxf(widest, w)

	var fs := float(probe) * max_width / widest
	var total := _lockup_height(font, fs)
	if total > size.y and total > 0.0:
		fs *= size.y / total
		total = _lockup_height(font, fs)

	var cursor := (size.y - total) * 0.5
	var base_size := fs
	for spec: Dictionary in SPECS:
		var line_size := int(round(base_size * float(spec["scale"])))
		var ascent := font.get_ascent(line_size)
		var pos := Vector2(pad_x, cursor + ascent)
		_draw_line(font, str(spec["text"]), pos, line_size, spec)
		var gap := float(font.get_height(line_size)) * (0.91 if float(spec["scale"]) >= 0.9 else 1.00)
		cursor += gap


func _lockup_height(font: Font, fs: float) -> float:
	var total := 0.0
	for spec: Dictionary in SPECS:
		var line_size := int(round(fs * float(spec["scale"])))
		total += float(font.get_height(line_size)) * (0.91 if float(spec["scale"]) >= 0.9 else 1.00)
	return total


func _draw_line(font: Font, text: String, pos: Vector2, line_size: int, spec: Dictionary) -> void:
	var width := size.x - size.x * 0.03
	var depth := int(clampf(float(line_size) * 0.075 * depth_scale, 3.0, 12.0))
	var outline := int(clampf(float(line_size) * 0.15 * outline_scale, 3.0, 26.0))
	var depth_color: Color = spec["depth"]
	var outline_color: Color = spec["outline"]
	var fill: Color = spec["fill"]

	# Soft contact shadow under the whole lockup.
	draw_string(
		font, pos + Vector2(0, float(depth) * 1.35), text,
		HORIZONTAL_ALIGNMENT_CENTER, width, line_size,
		Color(0.06, 0.11, 0.20, 0.20)
	)
	# Solid extrusion, painted back to front so it reads as one chunky block.
	for i in range(depth, 0, -1):
		var offset := Vector2(float(i) * 0.55, float(i) * 0.85)
		draw_string(font, pos + offset, text, HORIZONTAL_ALIGNMENT_CENTER, width, line_size, depth_color)
	# Ink outline then candy fill.
	draw_string_outline(
		font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, width, line_size,
		outline, outline_color
	)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, width, line_size, fill)
	# Glossy top edge: a light copy nudged up, partially transparent.
	draw_string(
		font, pos + Vector2(0, -mono_highlight(line_size)), text,
		HORIZONTAL_ALIGNMENT_CENTER, width, line_size,
		Color(spec["light"], 0.35)
	)


func mono_highlight(line_size: int) -> float:
	return maxf(1.0, float(line_size) * 0.022)
