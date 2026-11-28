class_name MainMenu
extends Control
## Menu utama: Mulai Shift, Pengaturan, Keluar.

## Scene gameplay yang dibuka saat tombol Mulai ditekan (ubah lewat Inspector).
@export_file("*.tscn") var game_scene: String = "res://scenes/gameplay/game.tscn"

@onready var _start_button: Button = %StartButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton
@onready var _settings: SettingsPanel = %Settings

func _ready() -> void:
	AudioManager.play_music("menu")
	_start_button.pressed.connect(_on_start_pressed)
	_settings_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_settings.open())
	_quit_button.pressed.connect(func() -> void: get_tree().quit())
	_settings.closed.connect(func() -> void: _start_button.grab_focus())
	# Tombol Keluar tidak berguna di browser.
	_quit_button.visible = not OS.has_feature("web")
	_start_button.grab_focus()

func _on_start_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().change_scene_to_file(game_scene)
