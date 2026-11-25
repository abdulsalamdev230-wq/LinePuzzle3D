class_name GameBackground
extends Control
## Reference-matched animated backdrop.
##
## "sunny"    – the golden splash key art (warm glow, rays, sparkles).
## "pastel"   – the soft blue / teal / lavender / pink mesh gradient used by the
##              menu, level select, settings and overlays.
## "celebrate"– a pink-leaning pastel for the victory screen.
## "paper"    – warm cream wash for dense reading screens.
##
## Colours are pushed into shaders/gradient_bg.gdshader so every screen shares
## one draw call and one animation clock.

@export_enum("sunny", "pastel", "celebrate", "paper") var style: String = "pastel"
@export var accent: Color = UITheme.GREEN
@export var show_doodles: bool = false

var _time: float = 0.0
var _rect: ColorRect
var _material: ShaderMaterial
var _doodles: Array[PackedVector2Array] = []
var _drift: Array[Vector2] = []
var _rotation: Array[float] = []
var _speed: Array[float] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect = ColorRect.new()
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader: Shader = load("res://shaders/gradient_bg.gdshader")
	_material = ShaderMaterial.new()
	_material.shader = shader
	_apply_style()
	_rect.material = _material
	add_child(_rect)
	_build_doodles()
	_time = randf() * 10.0


func _apply_style() -> void:
	if _material == null:
		return
	match style:
		"pastel":
			# Reference 2/4: blue upper left, lavender upper right, peach lower
			# left, warm pink lower right with a teal core glow.
			_set_colors(
				Color("6FB4F4"), Color("C7A3EE"),
				Color("FFB273"), Color("F797BE")
			)
			_material.set_shader_parameter("glow_color", UITheme.PASTEL_CYAN)
			_material.set_shader_parameter("glow_color_2", Color("FFE0EE"))
			_material.set_shader_parameter("glow_pos", Vector2(0.36, 0.44))
			_material.set_shader_parameter("glow_pos_2", Vector2(0.86, 0.62))
			_material.set_shader_parameter("glow_strength", 0.62)
			_material.set_shader_parameter("glow_strength_2", 0.26)
			_material.set_shader_parameter("glow_radius", 0.70)
			_material.set_shader_parameter("sparkle", 0.65)
			_material.set_shader_parameter("rays", 0.0)
			_material.set_shader_parameter("vignette", 0.03)
		"celebrate":
			_set_colors(
				Color("8CC7F5"), Color("F7A6C8"),
				Color("C9A6EF"), Color("FFB877")
			)
			_material.set_shader_parameter("glow_color", Color("FFD9F0"))
			_material.set_shader_parameter("glow_color_2", Color("FFF1D0"))
			_material.set_shader_parameter("glow_pos", Vector2(0.28, 0.30))
			_material.set_shader_parameter("glow_pos_2", Vector2(0.78, 0.74))
			_material.set_shader_parameter("glow_strength", 0.55)
			_material.set_shader_parameter("glow_strength_2", 0.30)
			_material.set_shader_parameter("glow_radius", 0.70)
			_material.set_shader_parameter("sparkle", 0.8)
			_material.set_shader_parameter("rays", 0.0)
			_material.set_shader_parameter("vignette", 0.02)
		"paper":
			_set_colors(
				Color("FFF3D6"), Color("FCE9B8"),
				Color("F6D99B"), Color("F3D294")
			)
			_material.set_shader_parameter("glow_color", Color("FFFFFF"))
			_material.set_shader_parameter("glow_pos", Vector2(0.5, 0.25))
			_material.set_shader_parameter("glow_strength", 0.30)
			_material.set_shader_parameter("sparkle", 0.0)
			_material.set_shader_parameter("rays", 0.0)
			_material.set_shader_parameter("vignette", 0.04)
		_:
			# Splash key art: bright golden yellow with a warm radial core.
			_set_colors(UITheme.SUNNY_TOP, Color("FFC51F"), Color("FFAD12"), Color("FF9200"))
			_material.set_shader_parameter("glow_color", Color("FFE96B"))
			_material.set_shader_parameter("glow_color_2", Color("FFF6D0"))
			_material.set_shader_parameter("glow_pos", Vector2(0.55, 0.30))
			_material.set_shader_parameter("glow_pos_2", Vector2(0.80, 0.66))
			_material.set_shader_parameter("glow_strength", 0.66)
			_material.set_shader_parameter("glow_strength_2", 0.20)
			_material.set_shader_parameter("glow_radius", 0.72)
			_material.set_shader_parameter("sparkle", 1.0)
			_material.set_shader_parameter("rays", 1.0)
			_material.set_shader_parameter("vignette", 0.05)
	_material.set_shader_parameter("ink", UITheme.INK)


func _set_colors(tl: Color, tr: Color, bl: Color, br: Color) -> void:
	_material.set_shader_parameter("top_left", tl)
	_material.set_shader_parameter("top_right", tr)
	_material.set_shader_parameter("bottom_left", bl)
	_material.set_shader_parameter("bottom_right", br)
	# Keep the legacy uniforms valid for any older callers.
	_material.set_shader_parameter("top_color", tl)
	_material.set_shader_parameter("mid_color", tr)
	_material.set_shader_parameter("bottom_color", br)
	_material.set_shader_parameter("accent", tr.lightened(0.4))


func _process(delta: float) -> void:
	_time += delta
	if _material != null:
		_material.set_shader_parameter("t", _time)
	if show_doodles:
		queue_redraw()


func _build_doodles() -> void:
	var shapes: Array[String] = [
		"0,0 1,0 1,1 2,1", "0,0 1,1 2,0", "0,0 1,0 1,1 0,1 0,0",
		"0,0 0,1 1,1 1,2", "0,0 1,1 1,0 0,0", "0,0 1,0 2,0 2,1",
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7331
	for i in 9:
		var spec: String = shapes[i % shapes.size()]
		var pts := PackedVector2Array()
		for token: String in spec.split(" "):
			var xy := token.split(",")
			pts.append(Vector2(float(xy[0]), float(xy[1])))
		_doodles.append(pts)
		_drift.append(Vector2(rng.randf_range(0.06, 0.94), rng.randf_range(0.08, 0.94)))
		_rotation.append(rng.randf_range(-0.5, 0.5))
		_speed.append(rng.randf_range(0.05, 0.16))


func _draw() -> void:
	if not show_doodles:
		return
	var scale_unit := size.x * 0.072
	for i in _doodles.size():
		var drift := Vector2(
			sin(_time * _speed[i] + i * 1.7) * 20.0,
			cos(_time * _speed[i] * 0.8 + i * 2.1) * 16.0
		)
		var center := Vector2(_drift[i].x * size.x, _drift[i].y * size.y) + drift
		var angle := _rotation[i] + sin(_time * 0.12 + i) * 0.06
		var pts := PackedVector2Array()
		for p: Vector2 in _doodles[i]:
			pts.append(center + p.rotated(angle) * scale_unit)
		var col := Color(1, 1, 1, 0.12)
		for j in range(1, pts.size()):
			draw_line(pts[j - 1], pts[j], col, 3.0, true)
		for p: Vector2 in pts:
			draw_circle(p, 3.2, col)
