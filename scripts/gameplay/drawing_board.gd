class_name DrawingBoard
extends Node3D
## The playable 3D puzzle board.
##
## Recreates the original Unity mechanic — a brush that walks across a cell
## grid, toggling a connection on every step — then upgrades it with free
## finger drawing, undo, hints, feedback and celebration effects.

signal progress_changed(matched: int, total: int, wrong: int, limit: int)
signal puzzle_completed(stars: int)
signal puzzle_failed
signal stray_line
signal brush_moved(cell: Vector2i)

const LINE_Y := 0.175
const TILE_TOP := 0.10
# Candy ink cycles green → blue → yellow → red, exactly as in the references.
const INK_CYCLE: Array[Color] = [
	Color("58C22F"), Color("29A9E8"), Color("FFC02E"), Color("F2504A")
]

var level: LevelData
var session: PuzzleSession
var camera: BoardCamera
var accent: Color = UITheme.CYAN
var input_enabled: bool = true

var _content: Node3D
var _plate: MeshInstance3D
var _under_shadow: MeshInstance3D
var _tiles: MultiMeshInstance3D
var _dots: MultiMeshInstance3D
var _start_ring: MeshInstance3D
var _cursor: MeshInstance3D
var _brush: Node3D
var _brush_core: MeshInstance3D
var _brush_light: OmniLight3D
var _trail: CPUParticles3D
var _burst: CPUParticles3D
var _celebration_ring: MeshInstance3D
var _line_mesh: MeshInstance3D
var _glow_mesh: MeshInstance3D
var _beads: MultiMeshInstance3D
var _grid_mesh: MeshInstance3D
var _hint_mesh: MeshInstance3D
var _line_material: StandardMaterial3D
var _glow_material: StandardMaterial3D
var _hint_material: StandardMaterial3D
var _pencil: Node3D
var _active_cell: Vector2i = Vector2i.ZERO
var _dragging: bool = false
var _brush_tween: Tween
var _hint_tween: Tween
var _quality: Dictionary = {}
var _key_endpoints: Dictionary = {}
var _matched_cells: Dictionary = {}
var _pointer_active: bool = false
var _idle_time: float = 0.0


func setup(p_level: LevelData, p_camera: BoardCamera) -> void:
	level = p_level
	camera = p_camera
	# Candy ink colour cycles by level, matching the reference screenshots.
	accent = INK_CYCLE[(level.id - 1) % INK_CYCLE.size()]
	_quality = SettingsManager.quality_preset()
	session = PuzzleSession.new(level)
	for e: Dictionary in level.edges:
		_key_endpoints[LevelData.edge_key(e["a"], e["b"])] = e
	session.changed.connect(_on_session_changed)
	session.edge_changed.connect(_on_edge_changed)
	session.completed.connect(_on_completed)
	session.failed.connect(_on_failed)
	_active_cell = level.start
	_build_board()
	_refresh_all()
	_preview_signal()


# ------------------------------------------------------------------ building
func _build_board() -> void:
	_content = Node3D.new()
	_content.name = "BoardContent"
	add_child(_content)

	_build_under_shadow()
	_build_plate()
	_build_grid()
	_build_tiles()
	_build_start_marker()
	_build_cursor()
	_build_lines()
	_build_brush()
	_build_effects()


func _build_under_shadow() -> void:
	_under_shadow = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(level.width + 0.6, 0.02, level.height + 0.6)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.38, 0.24, 0.08, 0.14)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material = mat
	_under_shadow.mesh = mesh
	_under_shadow.position = Vector3(0.0, -0.16, 0.04)
	_content.add_child(_under_shadow)


func _build_plate() -> void:
	# Cream border slab, a white under-sheet peeking out, then the blue-white
	# notebook page on top — the layered paper look from the references.
	var border := MeshInstance3D.new()
	var border_mesh := BoxMesh.new()
	border_mesh.size = Vector3(level.width + 1.02, 0.14, level.height + 1.02)
	border_mesh.material = PropFactory.material(UITheme.CREAM_LIGHT, 0.9)
	border.mesh = border_mesh
	border.position = Vector3(0.0, -0.03, 0.0)
	_content.add_child(border)

	var sheet := MeshInstance3D.new()
	var sheet_mesh := BoxMesh.new()
	sheet_mesh.size = Vector3(level.width + 0.90, 0.07, level.height + 0.90)
	sheet_mesh.material = PropFactory.material(Color("FFFFFF"), 0.95)
	sheet.mesh = sheet_mesh
	sheet.position = Vector3(0.0, 0.025, 0.0)
	_content.add_child(sheet)

	_plate = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(level.width + 0.78, 0.10, level.height + 0.78)
	mesh.material = PropFactory.material(Color("C9E5F6"), 0.96)
	_plate.mesh = mesh
	_plate.position = Vector3(0.0, 0.06, 0.0)
	_content.add_child(_plate)


func _build_grid() -> void:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, MeshBuilder.line_material(false))
	var half_w := level.width * 0.5
	var half_h := level.height * 0.5
	var row_col := Color("B6D6EA")
	var col_col := Color("D3E7F3")
	# Horizontal ruled lines, like real notebook paper.
	for y in level.height + 1:
		var pz := -half_h + float(y)
		MeshBuilder.add_tube(im, Vector3(-half_w, 0.111, pz), Vector3(half_w, 0.111, pz), 0.012, row_col, 4)
	# Faint vertical guides.
	for x in level.width + 1:
		var px := -half_w + float(x)
		MeshBuilder.add_tube(im, Vector3(px, 0.111, -half_h), Vector3(px, 0.111, half_h), 0.004, col_col, 4)
	# The pink/blue margin rule near the binding edge.
	var margin_x := -half_w + 0.82
	MeshBuilder.add_tube(im, Vector3(margin_x, 0.112, -half_h), Vector3(margin_x, 0.112, half_h), 0.018, Color("A3C6DC"), 5)
	im.surface_end()
	_grid_mesh = MeshInstance3D.new()
	_grid_mesh.mesh = im
	_grid_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(_grid_mesh)


func _build_tiles() -> void:
	_tiles = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var tile_mesh := BoxMesh.new()
	tile_mesh.size = Vector3(0.93, 0.03, 0.93)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.9
	mat.metallic = 0.0
	tile_mesh.material = mat
	mm.mesh = tile_mesh
	mm.instance_count = level.width * level.height
	_tiles.multimesh = mm
	_tiles.material_override = mat
	_content.add_child(_tiles)

	_dots = MultiMeshInstance3D.new()
	var dm := MultiMesh.new()
	dm.transform_format = MultiMesh.TRANSFORM_3D
	var dot_mesh := SphereMesh.new()
	dot_mesh.radius = 0.035
	dot_mesh.height = 0.07
	dot_mesh.radial_segments = 10
	dot_mesh.rings = 5
	var dot_mat := StandardMaterial3D.new()
	dot_mat.albedo_color = Color(UITheme.INK_FAINT.r, UITheme.INK_FAINT.g, UITheme.INK_FAINT.b, 0.7)
	dot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dot_mat.roughness = 0.8
	dot_mesh.material = dot_mat
	dm.mesh = dot_mesh
	dm.instance_count = level.width * level.height
	_dots.multimesh = dm
	_dots.material_override = dot_mat
	_content.add_child(_dots)

	for y in level.height:
		for x in level.width:
			var index := y * level.width + x
			var pos := Vector3(
				(x - (level.width - 1) * 0.5) * 1.0,
				TILE_TOP - 0.015,
				((level.height - 1) * 0.5 - y) * 1.0
			)
			mm.set_instance_transform(index, Transform3D(Basis.IDENTITY, pos))
			dm.set_instance_transform(index, Transform3D(Basis.IDENTITY, pos + Vector3(0.0, 0.045, 0.0)))


func _build_start_marker() -> void:
	_start_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.25
	torus.outer_radius = 0.31
	torus.rings = 24
	torus.ring_segments = 5
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.85)
	torus.material = mat
	_start_ring.mesh = torus
	_start_ring.position = cell_to_world(level.start) + Vector3(0.0, 0.115, 0.0)
	_content.add_child(_start_ring)


func _build_cursor() -> void:
	_cursor = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.9, 0.008, 0.9)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.16)
	box.material = mat
	_cursor.mesh = box
	_cursor.position = cell_to_world(_active_cell) + Vector3(0.0, 0.108, 0.0)
	_cursor.visible = false
	_content.add_child(_cursor)


func _build_lines() -> void:
	_line_material = MeshBuilder.line_material(false)
	_glow_material = MeshBuilder.line_material(false)
	_hint_material = MeshBuilder.line_material(false)
	_glow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	# Soft ink shadow under the candy lines (offset down and toward the camera).
	_glow_mesh = MeshInstance3D.new()
	_glow_mesh.mesh = ImmediateMesh.new()
	_glow_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(_glow_mesh)

	_line_mesh = MeshInstance3D.new()
	_line_mesh.mesh = ImmediateMesh.new()
	_line_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(_line_mesh)

	# Round bead joints at every touched grid node.
	_beads = MultiMeshInstance3D.new()
	var bm := MultiMesh.new()
	bm.transform_format = MultiMesh.TRANSFORM_3D
	bm.use_colors = true
	bm.mesh = PropFactory.bead_mesh(0.152)
	bm.instance_count = 0
	var bead_mat := StandardMaterial3D.new()
	bead_mat.albedo_color = accent.darkened(0.1)
	bead_mat.roughness = 0.55
	bm.mesh.material = bead_mat
	_beads.multimesh = bm
	_beads.material_override = bead_mat
	_beads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(_beads)

	_hint_mesh = MeshInstance3D.new()
	_hint_mesh.mesh = ImmediateMesh.new()
	_hint_mesh.visible = false
	_hint_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_content.add_child(_hint_mesh)


## The pencil is a world-space prop, so a small board would otherwise make it
## fill the sheet. Keep it around a third of the paper at every level size.
func _prop_scale() -> float:
	var span := maxf(float(level.width), float(level.height))
	return clampf(span / 7.0, 0.5, 1.15)


func _build_brush() -> void:
	_brush = Node3D.new()
	_brush.position = cell_to_world(_active_cell) + Vector3(0.0, LINE_Y, 0.0)
	_content.add_child(_brush)

	_pencil = PropFactory.make_pencil(_prop_scale())
	_pencil.rotation_degrees = Vector3(-12, -8, -34)
	_pencil.position = Vector3(0.02, -0.02, 0.02)
	for part in _pencil.get_children():
		if part is GeometryInstance3D:
			(part as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_brush.add_child(_pencil)

	# Contact shadow beneath the pencil tip.
	var shadow := MeshInstance3D.new()
	var shadow_mesh := CylinderMesh.new()
	shadow_mesh.top_radius = 0.22
	shadow_mesh.bottom_radius = 0.22
	shadow_mesh.height = 0.006
	shadow_mesh.radial_segments = 20
	var shadow_mat := StandardMaterial3D.new()
	shadow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.albedo_color = Color(0.32, 0.2, 0.06, 0.18)
	shadow_mesh.material = shadow_mat
	shadow.mesh = shadow_mesh
	shadow.position = Vector3(-0.03, 0.002, 0.03)
	_brush.add_child(shadow)

	_brush_light = OmniLight3D.new()
	_brush_light.light_color = Color("fff1c8")
	_brush_light.light_energy = 0.4
	_brush_light.omni_range = 2.0
	_brush_light.omni_attenuation = 1.5
	_brush_light.shadow_enabled = false
	_brush_light.visible = bool(_quality.get("extra_lights", true))
	_brush.add_child(_brush_light)

	_trail = CPUParticles3D.new()
	_trail.amount = int(14.0 * float(_quality.get("particles", 0.6))) + 2
	_trail.lifetime = 0.55
	_trail.local_coords = false
	_trail.emitting = false
	_trail.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_trail.emission_sphere_radius = 0.1
	_trail.direction = Vector3(0, 1, 0)
	_trail.spread = 180.0
	_trail.initial_velocity_min = 0.05
	_trail.initial_velocity_max = 0.45
	_trail.gravity = Vector3(0, 0.35, 0)
	_trail.scale_amount_min = 0.03
	_trail.scale_amount_max = 0.075
	_trail.color = accent.lightened(0.3)
	var dot := SphereMesh.new()
	dot.radius = 1.0
	dot.height = 2.0
	dot.radial_segments = 8
	dot.rings = 4
	var dot_mat := StandardMaterial3D.new()
	dot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dot_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	dot_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.55)
	dot.material = dot_mat
	_trail.mesh = dot
	_trail.material_override = dot_mat
	_brush.add_child(_trail)


func _build_effects() -> void:
	_burst = CPUParticles3D.new()
	_burst.amount = int(46.0 * float(_quality.get("particles", 0.6))) + 8
	_burst.lifetime = 1.1
	_burst.one_shot = true
	_burst.emitting = false
	_burst.explosiveness = 0.92
	_burst.local_coords = false
	_burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_burst.emission_sphere_radius = 0.35
	_burst.direction = Vector3(0, 1, 0)
	_burst.spread = 70.0
	_burst.initial_velocity_min = 1.5
	_burst.initial_velocity_max = 4.2
	_burst.gravity = Vector3(0, -3.2, 0)
	_burst.scale_amount_min = 0.04
	_burst.scale_amount_max = 0.11
	_burst.color = accent.lightened(0.2)
	var spark := SphereMesh.new()
	spark.radius = 1.0
	spark.height = 2.0
	spark.radial_segments = 8
	spark.rings = 4
	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	spark_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.85)
	spark.material = spark_mat
	_burst.mesh = spark
	_burst.material_override = spark_mat
	_burst.position = Vector3(0.0, 0.3, 0.0)
	_content.add_child(_burst)

	_celebration_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.42
	torus.outer_radius = 0.5
	torus.rings = 32
	torus.ring_segments = 6
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ring_mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.0)
	torus.material = ring_mat
	_celebration_ring.mesh = torus
	_celebration_ring.position = Vector3(0.0, 0.08, 0.0)
	_celebration_ring.visible = false
	_content.add_child(_celebration_ring)


# ---------------------------------------------------------------- visuals
func _refresh_all() -> void:
	_update_tiles()
	_refresh_lines()
	_preview_signal()


func _refresh_lines() -> void:
	if session == null or _line_mesh == null:
		return
	_line_mesh.mesh = _build_edge_mesh(_line_material, 0.145, false)
	_glow_mesh.mesh = _build_edge_mesh(_glow_material, 0.175, true)
	_refresh_beads()


func _build_edge_mesh(material: StandardMaterial3D, radius: float, shadow: bool) -> ImmediateMesh:
	var im := ImmediateMesh.new()
	if session == null or session.active.is_empty():
		return im
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	for key: String in session.active.keys():
		var edge := _endpoints_for_key(key)
		if edge.is_empty():
			continue
		var a: Vector3 = edge["a"]
		var b: Vector3 = edge["b"]
		var color := accent
		if not level.target_keys.has(key):
			color = UITheme.RED
		if shadow:
			a += Vector3(0.02, -0.028, 0.03)
			b += Vector3(0.02, -0.028, 0.03)
			color = Color(0.32, 0.2, 0.06, 0.16)
		MeshBuilder.add_tube(im, a, b, radius, color, 8)
	im.surface_end()
	return im


func _refresh_beads() -> void:
	if _beads == null or _beads.multimesh == null or session == null:
		return
	var nodes: Dictionary = {}
	for key: String in session.active.keys():
		var edge := _endpoints_for_key(key)
		if edge.is_empty():
			continue
		nodes[edge["a"]] = true
		nodes[edge["b"]] = true
	var mm := _beads.multimesh
	mm.instance_count = nodes.size()
	var i := 0
	for cell: Vector3 in nodes.keys():
		var pos := Vector3(cell.x, LINE_Y, cell.z)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))
		i += 1
	_beads.visible = nodes.size() > 0


func _endpoints_for_key(key: String) -> Dictionary:
	if _key_endpoints.has(key):
		var cached: Dictionary = _key_endpoints[key]
		return {
			"a": cell_to_world(cached["a"]) + Vector3(0.0, LINE_Y, 0.0),
			"b": cell_to_world(cached["b"]) + Vector3(0.0, LINE_Y, 0.0),
		}
	var parts := key.split("|")
	if parts.size() != 2:
		return {}
	var a_parts := parts[0].split(",")
	var b_parts := parts[1].split(",")
	if a_parts.size() != 2 or b_parts.size() != 2:
		return {}
	var a_cell := Vector2i(int(a_parts[0]), int(a_parts[1]))
	var b_cell := Vector2i(int(b_parts[0]), int(b_parts[1]))
	var edge := {"a": a_cell, "b": b_cell}
	_key_endpoints[key] = edge
	return {
		"a": cell_to_world(a_cell) + Vector3(0.0, LINE_Y, 0.0),
		"b": cell_to_world(b_cell) + Vector3(0.0, LINE_Y, 0.0),
	}


func _update_tiles() -> void:
	if _tiles == null or _tiles.multimesh == null:
		return
	_matched_cells.clear()
	if session != null:
		for key: String in session.active.keys():
			if not level.target_keys.has(key):
				continue
			var edge: Dictionary = _key_endpoints.get(key, {})
			if edge.is_empty():
				continue
			_matched_cells[edge["a"]] = true
			_matched_cells[edge["b"]] = true
	for y in level.height:
		for x in level.width:
			var index := y * level.width + x
			# Uniform notebook page: no checkerboard, no tinted cells.
			_tiles.multimesh.set_instance_color(index, UITheme.PAPER)


func _preview_signal() -> void:
	if session == null:
		return
	progress_changed.emit(
		session.matched_count(),
		level.target_count(),
		session.wrong_count(),
		level.wrong_limit
	)


# ------------------------------------------------------------------- input
func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled or session == null or level == null:
		return
	if session.completed_once or session.failed_once:
		return
	if OS.has_feature("mobile"):
		_handle_touch(event)
	else:
		_handle_mouse(event)


func _input(event: InputEvent) -> void:
	# Safety net: never keep a drag alive if a UI control swallowed the release.
	if event is InputEventScreenTouch and not event.pressed:
		_end_drag()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_end_drag()


func _handle_touch(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin_drag(event.position)
		else:
			_end_drag()
	elif event is InputEventScreenDrag:
		_continue_drag(event.position)


func _handle_mouse(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin_drag(event.position)
		else:
			_end_drag()
	elif event is InputEventMouseMotion and _dragging:
		_continue_drag(event.position)


func _begin_drag(screen_pos: Vector2) -> void:
	var target := _screen_to_cell(screen_pos)
	if target.x < 0:
		return
	_dragging = true
	_pointer_active = true
	_cursor.visible = true
	_cursor.position = cell_to_world(target) + Vector3(0.0, 0.108, 0.0)
	if target == _active_cell:
		return
	if LevelData.adjacent(_active_cell, target):
		_walk_to(target)
	else:
		# Tap anywhere to reposition the brush; no line is drawn by this move.
		_active_cell = target
		_move_brush(target, true)
		brush_moved.emit(target)
		AudioManager.play_sfx("draw", -10.0, 1.15)


func _continue_drag(screen_pos: Vector2) -> void:
	if not _dragging:
		return
	var target := _screen_to_cell(screen_pos)
	if target.x < 0:
		return
	if target == _active_cell:
		return
	_cursor.position = cell_to_world(target) + Vector3(0.0, 0.108, 0.0)
	_walk_to(target)


func _end_drag() -> void:
	_dragging = false
	_pointer_active = false
	if _cursor != null:
		_cursor.visible = false
	if _trail != null:
		_trail.emitting = false


func _walk_to(target: Vector2i) -> void:
	if not level.in_bounds(target):
		return
	var guard := 0
	while _active_cell != target and guard < 100:
		var dx := clampi(target.x - _active_cell.x, -1, 1)
		var dy := clampi(target.y - _active_cell.y, -1, 1)
		var next := _active_cell + Vector2i(dx, dy)
		if not level.in_bounds(next):
			break
		var previous := _active_cell
		session.step(previous, next)
		_active_cell = next
		_move_brush(next, true)
		brush_moved.emit(next)
		guard += 1
		if session.completed_once or session.failed_once:
			break


func _move_brush(cell: Vector2i, animate: bool) -> void:
	if _brush == null:
		return
	var target_pos := cell_to_world(cell) + Vector3(0.0, LINE_Y, 0.0)
	if _brush_tween != null and _brush_tween.is_valid():
		_brush_tween.kill()
	if animate:
		_brush_tween = create_tween()
		_brush_tween.tween_property(_brush, "position", target_pos, 0.075) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		_brush.position = target_pos
	if _trail != null:
		_trail.emitting = int(_quality.get("particles", 0.6) * 100.0) > 0


func _screen_to_cell(screen_pos: Vector2) -> Vector2i:
	if camera == null:
		return Vector2i(-1, -1)
	var origin := camera.project_ray_origin(screen_pos)
	var direction := camera.project_ray_normal(screen_pos)
	if absf(direction.y) < 0.00001:
		return Vector2i(-1, -1)
	var t := (LINE_Y - origin.y) / direction.y
	if t <= 0.0:
		return Vector2i(-1, -1)
	var hit := origin + direction * t
	var half_w := level.width * 0.5 + 0.15
	var half_h := level.height * 0.5 + 0.15
	if absf(hit.x) > half_w or absf(hit.z) > half_h:
		return Vector2i(-1, -1)
	var cell := Vector2i(
		roundi(hit.x + (level.width - 1) * 0.5),
		roundi((level.height - 1) * 0.5 - hit.z)
	)
	if not level.in_bounds(cell):
		return Vector2i(-1, -1)
	return cell


# ------------------------------------------------------------------- state
func _on_session_changed() -> void:
	_refresh_all()


func _on_edge_changed(a: Vector2i, b: Vector2i, is_active: bool) -> void:
	var key := LevelData.edge_key(a, b)
	if not is_active:
		AudioManager.play_sfx("draw", -6.0, 1.1)
		SettingsManager.vibrate(8)
		return
	if level.target_keys.has(key):
		AudioManager.play_sfx("connect", -5.0, 1.0 + randf_range(-0.04, 0.08))
		SettingsManager.vibrate(14)
	else:
		AudioManager.play_sfx("error", -8.0, 1.0)
		if camera != null:
			camera.shake(0.05)
		stray_line.emit()


func _on_completed() -> void:
	AudioManager.play_sfx("success", -2.0)
	SettingsManager.vibrate(45)
	if camera != null:
		camera.success_zoom()
	_play_completion_effects()
	if _trail != null:
		_trail.emitting = false
	puzzle_completed.emit(session.compute_stars())


func _on_failed() -> void:
	AudioManager.play_sfx("fail", -2.0)
	SettingsManager.vibrate(70)
	if camera != null:
		camera.shake(0.14)
	puzzle_failed.emit()


func _play_completion_effects() -> void:
	if _burst != null:
		_burst.restart()
		_burst.emitting = true
	if _celebration_ring != null:
		var mat := _celebration_ring.mesh.material as StandardMaterial3D
		_celebration_ring.visible = true
		_celebration_ring.scale = Vector3.ONE * 0.3
		mat.albedo_color = Color(accent.r, accent.g, accent.b, 0.7)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(_celebration_ring, "scale", Vector3.ONE * 7.0, 0.9) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(mat, "albedo_color", Color(accent.r, accent.g, accent.b, 0.0), 0.9)
	if _line_mesh != null:
		var pop := create_tween()
		pop.tween_property(_line_mesh, "scale", Vector3.ONE * 1.025, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(_line_mesh, "scale", Vector3.ONE, 0.3)


# -------------------------------------------------------------------- API
func undo() -> bool:
	if session == null or session.completed_once or session.failed_once:
		return false
	if not session.undo():
		return false
	AudioManager.play_sfx("draw", -4.0, 0.9)
	_refresh_all()
	return true


func reset_puzzle() -> void:
	if session == null:
		return
	session.reset()
	_active_cell = level.start
	_move_brush(_active_cell, false)
	_cursor.visible = false
	_refresh_all()
	AudioManager.play_sfx("draw", -4.0, 0.85)


func use_hint() -> Dictionary:
	if session == null or session.completed_once or session.failed_once:
		return {}
	var edge := session.hint(_active_cell)
	if edge.is_empty():
		return {}
	_show_hint_flash(edge)
	AudioManager.play_sfx("unlock", -6.0, 1.05)
	_refresh_all()
	return edge


func _show_hint_flash(edge: Dictionary) -> void:
	if _hint_mesh == null:
		return
	var a: Vector3 = cell_to_world(edge["a"]) + Vector3(0.0, LINE_Y + 0.02, 0.0)
	var b: Vector3 = cell_to_world(edge["b"]) + Vector3(0.0, LINE_Y + 0.02, 0.0)
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _hint_material)
	MeshBuilder.add_tube(im, a, b, 0.085, Color(UITheme.YELLOW.r, UITheme.YELLOW.g, UITheme.YELLOW.b, 0.9), 7)
	im.surface_end()
	_hint_mesh.mesh = im
	_hint_mesh.visible = true
	_hint_material.albedo_color = Color.WHITE
	if _hint_tween != null and _hint_tween.is_valid():
		_hint_tween.kill()
	_hint_tween = create_tween()
	_hint_tween.tween_interval(0.45)
	_hint_tween.tween_property(_hint_material, "albedo_color", Color(1, 1, 1, 0.0), 0.8)
	_hint_tween.tween_callback(func() -> void: _hint_mesh.visible = false)


func _process(delta: float) -> void:
	if _brush_light == null:
		return
	_idle_time += delta
	if _pencil != null:
		_pencil.position.y = sin(_idle_time * 2.1) * 0.018
		_pencil.rotation_degrees = Vector3(
			-12.0 + sin(_idle_time * 1.6) * 1.4,
			-8.0 + sin(_idle_time * 1.1) * 2.0,
			-34.0 + sin(_idle_time * 2.3) * 2.2
		)
	_brush_light.light_energy = 0.38 + sin(_idle_time * 2.0) * 0.06
	if _start_ring != null:
		_start_ring.scale = Vector3.ONE * (1.0 + sin(_idle_time * 2.6) * 0.05)


func current_cell() -> Vector2i:
	return _active_cell


func cell_to_world(cell: Vector2i) -> Vector3:
	return Vector3(
		(cell.x - (level.width - 1) * 0.5) * 1.0,
		0.0,
		((level.height - 1) * 0.5 - cell.y) * 1.0
	)


func play_intro() -> void:
	if _content == null:
		return
	_content.scale = Vector3.ONE * 0.92
	var tween := create_tween()
	tween.tween_property(_content, "scale", Vector3.ONE, 0.65) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _brush != null:
		_brush.scale = Vector3.ZERO
		var pop := create_tween()
		pop.tween_interval(0.15)
		pop.tween_property(_brush, "scale", Vector3.ONE, 0.4) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if camera != null:
		camera.play_intro()
