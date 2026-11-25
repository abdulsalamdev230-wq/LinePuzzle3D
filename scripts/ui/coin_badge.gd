class_name CoinBadge
extends Control
## Golden coin badge from the reference HUD, drawn procedurally: thick gold rim,
## pale inset face, five-point star and an optional outlined count underneath.

@export var count: int = 0
@export var coin_size: float = 54.0
@export var show_count: bool = true
@export var count_suffix: String = ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var height := coin_size + (coin_size * 0.55 if show_count else 0.0)
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(coin_size, height)
	queue_redraw()


func set_count(value: int) -> void:
	if value == count:
		return
	count = value
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var r := coin_size * 0.5
	var center := Vector2(size.x * 0.5, r + 2.0)
	# Drop shadow.
	draw_circle(center + Vector2(0, 4), r * 1.02, Color(0.42, 0.24, 0.02, 0.22))
	# Rim then face.
	draw_circle(center, r, Color("C97C00"))
	draw_circle(center, r * 0.93, Color("FFC32B"))
	draw_circle(center, r * 0.78, Color("FFD75A"))
	draw_arc(center, r * 0.93, 0.0, TAU, 40, Color("FFF0A8"), maxf(1.5, r * 0.07))

	# Star face.
	var pts := _star_points(center, r * 0.52, r * 0.24)
	draw_colored_polygon(pts, Color("FFF2B8"))
	var outline := PackedVector2Array(pts)
	outline.append(pts[0])
	draw_polyline(outline, Color("E09A00"), maxf(1.2, r * 0.05), true)

	# Glossy highlight on the upper left.
	draw_arc(center, r * 0.70, PI * 1.08, PI * 1.48, 14, Color(1, 1, 1, 0.55), maxf(1.5, r * 0.09), true)

	if not show_count:
		return
	var font: Font = UITheme.head_font(800)
	var font_size := int(maxf(16.0, coin_size * 0.42))
	var text := str(count) + count_suffix
	var y := center.y + r + font.get_ascent(font_size) * 0.55
	var pos := Vector2(0.0, y)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, 6, UITheme.INK)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, Color.WHITE)


func _star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var radius := outer if i % 2 == 0 else inner
		var angle := -PI * 0.5 + i * PI / 5.0
		pts.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return pts
