class_name GameOverScreen
extends Control
## Layar Game Over: menampilkan total ayam yang berhasil dikirim.

signal restart_requested
signal menu_requested

@onready var _score_label: Label = %FinalScoreLabel
@export var best_format: String = "REKOR: %d"

@onready var _restart_button: Button = %RestartButton
@onready var _menu_button: Button = %MenuButton
@onready var _best_label: Label = %BestLabel
@onready var _new_best_label: Label = %NewBestLabel
@onready var _panel: Control = %Panel

func _ready() -> void:
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())
	_menu_button.pressed.connect(func() -> void: menu_requested.emit())
	hide()

func open(final_score: int, best_score: int = 0, is_new_best: bool = false) -> void:
	show()
	_score_label.text = "0"
	_best_label.text = best_format % best_score
	_new_best_label.visible = is_new_best
	Juice.pop_in(_panel, 0.45, 0.7)
	Juice.count_up(_score_label, 0, final_score, minf(0.2 + final_score * 0.05, 1.2))
	if is_new_best:
		Juice.wobble(_new_best_label, 6.0, 0.6)
	_restart_button.grab_focus()

func close() -> void:
	hide()
