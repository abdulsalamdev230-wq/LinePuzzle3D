extends Control
## Small rotating loading arc used by the scene transition layer.

var _angle: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	_angle += delta * 4.2
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5 - 4.0
	draw_arc(center, radius, 0.0, TAU, 40, Color(1, 1, 1, 0.12), 5.0, true)
	draw_arc(center, radius, _angle, _angle + PI * 1.25, 28, UITheme.CYAN, 5.0, true)
	draw_circle(center, 3.0, UITheme.WHITE)
