extends Node
## Development-only screenshot harness: renders each screen and saves PNGs so
## layout and art direction can be reviewed. Not part of the shipped game.
## Run: godot --path . res://tools/capture_screens.tscn --resolution 540x960

const OUT_DIR := "res://tests/artifacts"

var _out_abs: String


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_out_abs = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(_out_abs)
	await get_tree().create_timer(0.6).timeout

	await _capture("menu", "res://scenes/menu/main_menu.tscn", 1.0, Callable())
	await _capture("levels", "res://scenes/level_select/level_select.tscn", 1.4, Callable())
	await _capture("settings", "res://scenes/settings/settings.tscn", 0.8, Callable())
	await _capture("how_to_play", "res://scenes/how_to_play/how_to_play.tscn", 0.9, Callable())
	await _capture("level_info", "res://scenes/level_info/level_info.tscn", 0.9, _setup_level_info)
	await _capture("confirm", "res://scenes/dialogs/confirm_dialog.tscn", 0.9, _setup_confirm)
	await _capture("loading", "res://scenes/loading/loading.tscn", 0.9, Callable())
	GameManager.current_level_id = 1
	await _capture("gameplay_level_1", "res://scenes/gameplay/gameplay.tscn", 1.6, _setup_gameplay)
	GameManager.current_level_id = 2
	await _capture("gameplay_level_2", "res://scenes/gameplay/gameplay.tscn", 1.6, _setup_gameplay)
	GameManager.current_level_id = 100
	await _capture("gameplay", "res://scenes/gameplay/gameplay.tscn", 1.6, _setup_gameplay)
	await _capture("victory", "res://scenes/victory/victory.tscn", 1.6, _setup_victory)
	await _capture("failure", "res://scenes/failure/failure.tscn", 1.0, _setup_failure)
	await _capture("pause", "res://scenes/pause/pause.tscn", 0.9, Callable())
	await _capture("splash", "res://scenes/splash/splash.tscn", 1.4, Callable())
	print("Screenshots written to ", _out_abs)
	get_tree().quit(0)


func _capture(shot_name: String, scene_path: String, settle: float, setup: Callable) -> void:
	var packed: PackedScene = load(scene_path)
	if packed == null:
		printerr("Cannot load ", scene_path)
		return
	var screen: Node = packed.instantiate()
	add_child(screen)
	if setup.is_valid():
		await setup.call(screen)
	await get_tree().create_timer(settle).timeout
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var path := "%s/%s.png" % [_out_abs, shot_name]
	var err := image.save_png(path)
	print("shot %s -> %s (%s)" % [shot_name, path, err])
	if get_tree().paused:
		get_tree().paused = false
	screen.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _setup_gameplay(screen: Node) -> void:
	await get_tree().create_timer(1.0).timeout
	var board: DrawingBoard = screen.get_node_or_null("Board")
	if board == null:
		return
	if board.session != null:
		# Leave at least one edge unsolved so the capture shows gameplay, not victory.
		var steps := mini(2, board.level.solution.size() - 2)
		for i in maxi(0, steps):
			board.session.step(board.level.solution[i], board.level.solution[i + 1])
	await get_tree().create_timer(0.4).timeout


func _setup_victory(screen: Node) -> void:
	var lvl: LevelData = LevelManager.get_level(18)
	var result := {"level_id": 18, "stars": 3, "moves": 12, "seconds": 41.0, "hints": 0, "next_id": 19}
	screen.setup(result, lvl)


func _setup_failure(screen: Node) -> void:
	screen.setup(LevelManager.get_level(18))


func _setup_level_info(screen: Node) -> void:
	screen.setup(LevelManager.get_level(18))


func _setup_confirm(screen: Node) -> void:
	screen.setup("RESET ALL PROGRESS?", "This erases every completed level, star and unlocked puzzle. It cannot be undone.", "RESET EVERYTHING", "KEEP MY STARS", true)
