extends RefCounted
## Minimal, dependency-free dotenv reader.
##
## Lookup order for every value:
##   1. real OS environment variable  (CI / shell exports win)
##   2. res://.env
##   3. res://.env.local
##   4. caller supplied default
##
## Exported builds never contain these files (they are excluded in every export
## preset and hidden files are skipped), so a shipped game has no key at all.

const ENV_FILES := ["res://.env", "res://.env.local"]


static func load_values() -> Dictionary:
	var values := {}
	for path in ENV_FILES:
		values.merge(parse_file(path), true)
	return values


static func parse_file(path: String) -> Dictionary:
	if OS.has_feature("template"):
		return {}
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	return parse(text)


static func parse(text: String) -> Dictionary:
	var out := {}
	for raw_line in text.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("export "):
			line = line.substr(7).strip_edges()
		var separator := line.find("=")
		if separator <= 0:
			continue
		var key := line.substr(0, separator).strip_edges()
		var value := line.substr(separator + 1).strip_edges()
		var quoted_double := value.length() >= 2 and value.begins_with("\"") and value.ends_with("\"")
		var quoted_single := value.length() >= 2 and value.begins_with("'") and value.ends_with("'")
		if quoted_double or quoted_single:
			value = value.substr(1, value.length() - 2)
		out[key] = value
	return out


static func get_value(key: String, default_value: String = "") -> String:
	var from_env := OS.get_environment(key)
	if not from_env.is_empty():
		return from_env
	var values := load_values()
	if values.has(key):
		return str(values[key])
	return default_value
