class_name BoardCamera
extends Camera3D
## Perspective camera that auto-fits any board size, adds a gentle idle sway,
## and supports intro zoom, success zoom and impact shake.

var _look_target := Vector3.ZERO
var _fit_position := Vector3.ZERO
var _zoom := 1.0
var _zoom_target := 1.0
var _time := 0.0
var _shake := 0.0
var _sway_enabled := true
var _fitted := false


func _ready() -> void:
	fov = 42.0
	near = 0.1
	far = 80.0
	current = true


func fit_to_board(width: float, height: float, animate: bool = false) -> void:
	# The board is drawn from cell centres, so its paper is one cell wider and
	# taller than the line span. Fit the paper, not the far-away bounding box.
	var span := maxf(width, height) + 0.9
	var aspect := get_viewport().get_visible_rect().size.aspect()
	if aspect <= 0.01:
		aspect = 0.5625
	var fov_rad := deg_to_rad(fov)
	var dist_h := (span * 0.5) / tan(fov_rad * 0.5)
	var dist_w := (span * 0.5) / (tan(fov_rad * 0.5) * aspect)
	var dist := maxf(dist_h, dist_w) * 1.16
	_look_target = Vector3(0.0, 0.15, 0.0)
	var elevation := deg_to_rad(74.0)
	var direction := Vector3(0.0, sin(elevation), cos(elevation)).normalized()
	_fit_position = _look_target + direction * dist
	# Keep the board slightly below the vertical centre so the HUD breathes.
	v_offset = 0.53
	if animate:
		position = _fit_position * 1.18 + Vector3(0.0, 1.2, 0.0)
		_zoom = 1.18
		var tween := create_tween()
		tween.tween_property(self, "position", _fit_position, 0.75) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		position = _fit_position
	_zoom = 1.0
	_zoom_target = 1.0
	_fitted = true
	look_at(_look_target, Vector3.UP)


func play_intro() -> void:
	if not _fitted:
		return
	position = _fit_position * 1.22 + Vector3(0.0, 1.6, 0.0)
	_zoom = 1.22
	var tween := create_tween()
	tween.tween_property(self, "position", _fit_position, 0.9) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func success_zoom() -> void:
	_zoom_target = 0.84
	var tween := create_tween()
	tween.tween_property(self, "v_offset", 0.16, 0.8).set_trans(Tween.TRANS_SINE)


func shake(amount: float = 0.06) -> void:
	_shake = maxf(_shake, amount)


func _process(delta: float) -> void:
	if not _fitted:
		return
	_time += delta
	_zoom = lerpf(_zoom, _zoom_target, minf(1.0, delta * 3.2))
	var sway := Vector3.ZERO
	if _sway_enabled:
		sway = Vector3(sin(_time * 0.35) * 0.05, 0.0, cos(_time * 0.28) * 0.04) * _zoom
	_shake = maxf(0.0, _shake - delta * 0.45)
	var shake_offset := Vector3(
		sin(_time * 67.0) * _shake,
		cos(_time * 53.0) * _shake * 0.6,
		0.0
	)
	position = _look_target + (_fit_position - _look_target) * _zoom + sway + shake_offset
	look_at(_look_target + sway * 0.4, Vector3.UP)


func set_sway(enabled: bool) -> void:
	_sway_enabled = enabled
