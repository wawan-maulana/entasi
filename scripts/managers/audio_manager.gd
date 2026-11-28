extends Node
## AudioManager (Autoload). Satu-satunya tempat game memutar suara.
## Pemakaian dari script mana pun:
##   AudioManager.play_sfx("click")
##   AudioManager.play_music("game")
##   AudioManager.stop_music()
## File audio TIDAK ditulis di kode - semuanya ada di AudioLibrary (audio_library.tres).

signal sfx_enabled_changed(enabled: bool)

const BUS_MASTER := "Master"
const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"
const BUS_VOICE := "Voice"
const SETTINGS_PATH := "user://audio_settings.cfg"
const SFX_POOL_SIZE := 8

## Daftar audio. Diisi di scene audio_manager.tscn (bisa diganti lewat Inspector).
@export var library: AudioLibrary

var sfx_enabled: bool = true

var _music_player: AudioStreamPlayer
var _voice_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _current_music: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # tetap bunyi saat game di-pause
	_ensure_buses()
	_music_player = _make_player(BUS_MUSIC)
	_voice_player = _make_player(BUS_VOICE)
	for i in SFX_POOL_SIZE:
		_sfx_players.append(_make_player(BUS_SFX))
	_load_settings()

# --------------------------------------------------------------- Pemutaran
func play_sfx(sfx_name: String, pitch: float = 1.0) -> void:
	if not sfx_enabled:
		return
	var stream := _lookup("sfx", sfx_name)
	if stream == null:
		return
	var player := _free_sfx_player()
	player.stream = stream
	player.pitch_scale = pitch
	player.play()

func play_music(music_name: String) -> void:
	if music_name == _current_music and _music_player.playing:
		return
	var stream := _lookup("music", music_name)
	if stream == null:
		stop_music()
		return
	_current_music = music_name
	_music_player.stream = stream
	_music_player.play()

func stop_music() -> void:
	_current_music = ""
	_music_player.stop()

func play_voice(voice_name: String) -> void:
	var stream := _lookup("voice", voice_name)
	if stream == null:
		return
	_voice_player.stream = stream
	_voice_player.play()

# ------------------------------------------------------------------ Volume
## Volume 0.0 - 1.0 untuk bus "Master", "Music", "SFX" atau "Voice".
func set_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	linear = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(linear))
	AudioServer.set_bus_mute(idx, linear <= 0.001)
	_save_settings()

func get_volume(bus_name: String) -> float:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return 1.0
	if AudioServer.is_bus_mute(idx):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(idx))

func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	sfx_enabled_changed.emit(enabled)
	_save_settings()

# ---------------------------------------------------------------- Internal
func _lookup(category: String, key: String) -> AudioStream:
	if library == null:
		return null
	var table: Dictionary = library.get(category)
	if table.has(key):
		return table[key] as AudioStream
	return null

func _make_player(bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	add_child(player)
	return player

func _free_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_players:
		if not player.playing:
			return player
	return _sfx_players[0]

func _ensure_buses() -> void:
	for bus_name in [BUS_MUSIC, BUS_SFX, BUS_VOICE]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, BUS_MASTER)

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	for bus_name in [BUS_MASTER, BUS_MUSIC, BUS_SFX]:
		cfg.set_value("volume", bus_name, get_volume(bus_name))
	cfg.set_value("audio", "sfx_enabled", sfx_enabled)
	cfg.save(SETTINGS_PATH)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	for bus_name in [BUS_MASTER, BUS_MUSIC, BUS_SFX]:
		var idx := AudioServer.get_bus_index(bus_name)
		var linear: float = cfg.get_value("volume", bus_name, 1.0)
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))
		AudioServer.set_bus_mute(idx, linear <= 0.001)
	sfx_enabled = cfg.get_value("audio", "sfx_enabled", true)
