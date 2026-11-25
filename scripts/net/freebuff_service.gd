extends Node
## Reusable Freebuff API service — the single place the game talks to the API.
##
## Official contract (https://freebuff.com/api/v1/paid, OpenAI compatible):
##   GET  /models            -> {"object":"list","data":[{"id":"deepseek-v4-flash", ...}]}
##   POST /chat/completions  -> {"choices":[{"message":{"content":"..."}}]}
##   header: Authorization: Bearer <key>
##
## Security model
##   * The key is never written in this file, any other script, a scene, a save
##     file or a log line. It is read from FREEBUFF_API_KEY (OS environment
##     first, then the git-ignored, export-excluded .env).
##   * The key is never printed. Only its presence is reported.
##   * Without a key the service fails fast with `missing_key`, so a shipped
##     build (which has no .env) degrades to a setup message instead of a crash.

signal request_started(path: String)
signal request_finished(result: Dictionary)
signal request_failed(error)

const ApiError := preload("res://scripts/net/api_error.gd")
const EnvFile := preload("res://scripts/net/env_file.gd")

const DEFAULT_BASE_URL := "https://freebuff.com/api/v1/paid"
const DEFAULT_MODEL := "deepseek-v4-flash"
const DEFAULT_MAX_TOKENS := 512
const REQUEST_TIMEOUT := 30.0

var _base_url: String = DEFAULT_BASE_URL
var _model: String = DEFAULT_MODEL
var _api_key: String = ""
var _max_retries: int = 1


func _init() -> void:
	reload_config()


func reload_config() -> void:
	_api_key = EnvFile.get_value("FREEBUFF_API_KEY").strip_edges()
	_base_url = EnvFile.get_value("FREEBUFF_API_BASE_URL", DEFAULT_BASE_URL).strip_edges().trim_suffix("/")
	_model = EnvFile.get_value("FREEBUFF_MODEL", DEFAULT_MODEL).strip_edges()
	_max_retries = maxi(0, int(EnvFile.get_value("FREEBUFF_MAX_RETRIES", "1")))


func has_api_key() -> bool:
	return not _api_key.is_empty()


func base_url() -> String:
	return _base_url


func default_model() -> String:
	return _model


## Non-streaming chat completion.
## Returns {ok:true, text:String, data:Dictionary, status:int}
##      or {ok:false, error:ApiError}.
func chat(messages: Array, options: Dictionary = {}) -> Dictionary:
	if not has_api_key():
		return _fail("missing_key", "FREEBUFF_API_KEY is not configured")
	if messages.is_empty():
		return _fail("bad_response", "No messages were supplied")

	var payload := {
		"model": str(options.get("model", _model)),
		"messages": messages,
		"max_tokens": int(options.get("max_tokens", DEFAULT_MAX_TOKENS)),
		"stream": false,
	}
	if options.has("temperature"):
		payload["temperature"] = float(options["temperature"])

	var response: Dictionary = await _send_with_retry(HTTPClient.METHOD_POST, "/chat/completions", payload)
	if not bool(response.get("ok", false)):
		return response

	var text := extract_text(response.get("data"))
	if text.is_empty():
		return _fail("bad_response", "The API returned no message content")

	var result := {
		"ok": true,
		"text": text,
		"data": response.get("data"),
		"status": int(response.get("status", 200)),
	}
	request_finished.emit(result)
	return result


## Lightweight connectivity check. The model list is public, so this verifies
## reachability and the base URL; `chat()` is what proves the key.
func list_models() -> Dictionary:
	var response: Dictionary = await _send_with_retry(HTTPClient.METHOD_GET, "/models", {})
	if not bool(response.get("ok", false)):
		return response

	var ids := PackedStringArray()
	var data = response.get("data")
	if data is Dictionary and data.get("data") is Array:
		for item in data["data"]:
			if item is Dictionary and item.has("id"):
				ids.append(str(item["id"]))

	var result := {"ok": true, "models": ids, "status": int(response.get("status", 200))}
	request_finished.emit(result)
	return result


## Pulls the assistant text out of an OpenAI-compatible response.
static func extract_text(data) -> String:
	if not (data is Dictionary):
		return ""
	var choices = data.get("choices")
	if not (choices is Array) or (choices as Array).is_empty():
		return ""
	var choice = choices[0]
	if not (choice is Dictionary):
		return ""
	var message = choice.get("message")
	if message is Dictionary:
		var content = message.get("content")
		if content is String:
			return content
		if content is Array:
			var parts := PackedStringArray()
			for part in content:
				if part is Dictionary and part.has("text"):
					parts.append(str(part["text"]))
			return "".join(parts)
	if choice.has("text"):
		return str(choice["text"])
	return ""


func _send_with_retry(method: HTTPClient.Method, path: String, payload: Dictionary) -> Dictionary:
	request_started.emit(path)
	var attempt := 0
	while true:
		var response: Dictionary = await _send(method, path, payload)
		if bool(response.get("ok", false)):
			return response
		var error = response.get("error")
		var can_retry: bool = error != null and error.is_retryable() and attempt < _max_retries
		if not can_retry:
			request_failed.emit(error)
			return response
		attempt += 1
		print("[Freebuff] retrying after %s (attempt %d/%d)" % [error.code, attempt, _max_retries])
		await get_tree().create_timer(float(attempt)).timeout
	return {"ok": false, "error": ApiError.new("unknown", "Request loop ended unexpectedly")}


func _send(method: HTTPClient.Method, path: String, payload: Dictionary) -> Dictionary:
	if not is_inside_tree():
		return {"ok": false, "error": ApiError.new("network_error", "Service must be added to the scene tree first")}

	var http := HTTPRequest.new()
	http.timeout = REQUEST_TIMEOUT
	http.accept_gzip = true
	http.use_threads = false
	add_child(http)

	var headers := PackedStringArray(["Accept: application/json"])
	if not _api_key.is_empty():
		headers.append("Authorization: Bearer " + _api_key)

	var body := ""
	if method == HTTPClient.METHOD_POST:
		headers.append("Content-Type: application/json")
		body = JSON.stringify(payload)

	var start_error := http.request(_base_url + path, headers, method, body)
	if start_error != OK:
		http.queue_free()
		return {"ok": false, "error": ApiError.new("network_error", "Request could not start (%d)" % start_error)}

	var completed: Array = await http.request_completed
	http.queue_free()

	var transport_code := int(completed[0])
	var status := int(completed[1])
	var raw := (completed[3] as PackedByteArray).get_string_from_utf8()

	if transport_code != HTTPRequest.RESULT_SUCCESS:
		var kind := "network_error"
		if transport_code == HTTPRequest.RESULT_TIMEOUT:
			kind = "timeout"
		return {"ok": false, "error": ApiError.new(kind, "Transport failure (%d)" % transport_code)}

	var parsed = null
	if not raw.is_empty():
		parsed = JSON.parse_string(raw)

	if status >= 200 and status < 300:
		return {"ok": true, "status": status, "data": parsed}

	return {"ok": false, "status": status, "error": _classify(status, parsed)}


func _classify(status: int, parsed) -> ApiError:
	var api_message := ""
	if parsed is Dictionary:
		var api_error = parsed.get("error")
		if api_error is Dictionary:
			api_message = str(api_error.get("message", ""))
		elif api_error is String:
			api_message = api_error
		elif parsed.get("message") is String:
			api_message = str(parsed["message"])

	var lower := api_message.to_lower()
	var code := "api_error"
	if status == 401:
		code = "invalid_key"
	elif status == 403:
		code = "forbidden"
	elif status == 402:
		code = "insufficient_credits"
	elif status == 408:
		code = "timeout"
	elif status == 429:
		code = "rate_limited"
	elif status >= 500:
		code = "server_error"
	elif status == 400 and ("credit" in lower or "balance" in lower or "quota" in lower):
		code = "insufficient_credits"

	var detail := api_message if not api_message.is_empty() else "HTTP %d" % status
	return ApiError.new(code, detail, status)


func _fail(code: String, detail: String) -> Dictionary:
	var error := ApiError.new(code, detail)
	request_failed.emit(error)
	return {"ok": false, "error": error}
