extends Control
## How to play: three illustrated paper cards, then back to the menu.

@onready var content: MarginContainer = $Margin


func _ready() -> void:
	theme = UITheme.get_theme()
	UITheme.apply_safe_area(%Header, 16)
	AudioManager.play_music("menu")
	%BackBtn.pressed.connect(_go_back)
	%GotItBtn.pressed.connect(_go_back)
	content.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(content, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)


func _go_back() -> void:
	SceneManager.goto("menu")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()
