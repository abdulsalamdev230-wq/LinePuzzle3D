extends SceneTree

func _init() -> void:
	var files := ["img1.png", "img2.png", "img3.png", "img4.png"]
	for f: String in files:
		var path: String = "D:/Godot/refrence/" + f
		var img := Image.new()
		var err := img.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))
		if err != OK:
			print("FAILED ", path, " err=", err)
			continue
		print("== ", f, " ", img.get_width(), "x", img.get_height())
		var w := img.get_width()
		var h := img.get_height()
		# sample a coarse grid, print unique-ish colors
		var seen := {}
		for gy in 8:
			var line := ""
			for gx in 8:
				var x := int((gx + 0.5) * w / 8.0)
				var y := int((gy + 0.5) * h / 8.0)
				var c := img.get_pixel(x, y)
				var hex := "#%02X%02X%02X" % [int(c.r * 255), int(c.g * 255), int(c.b * 255)]
				line += hex + " "
			print(line)
	quit()
