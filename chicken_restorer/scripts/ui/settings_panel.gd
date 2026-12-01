class_name SettingsPanel
extends Control
## Panel pengaturan volume (Master / Music / SFX). Dipakai di Main Menu dan Pause Menu.

signal closed

@onready var _master_slider: HSlider = %MasterSlider
@onready var _music_slider: HSlider = %MusicSlider
@onready var _sfx_slider: HSlider = %SfxSlider
@onready var _back_button: Button = %BackButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # tetap bisa dipakai saat game di-pause
	_master_slider.value_changed.connect(func(v: float) -> void: AudioManager.set_volume(AudioManager.BUS_MASTER, v))
	_music_slider.value_changed.connect(func(v: float) -> void: AudioManager.set_volume(AudioManager.BUS_MUSIC, v))
	_sfx_slider.value_changed.connect(func(v: float) -> void:
		AudioManager.set_volume(AudioManager.BUS_SFX, v)
		AudioManager.play_sfx("click"))
	_back_button.pressed.connect(close)
	hide()

func open() -> void:
	# Ambil nilai terkini tanpa memicu suara / penyimpanan ulang.
	_master_slider.set_value_no_signal(AudioManager.get_volume(AudioManager.BUS_MASTER))
	_music_slider.set_value_no_signal(AudioManager.get_volume(AudioManager.BUS_MUSIC))
	_sfx_slider.set_value_no_signal(AudioManager.get_volume(AudioManager.BUS_SFX))
	show()
	_back_button.grab_focus()

func close() -> void:
	hide()
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		close()
