extends Node
## Screen routing with a global fade/spinner transition layer, plus a
## platform-aware back action used by every screen.

const SCENES := {
	"splash": "res://scenes/splash/splash.tscn",
	"menu": "res://scenes/menu/main_menu.tscn",
	"level_select": "res://scenes/level_select/level_select.tscn",
	"gameplay": "res://scenes/gameplay/gameplay.tscn",
	"settings": "res://scenes/settings/settings.tscn",
	"how_to_play": "res://scenes/how_to_play/how_to_play.tscn",
}

const LOADING_SCENE := preload("res://scenes/loading/loading.tscn")

signal scene_changed(key: String)

var _layer: CanvasLayer
var _fade: ColorRect
var _spinner: Control
var _busy: bool = false
var _loading: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlay()


func _build_overlay() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 128
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = UITheme.BG_DEEP
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	_fade.visible = false
	_layer.add_child(_fade)
	_spinner = preload("res://scripts/ui/spinner.gd").new()
	_spinner.set_anchors_preset(Control.PRESET_CENTER)
	_spinner.custom_minimum_size = Vector2(64, 64)
	_spinner.size = Vector2(64, 64)
	_spinner.position = Vector2(-32, -32)
	_spinner.visible = false
	_fade.add_child(_spinner)


func goto(key: String) -> void:
	if _busy:
		return
	if not SCENES.has(key):
		push_error("SceneManager: unknown screen '%s'" % key)
		return
	_transition(SCENES[key], key)


func goto_level_select() -> void:
	goto("level_select")


func goto_menu() -> void:
	goto("menu")


func retry_current_level() -> void:
	goto("gameplay")


func _transition(path: String, key: String) -> void:
	_busy = true
	get_tree().paused = false
	_fade.visible = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	_fade.modulate.a = 0.0
	_spinner.visible = false
	var fade_in := create_tween()
	fade_in.tween_property(_fade, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE)
	await fade_in.finished
	_spinner.visible = true
	_loading = LOADING_SCENE.instantiate()
	_layer.add_child(_loading)
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: failed to load %s (%s)" % [path, err])
	await get_tree().process_frame
	await get_tree().process_frame
	_spinner.visible = false
	await get_tree().create_timer(0.32).timeout
	if _loading != null and is_instance_valid(_loading):
		var out := create_tween()
		out.tween_property(_loading, "modulate:a", 0.0, 0.16)
		await out.finished
		_loading.queue_free()
		_loading = null
	GameManager.current_screen = key
	scene_changed.emit(key)
	var fade_out := create_tween()
	fade_out.tween_property(_fade, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_SINE)
	await fade_out.finished
	_fade.visible = false
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func is_transitioning() -> bool:
	return _busy
