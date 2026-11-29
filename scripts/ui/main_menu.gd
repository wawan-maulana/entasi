class_name MainMenu
extends Control
## Menu utama: Mulai Shift, Pengaturan, Keluar. Dengan animasi masuk dan rekor skor.

## Scene gameplay yang dibuka saat tombol Mulai ditekan (ubah lewat Inspector).
@export_file("*.tscn") var game_scene: String = "res://scenes/gameplay/game.tscn"
@export var best_format: String = "REKOR: %d"
@export_group("Animasi")
@export var stagger: float = 0.1
@export var logo_bob_angle: float = 4.0
@export var logo_bob_time: float = 1.2

@onready var _start_button: TextureButton = %StartButton
@onready var _settings_button: TextureButton = %SettingsButton
@onready var _quit_button: TextureButton = %ExitButton
@onready var _settings: SettingsPanel = %Settings
@onready var _logo: Control = %Logo
@onready var _title: Control = %TitleLabel
@onready var _subtitle: Control = %SubtitleLabel
@onready var _best_label: Label = %BestLabel

func _ready() -> void:
	AudioManager.play_music("menu")
	_start_button.pressed.connect(_on_start_pressed)
	_settings_button.pressed.connect(func() -> void: _settings.open())
	_quit_button.pressed.connect(func() -> void: get_tree().quit())
	_settings.closed.connect(func() -> void: _start_button.grab_focus())
	# Tombol Keluar tidak berguna di browser.
	_quit_button.visible = not OS.has_feature("web")
	var best := SaveData.get_best()
	_best_label.text = best_format % best
	_best_label.visible = best > 0
	_start_button.grab_focus()
	_play_intro()

func _play_intro() -> void:
	var items: Array[Control] = [_logo, _title, _subtitle, _best_label, _start_button, _settings_button, _quit_button]
	var delay := 0.0
	for item in items:
		if not item.visible:
			continue
		item.modulate.a = 0.0
		item.pivot_offset = item.size * 0.5
		item.scale = Vector2.ONE * 0.7
		var tw := item.create_tween().set_parallel(true)
		tw.tween_property(item, "modulate:a", 1.0, 0.3).set_delay(delay)
		tw.tween_property(item, "scale", Vector2.ONE, 0.45).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		delay += stagger
	# Logo bergoyang pelan selamanya
	_logo.pivot_offset = _logo.size * 0.5
	var bob := _logo.create_tween().set_loops()
	bob.tween_property(_logo, "rotation", deg_to_rad(logo_bob_angle), logo_bob_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(_logo, "rotation", deg_to_rad(-logo_bob_angle), logo_bob_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _on_start_pressed() -> void:
	AudioManager.play_sfx("start")
	SceneTransition.change_scene(game_scene)
