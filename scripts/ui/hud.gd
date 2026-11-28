class_name Hud
extends VBoxContainer
## HUD atas: judul, skor, nyawa ("integritas lab"), tombol SFX & Pause, plus banner pesan.

signal pause_pressed

enum ToastKind { INFO, SUCCESS, DANGER }

@export_group("Ikon Nyawa")
@export var heart_full: Texture2D
@export var heart_empty: Texture2D
@export_group("Gaya Banner Pesan")
@export var toast_info_style: StyleBox
@export var toast_info_color: Color = Color("#fcd34d")
@export var toast_success_style: StyleBox
@export var toast_success_color: Color = Color("#6ee7b7")
@export var toast_danger_style: StyleBox
@export var toast_danger_color: Color = Color("#fda4af")

@onready var _score_label: Label = %ScoreLabel
@onready var _lives_box: HBoxContainer = %LivesBox
@onready var _sfx_button: Button = %SfxButton
@onready var _pause_button: Button = %PauseButton
@onready var _toast_panel: PanelContainer = %ToastPanel
@onready var _toast_label: Label = %ToastLabel

func _ready() -> void:
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	_sfx_button.pressed.connect(func() -> void: AudioManager.set_sfx_enabled(not AudioManager.sfx_enabled))
	AudioManager.sfx_enabled_changed.connect(_on_sfx_enabled_changed)
	_on_sfx_enabled_changed(AudioManager.sfx_enabled)

func set_score(value: int) -> void:
	_score_label.text = str(value)

## Ikon nyawa = node TextureRect di dalam "LivesBox" (Heart1, Heart2, ...).
## Jika nyawa maksimum lebih banyak dari ikon, ikon terakhir diduplikat otomatis.
func set_lives(current: int, maximum: int) -> void:
	while _lives_box.get_child_count() < maximum:
		_lives_box.add_child(_lives_box.get_child(_lives_box.get_child_count() - 1).duplicate())
	for i in _lives_box.get_child_count():
		var icon := _lives_box.get_child(i) as TextureRect
		icon.visible = i < maximum
		icon.texture = heart_full if i < current else heart_empty

func show_toast(text: String, kind: int = ToastKind.INFO) -> void:
	var style := toast_info_style
	var color := toast_info_color
	if kind == ToastKind.SUCCESS:
		style = toast_success_style
		color = toast_success_color
	elif kind == ToastKind.DANGER:
		style = toast_danger_style
		color = toast_danger_color
	_toast_panel.add_theme_stylebox_override("panel", style)
	_toast_label.add_theme_color_override("font_color", color)
	_toast_label.text = text

func _on_sfx_enabled_changed(enabled: bool) -> void:
	_sfx_button.text = "SFX: ON" if enabled else "SFX: OFF"
