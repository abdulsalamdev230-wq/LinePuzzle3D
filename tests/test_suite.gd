extends Node
## Headless test suite for Line Puzzle 3D.
## Run: godot --headless --path . res://tests/test_runner.tscn

var _failures: int = 0
var _checks: int = 0
var _save_test_path := "user://test_save_%d.json" % Time.get_ticks_msec()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	print("=== LINE PUZZLE 3D — TEST SUITE ===")
	await get_tree().process_frame
	_test_level_library()
	_test_every_level_solvable()
	_test_puzzle_rules()
	_test_star_rules()
	_test_save_system()
	_test_theme_and_assets()
	_test_scenes_parse()
	await _test_ui_screens()
	await _test_redesign_flows()
	await _test_back_button_pause()
	await _test_gameplay_integration()
	print("---")
	print("Checks: %d   Failures: %d" % [_checks, _failures])
	if _failures > 0:
		print("RESULT: FAIL")
		get_tree().quit(1)
	else:
		print("RESULT: PASS")
		get_tree().quit(0)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("  FAIL: " + message)


func _test_level_library() -> void:
	print("[levels] library integrity")
	var path := "res://resources/levels/levels.json"
	_check(FileAccess.file_exists(path), "levels.json exists")
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	_check(typeof(parsed) == TYPE_DICTIONARY, "levels.json parses")
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var raw: Dictionary = parsed
	var arr: Array = raw.get("levels", [])
	_check(arr.size() == 200, "200 levels present (got %d)" % arr.size())
	var tier_counts := {"easy": 0, "beginner": 0, "medium": 0, "hard": 0, "expert": 0, "master": 0}
	var signatures := {}
	var previous_edges := 0
	for i in arr.size():
		var lvl := LevelData.from_dict(arr[i])
		_check(lvl.id == i + 1, "level id sequential at %d" % (i + 1))
		_check(lvl.width >= 2 and lvl.height >= 2, "level %d grid valid" % lvl.id)
		_check(lvl.edges.size() >= 2, "level %d has edges" % lvl.id)
		_check(lvl.target_keys.size() == lvl.edges.size(), "level %d has no duplicate edges" % lvl.id)
		_check(lvl.in_bounds(lvl.start), "level %d start inside grid" % lvl.id)
		_check(lvl.solution.size() == lvl.edges.size() + 1, "level %d trail length matches edges" % lvl.id)
		_check(lvl.solution.size() > 0 and lvl.solution[0] == lvl.start, "level %d trail starts at brush" % lvl.id)
		tier_counts[lvl.tier] = int(tier_counts.get(lvl.tier, 0)) + 1
		var sig := "%dx%d:" % [lvl.width, lvl.height]
		var keys: Array = lvl.target_keys.keys()
		keys.sort()
		sig += ";".join(keys)
		_check(not signatures.has(sig), "level %d drawing is unique" % lvl.id)
		signatures[sig] = true
		for e: Dictionary in lvl.edges:
			_check(lvl.in_bounds(e["a"]) and lvl.in_bounds(e["b"]), "level %d edge in bounds" % lvl.id)
			_check(LevelData.adjacent(e["a"], e["b"]), "level %d edge adjacent" % lvl.id)
		_check(lvl.edges.size() >= previous_edges, "level %d line count does not regress" % lvl.id)
		previous_edges = lvl.edges.size()
	_check(tier_counts["beginner"] == 20, "20 beginner levels (tutorial)")
	_check(tier_counts["easy"] == 30, "30 easy levels")
	_check(tier_counts["medium"] == 50, "50 medium levels")
	_check(tier_counts["hard"] == 50, "50 hard levels")
	_check(tier_counts["expert"] == 30, "30 expert levels")
	_check(tier_counts["master"] == 20, "20 master levels")


func _test_every_level_solvable() -> void:
	print("[levels] every puzzle solvable with real game rules")
	var lm: Node = load("res://scripts/managers/level_manager.gd").new()
	_check(lm.load_levels(), "LevelManager loads levels")
	_check(lm.total_levels() == 200, "LevelManager indexes 200 levels")
	for lvl: LevelData in lm.levels:
		var session := PuzzleSession.new(lvl)
		var state := {"completed": false}
		session.completed.connect(func() -> void: state["completed"] = true)
		for i in range(1, lvl.solution.size()):
			if state["completed"]:
				break
			session.step(lvl.solution[i - 1], lvl.solution[i])
		_check(bool(state["completed"]), "level %d completes via authored solution" % lvl.id)
		_check(session.wrong_count() == 0, "level %d solution draws no stray lines" % lvl.id)
		_check(session.matched_count() == lvl.target_count(), "level %d all edges matched" % lvl.id)
		_check(session.compute_stars() == 3, "level %d solution earns 3 stars" % lvl.id)
	lm.free()


func _test_puzzle_rules() -> void:
	print("[rules] toggling, undo, reset and failure")
	var lvl := LevelData.from_dict({
		"id": 1, "name": "Test", "tier": "easy",
		"grid": {"w": 3, "h": 3}, "start": [0, 0],
		"edges": [
			{"a": [0, 0], "b": [1, 0]},
			{"a": [1, 0], "b": [2, 0]},
		],
		"solution": [[0, 0], [1, 0], [2, 0]],
		"wrong_limit": 1,
	})
	var s := PuzzleSession.new(lvl)
	s.step(Vector2i(0, 0), Vector2i(1, 0))
	_check(s.active.size() == 1, "step adds a line")
	s.step(Vector2i(1, 0), Vector2i(1, 0))
	_check(s.active.size() == 1, "zero-length step ignored")
	s.step(Vector2i(0, 0), Vector2i(2, 0))
	_check(s.active.size() == 1, "non-adjacent step ignored")
	_check(s.undo(), "undo available")
	_check(s.active.size() == 0, "undo removes the line")
	s.step(Vector2i(0, 0), Vector2i(1, 1))
	_check(s.wrong_count() == 1, "stray line detected")
	s.step(Vector2i(0, 0), Vector2i(1, 1))
	_check(s.wrong_count() == 0, "re-toggling erases a stray line")
	var state := {"failed": false}
	s.failed.connect(func() -> void: state["failed"] = true)
	s.step(Vector2i(0, 0), Vector2i(1, 1))
	s.step(Vector2i(1, 1), Vector2i(1, 0))
	_check(bool(state["failed"]), "exceeding stray budget fails the puzzle")
	s.reset()
	_check(s.active.is_empty() and s.wrong_count() == 0, "reset clears the board")
	_check(s.resets == 1, "reset counted for scoring")
	s.step(Vector2i(0, 0), Vector2i(1, 0))
	var hint := s.hint(Vector2i(1, 0))
	_check(not hint.is_empty(), "hint returns an edge")
	_check(s.active.size() == 2, "hint adds a target edge")
	_check(s.completed_once, "hint can complete the puzzle")


func _test_star_rules() -> void:
	print("[rules] star scoring")
	var lvl := LevelData.from_dict({
		"id": 2, "name": "Stars", "tier": "easy",
		"grid": {"w": 2, "h": 2}, "start": [0, 0],
		"edges": [{"a": [0, 0], "b": [1, 0]}],
		"solution": [[0, 0], [1, 0]], "wrong_limit": 2,
	})
	var clean := PuzzleSession.new(lvl)
	clean.step(Vector2i(0, 0), Vector2i(1, 0))
	_check(clean.compute_stars() == 3, "clean solve earns three stars")
	var hinted := PuzzleSession.new(lvl)
	hinted.hint(Vector2i(0, 0))
	_check(hinted.compute_stars() == 2, "hint caps stars at two")
	var messy := PuzzleSession.new(lvl)
	messy.step(Vector2i(0, 0), Vector2i(1, 0))
	messy.reset()
	messy.step(Vector2i(0, 0), Vector2i(1, 0))
	messy.reset()
	messy.step(Vector2i(0, 0), Vector2i(1, 0))
	_check(messy.compute_stars() <= 2, "repeated resets reduce stars")


func _test_save_system() -> void:
	print("[save] persistence, migration and reset")
	var sm: Node = load("res://scripts/managers/save_manager.gd").new()
	sm.save_path = _save_test_path
	sm.load_save()
	_check(FileAccess.file_exists(_save_test_path), "save file created")
	_check(sm.get_stars(1) == 0, "fresh save has no stars")
	_check(sm.highest_unlocked() == 1, "fresh save unlocks level 1")
	sm.record_completion(1, 3, 5, 12.5, 0)
	_check(sm.is_completed(1), "completion recorded")
	_check(sm.get_stars(1) == 3, "stars recorded")
	_check(sm.highest_unlocked() == 2, "next level unlocked")
	_check(sm.total_stars() == 3, "total stars aggregated")
	sm.record_completion(1, 1, 99, 99.0, 1)
	_check(sm.get_stars(1) == 3, "best stars preserved")
	_check(int(sm.get_level_record(1).get("best_moves", 0)) == 5, "best moves preserved")
	_check(int(sm.get_level_record(1).get("hints", -1)) == 0, "best hint count preserved (zero is a valid best)")
	sm.set_setting("music_volume", 0.25)
	var sm2: Node = load("res://scripts/managers/save_manager.gd").new()
	sm2.save_path = _save_test_path
	sm2.load_save()
	_check(is_equal_approx(float(sm2.get_setting("music_volume")), 0.25), "settings persist")
	_check(sm2.is_completed(1) and sm2.get_stars(1) == 3, "progress persists across load")
	sm2.reset_progress()
	_check(sm2.total_stars() == 0 and not sm2.is_completed(1), "reset wipes progress")
	var f := FileAccess.open(_save_test_path, FileAccess.WRITE)
	f.store_string("{not valid json")
	f.close()
	if FileAccess.file_exists(_save_test_path + ".bak"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_save_test_path + ".bak"))
	var sm3: Node = load("res://scripts/managers/save_manager.gd").new()
	sm3.save_path = _save_test_path
	sm3.load_save()
	_check(sm3.total_stars() == 0, "corrupt save recovers with defaults")
	_check(sm3.highest_unlocked() == 1, "corrupt save restores level 1 unlock")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_save_test_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_save_test_path + ".bak"))
	sm.free()
	sm2.free()
	sm3.free()


func _test_theme_and_assets() -> void:
	print("[assets] theme, fonts, icons and audio")
	var theme: Theme = UITheme.get_theme()
	_check(theme != null, "theme builds")
	_check(theme.default_font != null, "theme has a font")
	_check(FileAccess.file_exists("res://assets/fonts/Fredoka.ttf"), "headline font present")
	_check(FileAccess.file_exists("res://assets/fonts/OFL-Fredoka.txt"), "font license included")
	var missing_icons: Array[String] = []
	for icon_name in ["play", "levels", "settings", "sound_on", "sound_off", "music_on", "music_off", "vibration", "home", "back", "next", "pause", "restart", "undo", "hint", "lock", "star", "close", "trophy", "check", "trash", "globe", "quality", "pencil"]:
		if UITheme.icon(icon_name) == null:
			missing_icons.append(icon_name)
	_check(missing_icons.is_empty(), "all icons load (missing: %s)" % str(missing_icons))
	for audio_name in ["music_menu", "music_game", "sfx_click", "sfx_draw", "sfx_connect", "sfx_error", "sfx_success", "sfx_star", "sfx_complete", "sfx_unlock", "sfx_pause", "sfx_fail"]:
		_check(ResourceLoader.exists("res://assets/audio/%s.wav" % audio_name), "audio present: " + audio_name)
	_check(ResourceLoader.exists("res://assets/icons/icon.png"), "launcher icon generated")
	_check(ResourceLoader.exists("res://assets/icons/adaptive_foreground.png"), "adaptive icon generated")
	# The shipped design calls for 3D MSAA 4x; the default (Medium) preset must
	# honour it, otherwise the settings manager silently downgrades the project
	# setting at startup.
	_check(int(SettingsManager.QUALITY_PRESETS[0]["msaa"]) == Viewport.MSAA_DISABLED, "low quality disables MSAA")
	_check(int(SettingsManager.QUALITY_PRESETS[1]["msaa"]) == Viewport.MSAA_4X, "default quality preset uses 4x MSAA")
	_check(int(SettingsManager.QUALITY_PRESETS[2]["msaa"]) == Viewport.MSAA_4X, "high quality uses 4x MSAA")


func _test_scenes_parse() -> void:
	print("[scenes] all screens load and instantiate")
	for path: String in SCREEN_PATHS:
		_check(ResourceLoader.exists(path), "scene exists: " + path)
		var packed: PackedScene = load(path)
		_check(packed != null, "scene loads: " + path)
		if packed != null:
			var node := packed.instantiate()
			_check(node != null, "scene instantiates: " + path)
			if node != null:
				node.free()


const SCREEN_PATHS := [
	"res://scenes/splash/splash.tscn",
	"res://scenes/loading/loading.tscn",
	"res://scenes/menu/main_menu.tscn",
	"res://scenes/level_select/level_select.tscn",
	"res://scenes/level_info/level_info.tscn",
	"res://scenes/gameplay/gameplay.tscn",
	"res://scenes/pause/pause.tscn",
	"res://scenes/victory/victory.tscn",
	"res://scenes/failure/failure.tscn",
	"res://scenes/settings/settings.tscn",
	"res://scenes/how_to_play/how_to_play.tscn",
	"res://scenes/dialogs/confirm_dialog.tscn",
	"res://scenes/components/game_button.tscn",
	"res://scenes/components/level_card.tscn",
	"res://scenes/components/star_row.tscn",
	"res://scenes/components/target_preview.tscn",
	"res://scenes/components/menu_showcase.tscn",
]


func _test_redesign_flows() -> void:
	print("[ui] redesigned screens, routes and modals")
	for key: String in ["splash", "menu", "level_select", "gameplay", "settings", "how_to_play"]:
		_check(SceneManager.SCENES.has(key), "scene route registered: " + key)

	var menu: Control = load("res://scenes/menu/main_menu.tscn").instantiate()
	add_child(menu)
	await get_tree().process_frame
	_check(menu.get_node_or_null("%HowToBtn") != null, "menu exposes how-to-play")
	_check(menu.get_node_or_null("%MusicToggle") != null, "menu exposes music toggle")
	_check(menu.get_node_or_null("%SoundToggle") != null, "menu exposes sound toggle")
	menu.queue_free()
	await get_tree().process_frame

	var confirm: Control = load("res://scenes/dialogs/confirm_dialog.tscn").instantiate()
	add_child(confirm)
	await get_tree().process_frame
	confirm.setup("LEAVE THE PUZZLE?", "Test body", "CONFIRM", "CANCEL")
	var confirmed := {"fired": false}
	confirm.confirmed.connect(func() -> void: confirmed["fired"] = true)
	(confirm.get_node("%ConfirmBtn") as Button).pressed.emit()
	_check(confirmed["fired"], "confirmation dialog emits confirmed")
	await get_tree().process_frame
	if is_instance_valid(confirm):
		confirm.queue_free()
		await get_tree().process_frame

	var pause: Control = load("res://scenes/pause/pause.tscn").instantiate()
	add_child(pause)
	await get_tree().process_frame
	get_tree().paused = false
	(pause.get_node("%HomeBtn") as Button).pressed.emit()
	await get_tree().process_frame
	var pause_confirm: Control = null
	for child: Node in pause.get_children():
		if child.get_node_or_null("%ConfirmBtn") != null:
			pause_confirm = child
	_check(pause_confirm != null, "pause home asks for confirmation")
	var left := {"fired": false}
	pause.menu_requested.connect(func() -> void: left["fired"] = true)
	if pause_confirm != null:
		(pause_confirm.get_node("%ConfirmBtn") as Button).pressed.emit()
	_check(left["fired"], "pause confirmation returns to menu signal")
	pause.queue_free()
	get_tree().paused = false
	await get_tree().process_frame

	var info: Control = load("res://scenes/level_info/level_info.tscn").instantiate()
	add_child(info)
	await get_tree().process_frame
	info.setup(LevelManager.get_level(1))
	var played := {"id": -1}
	info.play_requested.connect(func(level_id: int) -> void: played["id"] = level_id)
	(info.get_node("%PlayBtn") as Button).pressed.emit()
	_check(played["id"] == 1, "level info play emits selected level")
	await get_tree().process_frame
	if is_instance_valid(info):
		info.queue_free()
		await get_tree().process_frame

	var settings: Control = load("res://scenes/settings/settings.tscn").instantiate()
	add_child(settings)
	await get_tree().process_frame
	(settings.get_node("%ResetBtn") as Button).pressed.emit()
	await get_tree().process_frame
	var reset_confirm := false
	for child: Node in settings.get_children():
		if child.get_node_or_null("%ConfirmBtn") != null:
			reset_confirm = true
	_check(reset_confirm, "settings reset asks for confirmation")
	settings.queue_free()
	await get_tree().process_frame


func _test_ui_screens() -> void:
	print("[ui] screens enter the tree without errors")
	for path: String in ["res://scenes/menu/main_menu.tscn", "res://scenes/settings/settings.tscn", "res://scenes/level_select/level_select.tscn"]:
		var packed: PackedScene = load(path)
		if packed == null:
			continue
		var screen: Control = packed.instantiate()
		add_child(screen)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		_check(screen.is_inside_tree(), "screen mounted: " + path)
		_check(screen.get_child_count() > 0, "screen built children: " + path)
		screen.queue_free()
		await get_tree().process_frame

	# Pause overlay pauses the tree and must release it.
	var pause: Control = load("res://scenes/pause/pause.tscn").instantiate()
	add_child(pause)
	await get_tree().process_frame
	_check(get_tree().paused, "pause overlay pauses the tree")
	get_tree().paused = false
	pause.queue_free()
	await get_tree().process_frame
	_check(not get_tree().paused, "tree unpaused after pause overlay")


func _test_back_button_pause() -> void:
	print("[ui] android back defers the pause overlay")
	var saved_level := GameManager.current_level_id
	GameManager.current_level_id = 1
	var gameplay: Node = load("res://scenes/gameplay/gameplay.tscn").instantiate()
	add_child(gameplay)
	await get_tree().process_frame
	await get_tree().process_frame
	# Godot walks live children when it propagates the back notification. If the
	# pause overlay were added synchronously here it would receive the same event
	# and immediately close itself, so it must be deferred by one idle frame.
	gameplay._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	_check(gameplay._overlay == null, "back does not open pause synchronously")
	await get_tree().process_frame
	_check(gameplay._overlay != null, "back opens pause on the next idle frame")
	get_tree().paused = false
	if is_instance_valid(gameplay):
		gameplay.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	GameManager.current_level_id = saved_level


func _test_gameplay_integration() -> void:
	print("[gameplay] full level completion flow with real scene")
	var original_data: Dictionary = SaveManager.data.duplicate(true)
	var original_path: String = SaveManager.save_path
	var integration_path := "user://integration_save_%d.json" % Time.get_ticks_msec()
	SaveManager.save_path = integration_path
	SaveManager.data = SaveManager._default_data()

	GameManager.current_level_id = 1
	var gameplay: Node = load("res://scenes/gameplay/gameplay.tscn").instantiate()
	add_child(gameplay)
	await get_tree().process_frame
	await get_tree().process_frame
	var board: DrawingBoard = gameplay.get_node_or_null("Board")
	_check(board != null, "gameplay board exists")
	if board != null:
		_check(board.session != null, "puzzle session created")
		_check(board.level != null and board.level.id == 1, "level 1 loaded into board")
		_check(board.camera != null, "board camera wired")
		var state := {"completed": false}
		board.session.completed.connect(func() -> void: state["completed"] = true)
		for i in range(1, board.level.solution.size()):
			board.session.step(board.level.solution[i - 1], board.level.solution[i])
		_check(bool(state["completed"]), "completing level 1 emits completion")
		await get_tree().create_timer(1.25).timeout
		var victory: Node = gameplay.get_node_or_null("HUD/Victory")
		_check(victory != null, "victory overlay appears")
		_check(SaveManager.is_completed(1), "progress saved after victory")
		await get_tree().create_timer(1.0).timeout
	gameplay.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	SaveManager.data = original_data
	SaveManager.save_path = original_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(integration_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(integration_path + ".bak"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(integration_path + ".tmp"))
