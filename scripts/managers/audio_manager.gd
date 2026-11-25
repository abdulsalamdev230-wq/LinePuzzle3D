extends Node
## Centralized audio: crossfading music and a pooled SFX mixer. All shipped
## sounds are original synthesized recordings (see tools/make_audio.ts).

const MUSIC := {
	"menu": "res://assets/audio/music_menu.wav",
	"game": "res://assets/audio/music_game.wav",
}

const SFX := {
	"click": "res://assets/audio/sfx_click.wav",
	"draw": "res://assets/audio/sfx_draw.wav",
	"connect": "res://assets/audio/sfx_connect.wav",
	"error": "res://assets/audio/sfx_error.wav",
	"success": "res://assets/audio/sfx_success.wav",
	"star": "res://assets/audio/sfx_star.wav",
	"complete": "res://assets/audio/sfx_complete.wav",
	"unlock": "res://assets/audio/sfx_unlock.wav",
	"pause": "res://assets/audio/sfx_pause.wav",
	"fail": "res://assets/audio/sfx_fail.wav",
}

const SFX_POOL_SIZE := 8

var _music_players: Array[AudioStreamPlayer] = []
var _active_music: int = 0
var _current_track: String = ""
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index: int = 0
var _last_play_ms: Dictionary = {}
var _music_tween: Tween
var _streams: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(2):
		var player := AudioStreamPlayer.new()
		player.bus = "Music"
		player.volume_db = -60.0
		add_child(player)
		_music_players.append(player)
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)
	SettingsManager.changed.connect(_on_settings_changed)
	SettingsManager.apply_all.call_deferred()


func _on_settings_changed(_key: String, _value: Variant) -> void:
	SettingsManager.apply_all()
	if _current_track != "" and not SettingsManager.music_enabled():
		_stop_music_players()


# ----------------------------------------------------------------- music
func play_music(track: String) -> void:
	if not MUSIC.has(track):
		return
	if _current_track == track and _music_players[_active_music].playing:
		return
	_current_track = track
	var stream := _get_stream(MUSIC[track], true)
	var next_index := 1 - _active_music
	var next_player := _music_players[next_index]
	next_player.stream = stream
	next_player.volume_db = -55.0
	if SettingsManager.music_enabled():
		next_player.play()
	var old_player := _music_players[_active_music]
	_active_music = next_index
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	if SettingsManager.music_enabled():
		_music_tween.tween_property(next_player, "volume_db", -7.0, 1.1) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_music_tween.tween_property(old_player, "volume_db", -50.0, 0.9) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_music_tween.chain().tween_callback(old_player.stop)


func stop_music(fade: float = 0.6) -> void:
	_current_track = ""
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.set_parallel(true)
	for player: AudioStreamPlayer in _music_players:
		_music_tween.tween_property(player, "volume_db", -50.0, fade)
	_music_tween.chain().tween_callback(_stop_music_players)


func _stop_music_players() -> void:
	for player: AudioStreamPlayer in _music_players:
		player.stop()


# ----------------------------------------------------------------- sfx
func play_sfx(sfx_name: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> void:
	if not SFX.has(sfx_name) or not SettingsManager.sfx_enabled():
		return
	var now := Time.get_ticks_msec()
	if _last_play_ms.has(sfx_name) and now - int(_last_play_ms[sfx_name]) < 32:
		return
	_last_play_ms[sfx_name] = now
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = _get_stream(SFX[sfx_name])
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch_scale, 0.5, 2.0)
	player.play()


func _get_stream(path: String, loop: bool = false) -> AudioStream:
	if _streams.has(path):
		return _streams[path]
	var stream: AudioStream = load(path)
	# Only music loops. One-shot SFX must never loop (the pool would keep
	# retriggering a finished sample forever).
	if loop and stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var frames := int(round(wav.get_length() * wav.mix_rate))
		wav.loop_end = frames
	_streams[path] = stream
	return stream
