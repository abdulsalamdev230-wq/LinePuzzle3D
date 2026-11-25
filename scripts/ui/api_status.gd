extends Control
## Reusable loading indicator + error banner for any API call.
##
## Drop it into a screen, connect `retry_requested`, then:
##   status.show_loading("Asking the AI for a hint…")
##   var reply = await service.chat(messages)
##   if reply.ok: status.hide_status() else: status.show_error(reply.error)
##
## It only draws over the screen while a request is in flight or a failure is
## shown, so it changes nothing when the API is not used.

signal retry_requested

const Spinner := preload("res://scripts/ui/spinner.gd")

var _panel: PanelContainer
var _spinner: Control
var _label: Label
var _retry: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()


func _build() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(300, 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.14, 0.94)
	style.set_corner_radius_all(22)
	style.set_content_margin_all(18)
	style.content_margin_left = 22
	style.content_margin_right = 22
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_panel.add_child(box)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)

	_spinner = Spinner.new()
	_spinner.custom_minimum_size = Vector2(22, 22)
	row.add_child(_spinner)

	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.96))
	_label.add_theme_font_override("font", UITheme.body_font(600))
	_label.add_theme_font_size_override("font_size", 17)
	box.add_child(_label)

	_retry = Button.new()
	_retry.text = "Try again"
	_retry.visible = false
	_retry.add_theme_font_override("font", UITheme.body_font(700))
	_retry.add_theme_font_size_override("font_size", 17)
	_retry.pressed.connect(func() -> void: retry_requested.emit())
	box.add_child(_retry)


func show_loading(message: String = "Loading…") -> void:
	if _label == null:
		return
	visible = true
	_spinner.visible = true
	_retry.visible = false
	_label.text = message


func show_error(error, fallback_message: String = "") -> void:
	if _label == null:
		return
	visible = true
	_spinner.visible = false
	if error != null:
		_label.text = error.user_message()
		_retry.visible = error.is_retryable()
	else:
		_label.text = fallback_message if not fallback_message.is_empty() else "Something went wrong."
		_retry.visible = false


func hide_status() -> void:
	visible = false
	if _label != null:
		_label.text = ""
		_retry.visible = false


func is_busy() -> bool:
	return visible and _spinner != null and _spinner.visible
