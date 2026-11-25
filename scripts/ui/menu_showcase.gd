extends SubViewportContainer
## Reference hero vignette: three notebook-paper cards with chunky candy
## drawings (green square, yellow V + blue bar, red rounded B) and the signature
## giant yellow pencil, floating over a warm pastel world.

@export var spin_speed: float = 0.18
@export var pencil_scale: float = 1.32
@export var camera_distance: float = 1.0

var _viewport: SubViewport
var _pivot: Node3D
var _pencil: Node3D
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stretch = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(800, 800)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.msaa_3d = Viewport.MSAA_4X
	add_child(_viewport)
	_build_scene()


func _build_scene() -> void:
	var root := Node3D.new()
	root.name = "ShowcaseWorld"
	_viewport.add_child(root)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff3da")
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.05

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 5.7, 8.0) * camera_distance
	camera.fov = 34.0
	camera.environment = env
	root.add_child(camera)
	camera.look_at(Vector3(0.0, 0.12, 0.0))

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-56, -26, 0)
	key.light_color = Color("fff8ea")
	key.light_energy = 1.65
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 24.0
	root.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30, 150, 0)
	fill.light_color = Color("ffe6c4")
	fill.light_energy = 0.55
	root.add_child(fill)

	_pivot = Node3D.new()
	root.add_child(_pivot)

	# Three notebook cards, matching the splash composition.
	_paper_card(Vector3(-1.92, -0.02, 0.28), Vector3(0, 15, 0), Vector2(1.92, 2.62), Color("58C22F"), "square")
	_paper_card(Vector3(0.0, 0.02, 0.62), Vector3(0, 0, 0), Vector2(2.16, 2.82), Color("FFC02E"), "v")
	_paper_card(Vector3(1.92, -0.02, 0.28), Vector3(0, -15, 0), Vector2(1.92, 2.62), Color("F2504A"), "b")

	_pencil = PropFactory.make_pencil(pencil_scale)
	_pencil.position = Vector3(1.18, 0.32, 0.92)
	_pencil.rotation_degrees = Vector3(-22, -8, -42)
	_pivot.add_child(_pencil)


func _paper_card(pos: Vector3, rot: Vector3, card_size: Vector2, accent: Color, shape: String) -> void:
	var card := Node3D.new()
	card.position = pos
	card.rotation_degrees = rot
	_pivot.add_child(card)

	var border := MeshInstance3D.new()
	var border_mesh := BoxMesh.new()
	border_mesh.size = Vector3(card_size.x + 0.14, 0.07, card_size.y + 0.14)
	border_mesh.material = PropFactory.material(UITheme.CREAM_LIGHT, 0.92)
	border.mesh = border_mesh
	card.add_child(border)

	var paper := MeshInstance3D.new()
	var paper_mesh := BoxMesh.new()
	paper_mesh.size = Vector3(card_size.x, 0.09, card_size.y)
	paper_mesh.material = PropFactory.material(UITheme.PAPER, 0.97)
	paper.mesh = paper_mesh
	paper.position.y = 0.025
	card.add_child(paper)

	# Faint horizontal notebook ruling across the card.
	var ruling := ImmediateMesh.new()
	ruling.surface_begin(Mesh.PRIMITIVE_TRIANGLES, MeshBuilder.line_material(false))
	var lines := int(card_size.y / 0.26)
	for i in range(1, lines):
		var z := -card_size.y * 0.5 + float(i) * (card_size.y / float(lines))
		MeshBuilder.add_tube(ruling, Vector3(-card_size.x * 0.46, 0.072, z), Vector3(card_size.x * 0.46, 0.072, z), 0.005, Color(0.80, 0.91, 0.97, 0.9), 4)
	ruling.surface_end()
	var ruling_mi := MeshInstance3D.new()
	ruling_mi.mesh = ruling
	ruling_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(ruling_mi)

	var y := 0.10
	var unit := minf(card_size.x, card_size.y) * 0.34
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, MeshBuilder.line_material(false))
	var nodes: Array[Vector3] = []
	match shape:
		"v":
			var a := Vector3(-unit * 1.05, y, -unit * 0.55)
			var b := Vector3(0.0, y, unit * 0.42)
			var c := Vector3(unit * 1.05, y, -unit * 0.55)
			MeshBuilder.add_tube(im, a, b, 0.105, accent, 9)
			MeshBuilder.add_tube(im, b, c, 0.105, accent, 9)
			# Blue bone bar underneath.
			var bar_y := y
			var bar_z := unit * 1.42
			MeshBuilder.add_tube(im, Vector3(-unit * 1.02, bar_y, bar_z), Vector3(unit * 1.02, bar_y, bar_z), 0.105, Color("29A9E8"), 9)
			nodes = [a, b, c, Vector3(-unit * 1.02, bar_y, bar_z), Vector3(unit * 1.02, bar_y, bar_z)]
		"b":
			var hx := unit * 0.92
			var hz := unit * 1.05
			var pts := [
				Vector3(-hx, y, -hz), Vector3(hx, y, -hz), Vector3(hx, y, hz), Vector3(-hx, y, hz), Vector3(-hx, y, -hz)
			]
			for i in range(1, pts.size()):
				MeshBuilder.add_tube(im, pts[i - 1], pts[i], 0.105, accent, 9)
			MeshBuilder.add_tube(im, Vector3(-hx, y, 0.0), Vector3(hx, y, 0.0), 0.105, accent, 9)
			nodes = [pts[0], pts[1], pts[2], pts[3], Vector3(hx, y, 0.0), Vector3(-hx, y, 0.0)]
		_:
			var hx := unit * 1.0
			var hz := unit * 1.18
			var pts := [
				Vector3(-hx, y, -hz), Vector3(hx, y, -hz), Vector3(hx, y, hz), Vector3(-hx, y, hz), Vector3(-hx, y, -hz)
			]
			for i in range(1, pts.size()):
				MeshBuilder.add_tube(im, pts[i - 1], pts[i], 0.105, accent, 9)
			nodes = [pts[0], pts[1], pts[2], pts[3]]
	im.surface_end()
	var line := MeshInstance3D.new()
	line.mesh = im
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(line)

	for n: Vector3 in nodes:
		var bead := MeshInstance3D.new()
		bead.mesh = PropFactory.bead_mesh(0.105)
		var bead_col := accent
		if shape == "v" and n.z > unit:
			bead_col = Color("29A9E8")
		bead.material_override = PropFactory.material(bead_col, 0.45)
		bead.position = n
		card.add_child(bead)

	# Soft contact shadow under the sheet.
	var shadow := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(card_size.x + 0.24, 0.01, card_size.y + 0.24)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.28, 0.16, 0.04, 0.20)
	sm.material = smat
	shadow.mesh = sm
	shadow.position = Vector3(0.05, -0.07, 0.12)
	card.add_child(shadow)


func _process(delta: float) -> void:
	_time += delta
	if _pivot != null:
		_pivot.rotation.y = sin(_time * spin_speed) * 0.10
		_pivot.position.y = sin(_time * 1.2) * 0.04
	if _pencil != null:
		_pencil.position.y = 0.32 + sin(_time * 1.7) * 0.035
		_pencil.rotation_degrees = Vector3(
			-22 + sin(_time * 1.3) * 1.5,
			-8 + sin(_time * 0.9) * 1.5,
			-42 + sin(_time * 1.9) * 1.5
		)
