extends RefCounted
## Normalised API failure. One object for every transport, auth, quota and
## server error, so the UI can show a specific message instead of a raw dump.

var code: String
var status: int
var detail: String


func _init(p_code: String = "unknown", p_detail: String = "", p_status: int = 0) -> void:
	code = p_code
	detail = p_detail
	status = p_status


func is_retryable() -> bool:
	return code in ["network_error", "server_error", "rate_limited", "timeout"]


func needs_setup() -> bool:
	return code == "missing_key"


func user_message() -> String:
	match code:
		"missing_key":
			return "No API key found. Add FREEBUFF_API_KEY to your local .env file, then try again."
		"invalid_key":
			return "The API key was rejected. Create or check your key at Freebuff → Account → Developer API."
		"forbidden":
			return "This key is not allowed to use the requested model."
		"insufficient_credits":
			return "The API key has no remaining balance. Top up the account and try again."
		"rate_limited":
			return "Too many requests right now. Please wait a moment and try again."
		"network_error":
			return "Can't reach the API. Check the internet connection and try again."
		"timeout":
			return "The request timed out. Please try again."
		"server_error":
			return "The API service is having trouble. Please try again shortly."
		"bad_response":
			return "The API returned an unexpected response."
		"cancelled":
			return "Request cancelled."
		_:
			return detail if not detail.is_empty() else "Something went wrong. Please try again."


func to_dictionary() -> Dictionary:
	return {"code": code, "status": status, "detail": detail, "message": user_message()}
