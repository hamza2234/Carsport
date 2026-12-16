extends Node
## Audio: Arabic voice-over, music, engine loop and SFX pool with user volume control.

const VOICE_DIR := "res://assets/audio/voice/"
const SFX_DIR := "res://assets/audio/sfx/"

var _music: AudioStreamPlayer
var _engine: AudioStreamPlayer
var _voice: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_next := 0
var _stream_cache: Dictionary = {}

var _engine_wanted := false


func _ready() -> void:
	_music = _make_player("Music")
	_engine = _make_player("Engine")
	_voice = _make_player("Voice")
	for i in 6:
		_sfx_pool.append(_make_player("SFX"))
	var music_stream := _load_stream(SFX_DIR + "music_loop.wav")
	if music_stream is AudioStreamWAV:
		var wav: AudioStreamWAV = music_stream.duplicate()
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = wav.data.size() / 2
		music_stream = wav
	_music.stream = music_stream
	var engine_stream := _load_stream(SFX_DIR + "engine_loop.wav")
	if engine_stream is AudioStreamWAV:
		var ew: AudioStreamWAV = engine_stream.duplicate()
		ew.loop_mode = AudioStreamWAV.LOOP_FORWARD
		ew.loop_end = ew.data.size() / 2
		engine_stream = ew
	_engine.stream = engine_stream
	apply_volumes()


func _make_player(name_hint: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = name_hint
	p.bus = "Master"
	add_child(p)
	return p


func _load_stream(path: String) -> AudioStream:
	if _stream_cache.has(path):
		return _stream_cache[path]
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	_stream_cache[path] = stream
	return stream


func apply_volumes() -> void:
	_music.volume_db = _vol_db(SaveGame.music_volume, -6.0)
	_engine.volume_db = _vol_db(SaveGame.sfx_volume, -16.0)
	_voice.volume_db = _vol_db(SaveGame.voice_volume, 2.0)
	for p in _sfx_pool:
		p.volume_db = _vol_db(SaveGame.sfx_volume, -4.0)


func _vol_db(value: float, base_db: float) -> float:
	if value <= 0.001:
		return -80.0
	return base_db + linear_to_db(value)


# ------------------------------------------------------------------ music
func play_music() -> void:
	if _music.stream != null and not _music.playing:
		_music.play()


func stop_music() -> void:
	_music.stop()


func duck_music(ducked: bool) -> void:
	_music.volume_db = _vol_db(SaveGame.music_volume, -6.0) + (-9.0 if ducked else 0.0)


# ------------------------------------------------------------------ engine
func start_engine() -> void:
	_engine_wanted = true
	if not _engine.playing:
		_engine.play()


func stop_engine() -> void:
	_engine_wanted = false
	_engine.stop()


func set_engine_pitch(pitch: float) -> void:
	_engine.pitch_scale = clampf(pitch, 0.6, 2.2)


# ------------------------------------------------------------------ sfx
func play_sfx(id: String, volume_offset: float = 0.0, pitch: float = 1.0) -> void:
	var stream := _load_stream(SFX_DIR + id + ".wav")
	if stream == null:
		return
	var p := _sfx_pool[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_pool.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = _vol_db(SaveGame.sfx_volume, -4.0) + volume_offset
	p.play()


# ------------------------------------------------------------------ voice
func play_voice(id: String, interrupt: bool = true) -> void:
	var stream := _load_stream(VOICE_DIR + id + ".mp3")
	if stream == null:
		push_warning("missing voice clip: " + id)
		return
	if interrupt:
		_voice.stop()
	_voice.stream = stream
	_voice.play()


func play_voice_queue(ids: Array) -> void:
	_voice.stop()
	_play_sequence(ids, 0)


func _play_sequence(ids: Array, index: int) -> void:
	if index >= ids.size():
		return
	var stream := _load_stream(VOICE_DIR + String(ids[index]) + ".mp3")
	if stream == null:
		_play_sequence(ids, index + 1)
		return
	_voice.stream = stream
	_voice.play()
	await _voice.finished
	_play_sequence(ids, index + 1)


func is_voice_playing() -> bool:
	return _voice.playing


func praise_for(name: String, variant: int = 0) -> void:
	var clips := ["praise_%s" % name, "great_%s" % name] if variant % 2 == 0 else ["great_%s" % name, "praise_%s" % name]
	for c in clips:
		if ResourceLoader.exists(VOICE_DIR + c + ".mp3"):
			play_voice(c)
			return
	play_voice("ui_correct_hero")
