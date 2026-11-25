class_name CrownIcon
extends Control
## Cartoon 3D crown from the level-complete reference: gold peaks, warm red band,
## gems and a chunky dark outline, drawn procedurally so it scales cleanly.

@export var crown_color: Color = Color("FFC32B")
@export var band_color: Color = Color("F05A28")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(132, 116)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var gold := crown_color
	var gold_dark := gold.darkened(0.18)
	var outline := Color("8A4A00")
	var shadow := Color(0.35, 0.18, 0.02, 0.22)

	# Body silhouette: three peaks with two valleys.
	var body := PackedVector2Array([
		Vector2(w * 0.10, h * 0.74),
		Vector2(w * 0.14, h * 0.30),
		Vector2(w * 0.33, h * 0.52),
		Vector2(w * 0.50, h * 0.20),
		Vector2(w * 0.67, h * 0.52),
		Vector2(w * 0.86, h * 0.30),
		Vector2(w * 0.90, h * 0.74),
	])
	var offset := Vector2(0, h * 0.045)
	var shadow_pts := PackedVector2Array()
	for p: Vector2 in body:
		shadow_pts.append(p + offset)
	draw_colored_polygon(shadow_pts, shadow)

	draw_colored_polygon(body, gold)
	var closed := PackedVector2Array(body)
	closed.append(body[0])
	draw_polyline(closed, outline, maxf(2.0, w * 0.025), true)

	# Inner glow facet on the left half.
	var facet := PackedVector2Array([
		Vector2(w * 0.16, h * 0.68),
		Vector2(w * 0.19, h * 0.36),
		Vector2(w * 0.33, h * 0.55),
		Vector2(w * 0.44, h * 0.27),
		Vector2(w * 0.47, h * 0.68),
	])
	draw_colored_polygon(facet, gold.lightened(0.18))

	# Warm band across the base.
	var band := Rect2(w * 0.10, h * 0.66, w * 0.80, h * 0.20)
	draw_rect(band, band_color)
	draw_line(Vector2(band.position.x, band.position.y), Vector2(band.end.x, band.position.y), gold.lightened(0.12), maxf(2.0, h * 0.025), true)
	draw_rect(band, outline, false, maxf(1.5, w * 0.014))

	# Gems: centre diamond plus two round studs.
	var gem_center := Vector2(w * 0.50, h * 0.755)
	var gem := PackedVector2Array([
		gem_center + Vector2(0, -h * 0.055),
		gem_center + Vector2(w * 0.045, 0),
		gem_center + Vector2(0, h * 0.055),
		gem_center + Vector2(-w * 0.045, 0),
	])
	draw_colored_polygon(gem, Color("7DE3FF"))
	var gem_line := PackedVector2Array(gem)
	gem_line.append(gem[0])
	draw_polyline(gem_line, outline, maxf(1.2, w * 0.012), true)
	draw_circle(Vector2(w * 0.28, h * 0.755), w * 0.028, Color("FFE27A"))
	draw_circle(Vector2(w * 0.72, h * 0.755), w * 0.028, Color("FFE27A"))

	# Peak pearls.
	for peak: Vector2 in [Vector2(w * 0.14, h * 0.30), Vector2(w * 0.50, h * 0.20), Vector2(w * 0.86, h * 0.30)]:
		draw_circle(peak, w * 0.035, gold.lightened(0.25))
		draw_arc(peak, w * 0.035, 0.0, TAU, 16, outline, maxf(1.0, w * 0.010), true)

	# Soft top shine.
	draw_line(Vector2(w * 0.24, h * 0.44), Vector2(w * 0.34, h * 0.60), Color(1, 1, 1, 0.35), maxf(2.0, w * 0.018), true)
