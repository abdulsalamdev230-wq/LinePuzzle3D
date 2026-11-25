extends Control
## Level selection: tier sections, locked/completed cards, current-level focus.

const CARD_SCENE := preload("res://scenes/components/level_card.tscn")
const INFO_SCENE := preload("res://scenes/level_info/level_info.tscn")

@onready var scroll: ScrollContainer = %Scroll
@onready var list: VBoxContainer = %List
@onready var stars_label: Label = %StarsLabel
@onready var progress_label: Label = %ProgressLabel
@onready var progress: ProgressBar = %LevelProgress

var _current_card: Control
var _info: Control


func _ready() -> void:
	theme = UITheme.get_theme()
	UITheme.apply_safe_area(%Header, 18)
	UITheme.apply_safe_area(%FooterMargin, 18)
	AudioManager.play_music("menu")
	%BackBtn.pressed.connect(_go_back)
	_build_sections()
	_update_summary()
	await get_tree().process_frame
	await get_tree().process_frame
	if _current_card != null:
		scroll.ensure_control_visible(_current_card)


func _build_sections() -> void:
	var current_id := GameManager.continue_level_id()
	var card_index := 0
	for tier: String in LevelData.TIER_ORDER:
		var tier_levels: Array[LevelData] = []
		for lvl: LevelData in LevelManager.levels:
			if lvl.tier == tier:
				tier_levels.append(lvl)
		if tier_levels.is_empty():
			continue
		var prog := LevelManager.tier_progress(tier)
		var accent := LevelData.tier_color(tier)

		var header_panel := PanelContainer.new()
		header_panel.add_theme_stylebox_override("panel", UITheme.style_box(UITheme.CREAM_LIGHT, 20, UITheme.INK, 3, 0, UITheme.ORANGE, 16, 7, 4.0))
		var header := HBoxContainer.new()
		header.add_theme_constant_override("separation", 10)
		header_panel.add_child(header)
		var dot := PanelContainer.new()
		dot.custom_minimum_size = Vector2(10, 10)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.add_theme_stylebox_override("panel", UITheme.style_box(accent, 6, Color(0, 0, 0, 0), 0, 4, Color(accent.r, accent.g, accent.b, 0.35), 0, 0))
		header.add_child(dot)
		var name_label := Label.new()
		name_label.text = LevelData.tier_label(tier).to_upper()
		name_label.theme_type_variation = &"H3Label"
		name_label.add_theme_color_override("font_color", UITheme.INK)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(name_label)
		var count_label := Label.new()
		count_label.text = "%d / %d" % [prog.x, prog.y]
		count_label.theme_type_variation = &"CaptionLabel"
		count_label.add_theme_color_override("font_color", UITheme.INK_SOFT)
		header.add_child(count_label)
		list.add_child(header_panel)

		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(grid)

		for lvl: LevelData in tier_levels:
			var card: LevelCard = CARD_SCENE.instantiate()
			card.level_id = lvl.id
			grid.add_child(card)
			var unlocked := LevelManager.is_unlocked(lvl.id)
			var is_current := lvl.id == current_id
			card.configure(lvl, unlocked, is_current)
			card.pressed.connect(_on_card_pressed.bind(lvl.id))
			if unlocked:
				card.play_reveal(minf(card_index * 0.025, 0.5))
			if is_current:
				_current_card = card
			card_index += 1

		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(0, 6)
		list.add_child(spacer)


func _update_summary() -> void:
	var stars := SaveManager.total_stars()
	var total := LevelManager.total_levels()
	var done := SaveManager.completed_count()
	stars_label.text = "%d STARS" % stars
	progress.max_value = maxf(1.0, float(total))
	progress.value = float(done)
	progress_label.text = "%d OF %d SOLVED" % [done, total]


func _on_card_pressed(level_id: int) -> void:
	if not LevelManager.is_unlocked(level_id):
		AudioManager.play_sfx("error", -8.0)
		return
	_open_info(level_id)


func _open_info(level_id: int) -> void:
	if _info != null and is_instance_valid(_info):
		return
	var level := LevelManager.get_level(level_id)
	if level == null:
		return
	_info = INFO_SCENE.instantiate()
	add_child(_info)
	_info.setup(level)
	_info.play_requested.connect(_start_level)
	_info.tree_exited.connect(func() -> void: _info = null)


func _start_level(level_id: int) -> void:
	GameManager.start_level(level_id)
	SceneManager.goto("gameplay")


func _go_back() -> void:
	SceneManager.goto("menu")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# The level-info sheet owns back while it is open; closing it is enough.
		if _info != null and is_instance_valid(_info):
			return
		_go_back()
