extends Control
## Transition loading screen: paper background, bobbing pencil and a progress
## bar. SceneManager instantiates it for every screen change and frees it when
## the next scene is ready.

@onready var pencil: TextureRect = %Pencil
@onready var bar: ProgressBar = %Bar
@onready var label: Label = %Label

var _time: float = 0.0
var _progress: float = 0.0


func _ready() -> void:
	theme = UITheme.get_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	pencil.pivot_offset = pencil.size * 0.5


func _process(delta: float) -> void:
	_time += delta
	_progress = minf(1.0, _progress + delta * 1.8)
	bar.value = _progress
	pencil.rotation = sin(_time * 2.2) * 0.12
	pencil.position.y = sin(_time * 2.6) * 3.0
	label.text = "LOADING THE NEXT PUZZLE" + ".".repeat(int(_time * 3.0) % 4)


func set_progress(value: float) -> void:
	_progress = clampf(value, 0.0, 1.0)
	if bar != null:
		bar.value = _progress
