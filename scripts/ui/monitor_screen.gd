class_name MonitorScreen
extends Control
## Layar monitor de-mutasi. Memuat scene minigame sesuai jenis mutan,
## menjalankan timer penjepit (clamp), dan melaporkan hasilnya lewat signal.

## Dikirim saat monitor ditutup. success = true jika minigame selesai.
signal finished(success: bool)
## Dikirim sebelum finished(false) bila penyebabnya waktu penjepit habis.
signal timed_out

@onready var _clamp_bar: ProgressBar = %ClampBar
@onready var _subject_label: Label = %SubjectLabel
@onready var _title_label: Label = %TitleLabel
@onready var _desc_label: Label = %DescLabel
@onready var _mutant_icon: TextureRect = %MutantIcon
@onready var _crt_panel: PanelContainer = %CrtPanel
@onready var _holder: Control = %MinigameHolder
@onready var _close_button: Button = %CloseButton

var _active: bool = false
var _time_left: float = 0.0
var _max_time: float = 1.0
var _minigame: MinigameBase
var _crt_style: StyleBoxFlat

func _ready() -> void:
	_crt_style = UiUtil.flat_box(Color("#022c22"), Color(0.06, 0.73, 0.5, 0.5), 2, 16, 16)
	_crt_panel.add_theme_stylebox_override("panel", _crt_style)
	_close_button.pressed.connect(cancel)
	hide()

func is_active() -> bool:
	return _active

func open(type: MutantType, config: GameConfig) -> void:
	if _active:
		return
	_active = true
	_max_time = config.clamp_time_sec
	_time_left = _max_time
	_subject_label.text = "SUBJEK: " + type.display_name.to_upper()
	_title_label.text = type.minigame_title
	_desc_label.text = type.minigame_description
	_mutant_icon.texture = type.sprite
	_update_bar()
	show()
	if type.minigame_scene == null:
		push_error("MutantType '%s' belum punya minigame_scene." % type.id)
		_close(false)
		return
	_minigame = type.minigame_scene.instantiate() as MinigameBase
	_holder.add_child(_minigame)
	_minigame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_minigame.completed.connect(_on_minigame_completed)
	_minigame.penalty_requested.connect(apply_penalty)
	_minigame.setup(config)

func cancel() -> void:
	if _active:
		_close(false)

## Kurangi waktu penjepit (penalti jawaban salah) dan kedipkan layar merah.
func apply_penalty(seconds: float) -> void:
	_time_left -= seconds
	_update_bar()
	_crt_style.border_color = Color("#f43f5e")
	var tween := create_tween()
	tween.tween_property(_crt_style, "border_color", Color(0.06, 0.73, 0.5, 0.5), 0.3)

func _process(delta: float) -> void:
	if not _active:
		return
	_time_left -= delta
	_update_bar()
	if _time_left <= 0.0:
		AudioManager.play_sfx("error")
		timed_out.emit()
		_close(false)

func _update_bar() -> void:
	_clamp_bar.value = maxf(0.0, _time_left / _max_time) * 100.0

func _on_minigame_completed() -> void:
	if _active:
		_close(true)

func _close(success: bool) -> void:
	_active = false
	if _minigame != null:
		_minigame.queue_free()
		_minigame = null
	hide()
	finished.emit(success)
