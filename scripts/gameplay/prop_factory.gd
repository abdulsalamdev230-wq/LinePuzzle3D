class_name PropFactory
extends RefCounted
## Procedural reference-style props. No external models: paper, candy lines and
## a chunky wooden pencil are built from Godot primitives so they stay crisp at
## every resolution and cost very little on mobile GPUs.

const INK := Color("24324a")
const YELLOW := Color("FFC61E")
const YELLOW_DARK := Color("DFA011")
const WOOD := Color("E4AE68")
const ERASER := Color("FF5470")
const METAL := Color("C9D2DD")


static func material(color: Color, roughness: float = 0.72, unshaded: bool = false, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


static func outline_material(width: float = 0.014) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = INK
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_FRONT
	mat.grow = true
	mat.grow_amount = width
	return mat


static func add_outline(part: MeshInstance3D, mesh: Mesh, width: float = 0.014) -> void:
	var shell := MeshInstance3D.new()
	shell.mesh = mesh
	shell.material_override = outline_material(width)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.add_child(shell)


static func _part(parent: Node3D, mesh: Mesh, color: Color, y: float, outline: bool = true, roughness: float = 0.62, metallic: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var mat := material(color, roughness, false, metallic)
	mi.material_override = mat
	mi.position.y = y
	parent.add_child(mi)
	if outline:
		add_outline(mi, mesh)
	return mi


## Big reference-style pencil with its graphite point at the local origin,
## pointing up +Y. Bright yellow faceted body, metal ferrule, rounded pink
## eraser cap, sharpened wood cone and a blue graphite tip. No ink outlines:
## the reference pencil is a glossy shaded 3D object.
static func make_pencil(scale_factor: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Pencil"

	# Blue graphite point.
	var graphite := CylinderMesh.new()
	graphite.top_radius = 0.045
	graphite.bottom_radius = 0.008
	graphite.height = 0.16
	graphite.radial_segments = 12
	_part(root, graphite, Color("2F6FB0"), 0.0, false, 0.35)

	# Sharpened wood cone.
	var tip := CylinderMesh.new()
	tip.top_radius = 0.205
	tip.bottom_radius = 0.052
	tip.height = 0.46
	tip.radial_segments = 16
	_part(root, tip, WOOD, 0.29, false, 0.55)

	# Small darker wood ring where the cone meets the paint.
	var collar := CylinderMesh.new()
	collar.top_radius = 0.212
	collar.bottom_radius = 0.212
	collar.height = 0.045
	collar.radial_segments = 18
	_part(root, collar, Color("c98f4e"), 0.545, false, 0.55)

	# Faceted yellow body.
	var body := CylinderMesh.new()
	body.top_radius = 0.215
	body.bottom_radius = 0.215
	body.height = 1.26
	body.radial_segments = 6
	body.rings = 1
	_part(root, body, YELLOW, 1.19, false, 0.32)

	# Dark facet stripes read as the classic hex pencil faces.
	for offset_x: float in [-0.09, 0.09]:
		var facet := BoxMesh.new()
		facet.size = Vector3(0.045, 1.18, 0.012)
		var facet_mi := MeshInstance3D.new()
		facet_mi.mesh = facet
		facet_mi.material_override = material(YELLOW_DARK, 0.45)
		facet_mi.position = Vector3(offset_x, 1.19, 0.183)
		root.add_child(facet_mi)

	# Metal ferrule with two raised bands.
	var ferrule := CylinderMesh.new()
	ferrule.top_radius = 0.226
	ferrule.bottom_radius = 0.222
	ferrule.height = 0.15
	ferrule.radial_segments = 18
	_part(root, ferrule, METAL, 1.895, false, 0.22, 0.75)
	for band_y: float in [1.845, 1.945]:
		var band := CylinderMesh.new()
		band.top_radius = 0.232
		band.bottom_radius = 0.232
		band.height = 0.022
		band.radial_segments = 18
		_part(root, band, METAL.darkened(0.16), band_y, false, 0.3, 0.8)

	# Rounded pink eraser: cylinder plus a squashed sphere cap.
	var eraser := CylinderMesh.new()
	eraser.top_radius = 0.214
	eraser.bottom_radius = 0.218
	eraser.height = 0.3
	eraser.radial_segments = 20
	_part(root, eraser, ERASER, 2.12, false, 0.5)
	var cap := SphereMesh.new()
	cap.radius = 0.214
	cap.height = 0.22
	cap.radial_segments = 20
	cap.rings = 8
	var cap_mi := MeshInstance3D.new()
	cap_mi.mesh = cap
	cap_mi.material_override = material(ERASER, 0.48)
	cap_mi.position.y = 2.27
	cap_mi.scale = Vector3(1.0, 0.62, 1.0)
	root.add_child(cap_mi)

	root.scale = Vector3.ONE * scale_factor
	return root


static func bead_mesh(radius: float = 0.105) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 7
	return mesh
