extends Node
## AudioManager (Autoload). Satu-satunya tempat game memutar suara.
## Pemakaian dari script mana pun:
##   AudioManager.play_sfx("click")
##   AudioManager.play_music("game")
##   AudioManager.stop_music()
##
## Semua suara adalah NODE AudioStreamPlayer di scene audio_manager.tscn:
##   Music/  -> musik latar        (nama node = kunci, mis. "Menu", "Game")
##   Sfx/    -> efek suara         (mis. "Click", "Zap", "Error", "Success", "Spawn")
##   Voice/  -> suara / narator
## Mengganti suara = buka audio_manager.tscn, pilih node-nya, seret file ke properti "Stream".
## Menambah suara baru = Duplicate salah satu node, ganti namanya, ganti Stream.
## Nama node tidak peka huruf besar/kecil.

signal sfx_enabled_changed(enabled: bool)

const BUS_MASTER := "Master"
const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"
const BUS_VOICE := "Voice"
const SETTINGS_PATH := "user://audio_settings.cfg"

@onready var _music_root: Node = $Music
@onready var _sfx_root: Node = $Sfx
@onready var _voice_root: Node = $Voice

var sfx_enabled: bool = true
var _current_music: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # tetap bunyi saat game di-pause
	_ensure_buses()
	_load_settings()
	# Musik diulang otomatis (format apa pun) selama masih menjadi musik aktif.
	for child in _music_root.get_children():
		if child is AudioStreamPlayer:
			child.finished.connect(_on_music_finished.bind(child))

# --------------------------------------------------------------- Pemutaran
func play_sfx(sfx_name: String, pitch: float = 1.0) -> void:
	if not sfx_enabled:
		return
	var player := _find(_sfx_root, sfx_name)
	if player == null or player.stream == null:
		return
	player.pitch_scale = pitch
	player.play()

func play_music(music_name: String) -> void:
	var target := _find(_music_root, music_name)
	_current_music = music_name.to_lower()
	for child in _music_root.get_children():
		if child is AudioStreamPlayer and child != target:
			child.stop()
	if target != null and target.stream != null and not target.playing:
		target.play()

func _on_music_finished(player: AudioStreamPlayer) -> void:
	if String(player.name).to_lower() == _current_music:
		player.play()

func stop_music() -> void:
	_current_music = ""
	for child in _music_root.get_children():
		if child is AudioStreamPlayer:
			child.stop()

func play_voice(voice_name: String) -> void:
	var player := _find(_voice_root, voice_name)
	if player != null and player.stream != null:
		player.play()

## True jika ada node dengan nama itu DAN sudah diberi Stream.
func has_sfx(sfx_name: String) -> bool:
	var player := _find(_sfx_root, sfx_name)
	return player != null and player.stream != null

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
func _find(root: Node, key: String) -> AudioStreamPlayer:
	if root == null:
		return null
	for child in root.get_children():
		if child is AudioStreamPlayer and _norm(String(child.name)) == _norm(key):
			return child
	return null

## Nama dicocokkan tanpa peduli huruf besar/kecil dan garis bawah ("game_over" = "GameOver").
func _norm(text: String) -> String:
	return text.to_lower().replace("_", "")

func _ensure_buses() -> void:
	# Cadangan jika default_bus_layout.tres hilang.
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
