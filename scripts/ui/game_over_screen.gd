class_name GameOverScreen
extends Control
## Layar Game Over: menampilkan total ayam yang berhasil dikirim.

signal restart_requested
signal menu_requested

@onready var _score_label: Label = %FinalScoreLabel
@onready var _restart_button: Button = %RestartButton
@onready var _menu_button: Button = %MenuButton

func _ready() -> void:
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())
	_menu_button.pressed.connect(func() -> void: menu_requested.emit())
	hide()

func open(final_score: int) -> void:
	_score_label.text = str(final_score)
	show()
	_restart_button.grab_focus()

func close() -> void:
	hide()
