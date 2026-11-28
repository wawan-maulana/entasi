class_name Hud
extends VBoxContainer
## HUD atas: judul, skor, nyawa ("integritas lab"), tombol SFX & Pause, plus banner pesan.

signal pause_pressed

enum ToastKind { INFO, SUCCESS, DANGER }

@export var heart_full: Texture2D
@export var heart_empty: Texture2D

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

func set_lives(current: int, maximum: int) -> void:
	# Pastikan jumlah ikon hati sama dengan nyawa maksimum.
	while _lives_box.get_child_count() < maximum:
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(27, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_lives_box.add_child(icon)
	for i in range(_lives_box.get_child_count() - 1, maximum - 1, -1):
		_lives_box.get_child(i).queue_free()
	for i in _lives_box.get_child_count():
		(_lives_box.get_child(i) as TextureRect).texture = heart_full if i < current else heart_empty

func show_toast(text: String, kind: int = ToastKind.INFO) -> void:
	var bg := Color("#1e293b")
	var border := Color("#334155")
	var text_color := Color("#fcd34d")
	if kind == ToastKind.SUCCESS:
		bg = Color("#022c22"); border = Color("#10b981"); text_color = Color("#6ee7b7")
	elif kind == ToastKind.DANGER:
		bg = Color("#4c0519"); border = Color("#f43f5e"); text_color = Color("#fda4af")
	_toast_panel.add_theme_stylebox_override("panel", UiUtil.flat_box(bg, border, 2, 12, 8))
	_toast_label.add_theme_color_override("font_color", text_color)
	_toast_label.text = text

func _on_sfx_enabled_changed(enabled: bool) -> void:
	_sfx_button.text = "SFX: ON" if enabled else "SFX: OFF"
