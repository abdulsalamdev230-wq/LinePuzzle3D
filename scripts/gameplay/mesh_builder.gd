class_name MeshBuilder
extends RefCounted
## Procedural geometry helpers. Lines are built as triangular tubes inside a
## single ImmediateMesh, keeping the whole drawing at one draw call per layer.


static func add_tube(
	im: ImmediateMesh,
	from: Vector3,
	to: Vector3,
	radius: float,
	color: Color,
	sides: int = 7
) -> void:
	var delta := to - from
	if delta.length_squared() < 0.000001:
		return
	var axis := delta.normalized()
	var reference := Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
	var u := axis.cross(reference).normalized()
	var v := axis.cross(u).normalized()
	var ring_from: Array[Vector3] = []
	var ring_to: Array[Vector3] = []
	for i in sides:
		var angle := TAU * float(i) / float(sides)
		var offset := (u * cos(angle) + v * sin(angle)) * radius
		ring_from.append(from + offset)
		ring_to.append(to + offset)
	for i in sides:
		var j := (i + 1) % sides
		var n1 := (ring_from[i] - from).normalized()
		var n2 := (ring_from[j] - from).normalized()
		_vertex(im, ring_from[i], n1, color)
		_vertex(im, ring_to[i], n1, color)
		_vertex(im, ring_to[j], n2, color)
		_vertex(im, ring_from[i], n1, color)
		_vertex(im, ring_to[j], n2, color)
		_vertex(im, ring_from[j], n2, color)
	# Caps keep the line ends looking solid from the tilted camera.
	for i in sides:
		var j := (i + 1) % sides
		_vertex(im, from, -axis, color)
		_vertex(im, ring_from[i], -axis, color)
		_vertex(im, ring_from[j], -axis, color)
		_vertex(im, to, axis, color)
		_vertex(im, ring_to[j], axis, color)
		_vertex(im, ring_to[i], axis, color)


static func add_sphere_glow(im: ImmediateMesh, center: Vector3, radius: float, color: Color, rings: int = 5, segments: int = 8) -> void:
	for r in rings:
		var theta_a := PI * float(r) / float(rings)
		var theta_b := PI * float(r + 1) / float(rings)
		for s in segments:
			var phi_a := TAU * float(s) / float(segments)
			var phi_b := TAU * float(s + 1) / float(segments)
			var p1 := _sphere_point(center, radius, theta_a, phi_a)
			var p2 := _sphere_point(center, radius, theta_b, phi_a)
			var p3 := _sphere_point(center, radius, theta_b, phi_b)
			var p4 := _sphere_point(center, radius, theta_a, phi_b)
			_vertex(im, p1, (p1 - center).normalized(), color)
			_vertex(im, p2, (p2 - center).normalized(), color)
			_vertex(im, p3, (p3 - center).normalized(), color)
			_vertex(im, p1, (p1 - center).normalized(), color)
			_vertex(im, p3, (p3 - center).normalized(), color)
			_vertex(im, p4, (p4 - center).normalized(), color)


static func _sphere_point(center: Vector3, radius: float, theta: float, phi: float) -> Vector3:
	return center + Vector3(
		sin(theta) * cos(phi),
		cos(theta),
		sin(theta) * sin(phi)
	) * radius


static func _vertex(im: ImmediateMesh, position: Vector3, normal: Vector3, color: Color) -> void:
	im.surface_set_color(color)
	im.surface_set_normal(normal)
	im.surface_add_vertex(position)


static func line_material(additive: bool, glow: bool = false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	if additive:
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if glow:
		mat.disable_receive_shadows = true
	return mat
