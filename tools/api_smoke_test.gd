extends Node
## Headless connection check for the Freebuff integration.
##
##   godot --headless --path . res://tools/api_smoke_test.tscn
##
## Exit code 0 = API reachable AND a chat completion succeeded.
## Exit code 1 = something failed; the reason is printed with its error code.
## The key is never printed, only whether it was found.

const FreebuffService := preload("res://scripts/net/freebuff_service.gd")


func _ready() -> void:
	var service := FreebuffService.new()
	add_child(service)

	print("--- Freebuff integration check ---")
	print("base_url      : ", service.base_url())
	print("default model : ", service.default_model())
	print("key configured: ", service.has_api_key())
	print("")

	var models: Dictionary = await service.list_models()
	if not bool(models.get("ok", false)):
		print("FAIL models: ", models.get("error").to_dictionary())
		_finish(1)
		return
	print("PASS models: %d available" % (models.get("models") as PackedStringArray).size())
	print("            ", ", ".join((models.get("models") as PackedStringArray).slice(0, 6)))
	print("")

	if not service.has_api_key():
		print("SKIP chat: no key configured, add FREEBUFF_API_KEY to .env")
		_finish(1)
		return

	service.request_started.connect(func(path: String) -> void: print("-> POST ", path))
	service.request_failed.connect(func(error) -> void: print("   error: ", error.to_dictionary()))

	var started := Time.get_ticks_msec()
	var reply: Dictionary = await service.chat(
		[{"role": "user", "content": "Reply with exactly: FREEBUFF_OK"}],
		{"max_tokens": 32}
	)
	var elapsed := Time.get_ticks_msec() - started

	if not bool(reply.get("ok", false)):
		print("FAIL chat: ", reply.get("error").to_dictionary())
		_finish(1)
		return

	print("PASS chat in %d ms" % elapsed)
	print("     status: ", reply.get("status"))
	print("     reply : ", reply.get("text").strip_edges())
	_finish(0)


func _finish(code: int) -> void:
	print("--- done (exit %d) ---" % code)
	get_tree().quit(code)
