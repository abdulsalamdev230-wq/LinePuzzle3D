extends Control
## Reusable cream confirmation sheet. Caller supplies copy and receives one of
## the two signals; the dialog frees itself.

signal confirmed
signal cancelled

@onready var panel: PanelContainer = %Panel
@onready var title_label: Label = %Title
@onready var body_label: Label = %Body
@onready var cancel_btn: GameButton = %CancelBtn
@onready var confirm_btn: GameButton = %ConfirmBtn

var _closed: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UITheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	cancel_btn.pressed.connect(_cancel)
	confirm_btn.pressed.connect(_confirm)
	_animate_in()


func setup(p_title: String, p_body: String, confirm_text: String = "CONFIRM", cancel_text: String = "CANCEL", danger: bool = false) -> void:
	if title_label == null:
		return
	title_label.text = p_title
	body_label.text = p_body
	confirm_btn.text = confirm_text
	cancel_btn.text = cancel_text
	confirm_btn.variant = "danger" if danger else "primary"
	confirm_btn._apply_variant()


func _confirm() -> void:
	if _closed:
		return
	_closed = true
	confirmed.emit()
	_close()


func _cancel() -> void:
	if _closed:
		return
	_closed = true
	cancelled.emit()
	_close()


func _close() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.13)
	await tween.finished
	queue_free()


func _animate_in() -> void:
	modulate.a = 0.0
	panel.scale = Vector2.ONE * 0.9
	panel.pivot_offset = panel.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.16)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.34) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_cancel()
