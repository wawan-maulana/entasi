class_name MonitorScreen
extends Control
## Layar monitor de-mutasi. Memuat scene minigame sesuai jenis mutan,
## menjalankan timer penjepit (clamp), dan melaporkan hasilnya lewat signal.

## Dikirim saat monitor ditutup. success = true jika minigame selesai.
signal finished(success: bool)
## Dikirim sebelum finished(false) bila penyebabnya waktu penjepit habis.
signal timed_out

@export_group("Teks")
@export var subject_format: String = "SUBJEK: %s"
@export_group("Animasi")
@export var open_time: float = 0.3
@export var close_time: float = 0.15
@export var open_scale: float = 0.85
@export_group("Peringatan Waktu Hampir Habis")
## Saat sisa waktu di bawah rasio ini, bar berkedip dan berbunyi "Tick".
@export_range(0.0, 1.0) var warning_threshold: float = 0.3
@export var warning_color: Color = Color(1.0, 0.35, 0.35)
## Warna tepi layar CRT saat pemain salah (berkedip). Tepi normal diambil dari node CrtPanel.
@export var error_flash_color: Color = Color("#f43f5e")
@export var flash_time: float = 0.3

@onready var _frame: Control = %Frame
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
var _crt_normal_border: Color
var _anim_tween: Tween
var _tick_timer: float = 0.0
var _clock: float = 0.0

func _ready() -> void:
	# Salin gaya panel CRT dari scene, supaya kedipan tidak mengubah file aslinya.
	_crt_style = (_crt_panel.get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	_crt_normal_border = _crt_style.border_color
	_crt_panel.add_theme_stylebox_override("panel", _crt_style)
	_close_button.pressed.connect(cancel)
	_frame.resized.connect(func() -> void: _frame.pivot_offset = _frame.size * 0.5)
	hide()

func is_active() -> bool:
	return _active

func open(type: MutantType, config: GameConfig) -> void:
	if _active:
		return
	_active = true
	_max_time = config.clamp_time_sec
	_time_left = _max_time
	_subject_label.text = subject_format % type.display_name.to_upper()
	_title_label.text = type.minigame_title
	_desc_label.text = type.minigame_description
	_mutant_icon.texture = type.sprite
	_update_bar()
	_clamp_bar.modulate = Color.WHITE
	_tick_timer = 0.0
	_play_open_animation()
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

func _play_open_animation() -> void:
	if _anim_tween != null:
		_anim_tween.kill()
	show()
	mouse_filter = Control.MOUSE_FILTER_STOP
	AudioManager.play_sfx("whoosh")
	modulate.a = 0.0
	_frame.pivot_offset = _frame.size * 0.5
	_frame.scale = Vector2.ONE * open_scale
	_frame.rotation = 0.0
	_anim_tween = create_tween().set_parallel(true)
	_anim_tween.tween_property(self, "modulate:a", 1.0, open_time * 0.7)
	_anim_tween.tween_property(_frame, "scale", Vector2.ONE, open_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _play_close_animation() -> void:
	if _anim_tween != null:
		_anim_tween.kill()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	AudioManager.play_sfx("whoosh", 1.3)
	_anim_tween = create_tween().set_parallel(true)
	_anim_tween.tween_property(self, "modulate:a", 0.0, close_time)
	_anim_tween.tween_property(_frame, "scale", Vector2.ONE * open_scale, close_time)
	_anim_tween.chain().tween_callback(func() -> void:
		if not _active:
			hide())

func cancel() -> void:
	if _active:
		_close(false)

## Kurangi waktu penjepit (penalti jawaban salah) dan kedipkan layar merah.
func apply_penalty(seconds: float) -> void:
	_time_left -= seconds
	_update_bar()
	Juice.wobble(_frame, 1.5, 0.3)
	_crt_style.border_color = error_flash_color
	var tween := create_tween()
	tween.tween_property(_crt_style, "border_color", _crt_normal_border, flash_time)

func _process(delta: float) -> void:
	if not _active:
		return
	_time_left -= delta
	_update_bar()
	_update_warning(delta)
	if _time_left <= 0.0:
		AudioManager.play_sfx("error")
		timed_out.emit()
		_close(false)

func _update_warning(delta: float) -> void:
	var ratio := _time_left / _max_time
	if ratio > warning_threshold:
		_clamp_bar.modulate = Color.WHITE
		return
	_clock += delta
	_clamp_bar.modulate = warning_color.lerp(Color.WHITE, 0.5 + 0.5 * sin(_clock * 14.0))
	_tick_timer -= delta
	if _tick_timer <= 0.0:
		AudioManager.play_sfx("tick")
		_tick_timer = 0.5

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
	_play_close_animation()
	finished.emit(success)
