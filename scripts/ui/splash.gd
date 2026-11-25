extends Control
## Splash screen: animated logo, 3D puzzle object and a real warm-up load of the
## next scenes before handing off to the main menu.

@onready var logo_group: Control = %LogoGroup
@onready var progress: ProgressBar = %LoadingBar
@onready var loading_label: Label = %LoadingLabel

var _leaving: bool = false


func _ready() -> void:
	theme = UITheme.get_theme()
	AudioManager.play_music("menu")
	ResourceLoader.load_threaded_request("res://scenes/menu/main_menu.tscn")
	ResourceLoader.load_threaded_request("res://scenes/gameplay/gameplay.tscn")
	_animate_in()
	_run_loading()


func _animate_in() -> void:
	logo_group.modulate.a = 0.0
	logo_group.scale = Vector2.ONE * 0.82
	logo_group.pivot_offset = logo_group.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(logo_group, "modulate:a", 1.0, 0.5).set_delay(0.1)
	tween.tween_property(logo_group, "scale", Vector2.ONE, 0.7) \
		.set_delay(0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _run_loading() -> void:
	var warm := create_tween()
	warm.tween_property(progress, "value", 0.82, 1.1).set_trans(Tween.TRANS_SINE)
	var dots := 0
	while not _leaving and progress.value < 0.819:
		await get_tree().create_timer(0.3).timeout
		dots = (dots + 1) % 4
		loading_label.text = "WARMING UP" + ".".repeat(dots)
	await _wait_for_preloads()
	if _leaving:
		return
	var finish := create_tween()
	finish.tween_property(progress, "value", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
	await finish.finished
	_leave()


func _wait_for_preloads() -> void:
	loading_label.text = "BUILDING PUZZLES"
	var paths := ["res://scenes/menu/main_menu.tscn", "res://scenes/gameplay/gameplay.tscn"]
	var guard := 0
	while guard < 1200:
		var all_done := true
		for path: String in paths:
			var status := ResourceLoader.load_threaded_get_status(path)
			if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				all_done = false
				break
			if status == ResourceLoader.THREAD_LOAD_FAILED:
				push_warning("Splash: could not preload %s" % path)
		if all_done:
			break
		guard += 1
		await get_tree().process_frame
	for path: String in paths:
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(path)


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	loading_label.text = "READY"
	await get_tree().create_timer(0.25).timeout
	SceneManager.goto("menu")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
