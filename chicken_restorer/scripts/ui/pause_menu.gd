class_name PauseMenu
extends Control
## Menu pause: Lanjutkan, Mulai Ulang, Pengaturan, Menu Utama.

signal resume_requested
signal restart_requested
signal quit_requested

@onready var _resume_button: Button = %ResumeButton
@onready var _restart_button: Button = %RestartButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton
@onready var _settings: SettingsPanel = %Settings

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_resume_button.pressed.connect(func() -> void: resume_requested.emit())
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())
	_settings_button.pressed.connect(func() -> void: _settings.open())
	_quit_button.pressed.connect(func() -> void: quit_requested.emit())
	_settings.closed.connect(func() -> void: _resume_button.grab_focus())
	hide()

func open() -> void:
	show()
	Juice.pop_in(%Panel, 0.3)
	_resume_button.grab_focus()

func close() -> void:
	_settings.hide()
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if not visible or _settings.visible:
		return
	if event.is_action_pressed("pause_game") or event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()
