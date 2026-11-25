class_name StarRow
extends Control
## Animated three-star rating control, drawn procedurally (no textures).

@export var total: int = 3
@export var star_size: float = 22.0
@export var filled_color: Color = UITheme.YELLOW
@export var show_empty: bool = true

var stars: int = 0:
	set(value):
		stars = clampi(value, 0, total)
		queue_redraw()
var reveal: float = 0.0:
	set(value):
		reveal = clampf(value, 0.0, 1.0)
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var width := star_size * total + 6.0 * maxf(0.0, total - 1.0)
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(width, star_size)


func set_stars(value: int, animate: bool = false) -> void:
	stars = value
	if animate:
		reveal = 0.0
		var tween := create_tween()
		tween.tween_property(self, "reveal", 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		reveal = 1.0


func _draw() -> void:
	if total <= 0:
		return
	var spacing := (size.x - star_size) / maxf(1.0, float(total - 1)) if total > 1 else 0.0
	if spacing <= 0.0:
		spacing = star_size + 2.0
	var cy := size.y * 0.5
	for i in total:
		var center := Vector2(star_size * 0.5 + spacing * i, cy)
		var filled := i < stars and reveal * total > float(i)
		var pts := _star_points(center, star_size * 0.5, star_size * 0.23)
		if filled:
			var shadow := PackedVector2Array(pts)
			shadow.append(pts[0])
			draw_polyline(shadow, Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.35), star_size * 0.18, true)
			draw_colored_polygon(pts, filled_color)
			var outline := PackedVector2Array(pts)
			outline.append(pts[0])
			draw_polyline(outline, UITheme.INK, 1.8, true)
		elif show_empty:
			draw_colored_polygon(pts, Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.06))
			var outline := PackedVector2Array(pts)
			outline.append(pts[0])
			draw_polyline(outline, Color(UITheme.INK.r, UITheme.INK.g, UITheme.INK.b, 0.45), 2.2, true)


func _star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var radius := outer if i % 2 == 0 else inner
		var angle := -PI * 0.5 + i * PI / 5.0
		pts.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return pts
