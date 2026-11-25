extends Node3D
## Gameplay screen controller. Owns the HUD, environment, level session and all
## overlay routing. Puzzle rules live in PuzzleSession; 3D lives in DrawingBoard.

const PAUSE_SCENE := preload("res://scenes/pause/pause.tscn")
const VICTORY_SCENE := preload("res://scenes/victory/victory.tscn")
const FAILURE_SCENE := preload("res://scenes/failure/failure.tscn")

@onready var world_environment: WorldEnvironment = $WorldEnvironment
@onready var key_light: DirectionalLight3D = $KeyLight
@onready var fill_light: DirectionalLight3D = $FillLight
@onready var board: DrawingBoard = $Board
@onready var board_camera: BoardCamera = $Camera
@onready var hud_layer: CanvasLayer = $HUD
@onready var hud_root: Control = $HUD/Root
@onready var top_area: MarginContainer = %TopArea
@onready var bottom_dock: MarginContainer = %BottomDock
@onready var level_label: Label = %LevelLabel
@onready var tier_label: Label = %TierLabel
@onready var coin_hud: CoinBadge = %CoinHud
@onready var preview: TargetPreview = %Preview
@onready var progress: ProgressBar = %Progress
@onready var progress_label: Label = %ProgressLabel
@onready var stray_label: Label = %StrayLabel
@onready var toast: Label = %Toast
@onready var instruction: Label = %Instruction
@onready var undo_btn: GameButton = %UndoBtn
@onready var hint_btn: GameButton = %HintBtn
@onready var reset_btn: GameButton = %ResetBtn
@onready var pause_btn: GameButton = %PauseBtn

var level: LevelData
var _resolving: bool = false
var _overlay: Control
var _toast_tween: Tween
var _hint_used: int = 0


func _ready() -> void:
	GameManager.current_screen = "gameplay"
	level = LevelManager.get_level(GameManager.current_level_id)
	if level == null:
		push_error("Gameplay: invalid level id %d" % GameManager.current_level_id)
		return
	hud_root.theme = UITheme.get_theme()
	UITheme.apply_safe_area(top_area, 18)
	UITheme.apply_safe_area(bottom_dock, 18)
	_configure_environment()
	_configure_hud()
	board.setup(level, board_camera)
	board_camera.fit_to_board(level.width, level.height)
	board.play_intro()
	board.progress_changed.connect(_on_progress)
	board.puzzle_completed.connect(_on_puzzle_completed)
	board.puzzle_failed.connect(_on_puzzle_failed)
	board.stray_line.connect(_on_stray_line)
	board.brush_moved.connect(_on_brush_moved)
	_on_progress(board.session.matched_count(), level.target_count(), 0, level.wrong_limit)
	AudioManager.play_music("game")
	_spawn_ambient_dust()
	_play_hud_intro()


func _configure_environment() -> void:
	var preset := SettingsManager.quality_preset()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = UITheme.CREAM
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff3d8")
	env.ambient_light_energy = 0.92
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	world_environment.environment = env

	key_light.rotation_degrees = Vector3(-58, -34, 0)
	key_light.light_color = Color("fff6e2")
	key_light.light_energy = 1.05
	key_light.shadow_enabled = bool(preset["shadows"])
	key_light.directional_shadow_max_distance = 30.0 if SettingsManager.quality_index() >= 2 else 22.0
	key_light.shadow_bias = 0.03
	key_light.shadow_blur = 1.0 if SettingsManager.quality_index() >= 2 else 1.6
	key_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS

	fill_light.rotation_degrees = Vector3(28, 142, 0)
	fill_light.light_color = Color("ffe0b0")
	fill_light.light_energy = 0.38
	fill_light.shadow_enabled = false
	fill_light.visible = bool(preset["extra_lights"])

	# The references show the notebook sheet floating on a flat, bright cream
	# backdrop. A lit table slab used to tint that backdrop tan, so the clear
	# colour now carries the cream and the sheet keeps its own soft shadow.


func _configure_hud() -> void:
	level_label.text = "LEVEL %d" % level.id
	tier_label.text = "%s  •  %d LINES" % [LevelData.tier_label(level.tier).to_upper(), level.target_count()]
	coin_hud.set_count(SaveManager.total_stars())
	preview.set_level(level)
	progress.max_value = maxf(1.0, float(level.target_count()))
	progress.value = 0.0
	progress_label.text = "0 / %d" % level.target_count()
	stray_label.text = "STRAY 0/%d" % level.wrong_limit
	stray_label.add_theme_color_override("font_color", UITheme.MUTED)
	instruction.text = "Swipe the Pencil\nto Solve!"
	undo_btn.disabled = true
	pause_btn.pressed.connect(_open_pause)
	undo_btn.pressed.connect(_on_undo)
	hint_btn.pressed.connect(_on_hint)
	reset_btn.pressed.connect(_on_reset)


func _play_hud_intro() -> void:
	hud_root.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(hud_root, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE)


func _on_progress(matched: int, total: int, wrong: int, limit: int) -> void:
	progress.max_value = maxf(1.0, float(total))
	var tween := create_tween()
	tween.tween_property(progress, "value", float(matched), 0.22)
	progress_label.text = "%d / %d" % [matched, total]
	var matched_keys: Dictionary = {}
	if board.session != null:
		for key: String in board.session.active.keys():
			if level.target_keys.has(key):
				matched_keys[key] = true
	preview.set_matched(matched_keys)
	stray_label.text = "STRAY %d/%d" % [wrong, limit]
	stray_label.add_theme_color_override("font_color", UITheme.RED if wrong > 0 else UITheme.INK_SOFT)
	undo_btn.disabled = board.session == null or board.session.active.is_empty()


func _on_stray_line() -> void:
	_show_toast("Stray line — tap it again to erase", UITheme.RED)


func _on_brush_moved(_cell: Vector2i) -> void:
	pass


func _on_undo() -> void:
	if board.undo():
		_show_toast("Last line undone", UITheme.INK_SOFT)


func _on_hint() -> void:
	if _resolving:
		return
	var edge := board.use_hint()
	if not edge.is_empty():
		_hint_used += 1
		_show_toast("Hint added — stars max out at two", UITheme.ORANGE)
	else:
		_show_toast("Nothing to reveal", UITheme.INK_SOFT)


func _on_reset() -> void:
	if _resolving:
		return
	board.reset_puzzle()
	_show_toast("Board cleared", UITheme.INK_SOFT)


func _on_puzzle_completed(stars: int) -> void:
	if _resolving:
		return
	_resolving = true
	board.input_enabled = false
	hint_btn.disabled = true
	undo_btn.disabled = true
	reset_btn.disabled = true
	await get_tree().create_timer(0.85).timeout
	if not is_inside_tree():
		return
	var result := GameManager.finish_level(stars, board.session.moves, board.session.hints_used)
	var victory := VICTORY_SCENE.instantiate()
	hud_layer.add_child(victory)
	victory.setup(result, level)
	victory.next_requested.connect(_go_next)
	victory.replay_requested.connect(_replay)
	victory.menu_requested.connect(_go_levels)
	victory.home_requested.connect(_go_menu)
	AudioManager.play_sfx("complete", -3.0)


func _on_puzzle_failed() -> void:
	if _resolving:
		return
	_resolving = true
	board.input_enabled = false
	await get_tree().create_timer(0.6).timeout
	if not is_inside_tree():
		return
	var failure := FAILURE_SCENE.instantiate()
	hud_layer.add_child(failure)
	failure.setup(level)
	failure.retry_requested.connect(_replay)
	failure.hint_requested.connect(_on_failure_hint.bind(failure))
	failure.levels_requested.connect(_go_levels)
	failure.home_requested.connect(_go_menu)


func _on_failure_hint(overlay: Control) -> void:
	_resolving = false
	board.input_enabled = true
	hint_btn.disabled = false
	undo_btn.disabled = false
	reset_btn.disabled = false
	overlay.queue_free()
	board.reset_puzzle()
	board.use_hint()
	_show_toast("Fresh start with a free hint", UITheme.ORANGE)


func _open_pause() -> void:
	if _resolving or _overlay != null:
		return
	var pause := PAUSE_SCENE.instantiate()
	hud_layer.add_child(pause)
	_overlay = pause
	pause.resume_requested.connect(_close_pause)
	pause.restart_requested.connect(_restart)
	pause.levels_requested.connect(_go_levels)
	pause.menu_requested.connect(_go_menu)


func _close_pause() -> void:
	get_tree().paused = false
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null


func _restart() -> void:
	get_tree().paused = false
	GameManager.start_level(level.id)
	SceneManager.goto("gameplay")


func _replay() -> void:
	GameManager.start_level(level.id)
	SceneManager.goto("gameplay")


func _go_next() -> void:
	var next_id := LevelManager.next_level_id(level.id)
	if next_id <= 0:
		_go_levels()
		return
	GameManager.start_level(next_id)
	SceneManager.goto("gameplay")


func _go_levels() -> void:
	SceneManager.goto("level_select")


func _go_menu() -> void:
	get_tree().paused = false
	SceneManager.goto("menu")


func _leave_level() -> void:
	if _resolving:
		return
	SceneManager.goto("level_select")


func _show_toast(text: String, color: Color = UITheme.INK) -> void:
	toast.text = text
	toast.add_theme_color_override("font_color", color)
	toast.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.8)
	_toast_tween.tween_property(toast, "modulate:a", 0.0, 0.45)


func _spawn_ambient_dust() -> void:
	var dust := CPUParticles3D.new()
	dust.name = "AmbientDust"
	dust.amount = int(20.0 * float(SettingsManager.quality_preset().get("particles", 0.6))) + 6
	dust.lifetime = 7.0
	dust.preprocess = 3.0
	dust.emitting = true
	dust.local_coords = false
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(level.width * 0.7, 0.5, level.height * 0.7)
	dust.position = Vector3(0, 0.8, 0)
	dust.direction = Vector3(0, 1, 0)
	dust.spread = 40.0
	dust.initial_velocity_min = 0.03
	dust.initial_velocity_max = 0.18
	dust.gravity = Vector3(0, 0.02, 0)
	dust.scale_amount_min = 0.008
	dust.scale_amount_max = 0.022
	dust.color = Color(1.0, 0.93, 0.72, 0.4)
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(1.0, 0.9, 0.62, 0.55)
	mesh.material = mat
	dust.mesh = mesh
	dust.material_override = mat
	add_child(dust)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _resolving:
			_go_levels()
		elif _overlay != null:
			return # the pause overlay owns back navigation
		else:
			# Open the pause menu on the next idle frame. Godot's window
			# notification is propagated to every node under the root window and
			# iterates live children, so an overlay added during this callback
			# would receive the same back event and immediately close itself.
			_open_pause.call_deferred()
