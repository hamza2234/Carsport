extends Node
## Audio: Arabic voice-over, music, engine loop and SFX pool with user volume control.

const VOICE_DIR := "res://assets/audio/voice/"
const SFX_DIR := "res://assets/audio/sfx/"

var _music: AudioStreamPlayer
var _engine: AudioStreamPlayer
var _voice: AudioStreamPlayer
var _voice_gen := 0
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
	_music.stream = _looped_music("music_loop")
	var engine_stream := _load_stream(SFX_DIR + "engine_loop.wav")
	if engine_stream is AudioStreamWAV:
		var ew: AudioStreamWAV = engine_stream.duplicate()
		ew.loop_mode = AudioStreamWAV.LOOP_FORWARD
		ew.loop_end = ew.data.size() / 2
		engine_stream = ew
	_engine.stream = engine_stream
	apply_volumes()


func _looped_music(track: String) -> AudioStream:
	var path := SFX_DIR + track + ".wav"
	if not ResourceLoader.exists(path):
		path = SFX_DIR + "music_loop.wav"
	var stream := _load_stream(path)
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream.duplicate()
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = wav.data.size() / 2
		return wav
	return stream


var current_track: String = "music_loop"


func play_track(track: String) -> void:
	var want := "music_" + track if track != "" and not track.begins_with("music") else track
	if want == "":
		want = "music_loop"
	if current_track == want and _music.playing:
		return
	current_track = want
	_music.stream = _looped_music(want)
	if _music.stream != null:
		_music.play()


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


## Total length of a voice queue in seconds, so the caller can hold the game for
## exactly as long as the child hears words (silent audio drivers report no playback).
func voice_queue_length(ids: Array) -> float:
	var total := 0.0
	for id in ids:
		var stream := _load_stream(VOICE_DIR + String(id) + ".mp3")
		if stream == null:
			continue
		total += stream.get_length() + 0.18
	return total


func play_voice_queue(ids: Array) -> void:
	_voice_gen += 1
	_voice.stop()
	_play_sequence(ids, 0, _voice_gen)


## A stopped sequence never gets its `finished` signal, so each run carries the
## generation it started with and gives up as soon as a newer queue takes over.
func _play_sequence(ids: Array, index: int, gen: int) -> void:
	if index >= ids.size() or gen != _voice_gen:
		return
	var stream := _load_stream(VOICE_DIR + String(ids[index]) + ".mp3")
	if stream == null:
		_play_sequence(ids, index + 1, gen)
		return
	_voice.stream = stream
	_voice.play()
	await _voice.finished
	if gen != _voice_gen:
		return
	if index + 1 < ids.size():
		await get_tree().create_timer(0.18).timeout
	_play_sequence(ids, index + 1, gen)


var _tts_voice := ""
var _tts_probed := false


func has_voice(id: String) -> bool:
	return id != "" and ResourceLoader.exists(VOICE_DIR + id + ".mp3")


func is_voice_playing() -> bool:
	return _voice.playing


func praise_id(name: String, variant: int = 0) -> String:
	if name != "" and Content.has_name_voice(name):
		return "praise_%s" % name if variant % 2 == 0 else "great_%s" % name
	return "praise_hero_f" if SaveGame.gender == "girl" else "praise_hero_m"


func praise_for(name: String, variant: int = 0) -> void:
	if Content.has_name_voice(name):
		play_voice(praise_id(name, variant))
		return
	if speak_name_praise(name, SaveGame.gender == "girl", variant):
		return
	play_voice(praise_id(name, variant))


func praise_for_queue(name: String, variant: int = 0, extra: Array = []) -> void:
	if Content.has_name_voice(name):
		var ids: Array = [praise_id(name, variant)]
		ids.append_array(extra)
		play_voice_queue(ids)
		return
	if speak_name_praise(name, SaveGame.gender == "girl", variant):
		# The device voice is already praising the child; rewards follow after it.
		if not extra.is_empty():
			await get_tree().create_timer(1.6).timeout
			play_voice_queue(extra)
		return
	var fallback: Array = [praise_id(name, variant)]
	fallback.append_array(extra)
	play_voice_queue(fallback)


## Speaks "أحسنتَ يا <name>" with the device's Arabic text-to-speech voice.
## Names are typed by the player, so they cannot be pre-recorded clips.
func speak_name_praise(name: String, girl: bool, variant: int = 0) -> bool:
	var clean := name.strip_edges()
	if clean == "":
		return false
	var voice := _arabic_tts_voice()
	if voice == "":
		return false
	var praise := "ممتازة يا " if girl else "ممتاز يا "
	var good := "أحسنتِ يا " if girl else "أحسنتَ يا "
	var phrase := (praise if variant % 2 == 1 else good) + clean
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(phrase, voice, 75, 1.0, 1.0)
	return true


func _arabic_tts_voice() -> String:
	if _tts_probed:
		return _tts_voice
	_tts_probed = true
	# Only probe on mobile: desktop TTS engines can block the main thread when
	# no speech daemon is installed, and the shipped targets are Android / iOS.
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return ""
	for v in DisplayServer.tts_get_voices():
		var lang := String((v as Dictionary).get("language", ""))
		if lang.begins_with("ar"):
			_tts_voice = String((v as Dictionary).get("id", ""))
			break
	return _tts_voice