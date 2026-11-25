extends SceneTree
## Generates all launcher icon sizes from assets/icons/source_icon.jpg.
## Run: godot --headless --path . --script res://tools/make_icons.gd

const SRC := "res://assets/icons/source_icon.jpg"
const ICON_DIR := "res://assets/icons"


func _init() -> void:
	var source := Image.load_from_file(ProjectSettings.globalize_path(SRC))
	if source == null:
		printerr("Missing source icon: ", SRC)
		quit(1)
		return
	if source.is_empty():
		printerr("Source icon failed to load")
		quit(1)
		return
	source.convert(Image.FORMAT_RGBA8)
	_make_variant(source, "icon.png", 512, false, 0.0)
	_make_variant(source, "icon_192.png", 192, false, 0.0)
	_make_variant(source, "icon_432.png", 432, false, 0.0)
	# Adaptive foreground: artwork inset with transparent padding (safe zone).
	_make_adaptive_foreground(source, 432)
	_make_adaptive_background(432)
	print("Icons generated: legacy + adaptive foreground/background")
	quit(0)


func _make_variant(source: Image, file_name: String, size: int, transparent: bool, pad_ratio: float) -> void:
	var img := source.duplicate() as Image
	img.resize(size, size, Image.INTERPOLATE_LANCZOS)
	img.save_png("%s/%s" % [ICON_DIR, file_name])


func _make_adaptive_foreground(source: Image, size: int) -> void:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var art_size := int(size * 0.62)
	var art := source.duplicate() as Image
	art.resize(art_size, art_size, Image.INTERPOLATE_LANCZOS)
	# Round the artwork corners slightly for the adaptive mask.
	_round_corners(art, int(art_size * 0.22))
	var offset := int((size - art_size) * 0.5)
	img.blit_rect(art, Rect2i(0, 0, art_size, art_size), Vector2i(offset, offset))
	img.save_png("%s/adaptive_foreground.png" % ICON_DIR)


func _make_adaptive_background(size: int) -> void:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var top := Color("0d0a2c")
	var bottom := Color("2b1c6b")
	for y in size:
		var t := float(y) / float(size - 1)
		var row := top.lerp(bottom, t)
		for x in size:
			var dx := (float(x) / size) - 0.5
			var dy := (float(y) / size) - 0.5
			var glow := clampf(1.0 - sqrt(dx * dx + dy * dy) * 2.2, 0.0, 1.0)
			var c := row.lerp(Color("7c4dff"), glow * 0.35)
			img.set_pixel(x, y, c)
	img.save_png("%s/adaptive_background.png" % ICON_DIR)


func _round_corners(img: Image, radius: int) -> void:
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			var cx := clampi(x, radius, w - 1 - radius)
			var cy := clampi(y, radius, h - 1 - radius)
			var dx := x - cx
			var dy := y - cy
			if dx * dx + dy * dy > radius * radius:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
