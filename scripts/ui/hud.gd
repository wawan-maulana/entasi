class_name Hud
extends VBoxContainer
## HUD atas: judul, skor, nyawa ("integritas lab"), tombol SFX & Pause, plus banner pesan.

signal pause_pressed

enum ToastKind { INFO, SUCCESS, DANGER }

@export_group("Ikon Nyawa")
@export var anim_full: StringName = &"static"     # hati penuh (loop)
@export var anim_lose: StringName = &"lose"     # hati pecah (sekali putar, Loop: off)
@export var anim_empty: StringName = &"empty"   # hati kosong
## Jarak antar hati (piksel). Lebar LivesBox menyesuaikan otomatis.
@export var heart_spacing: float = 44.0
## Ukuran frame full / ukuran frame lose. Isi 1.0 kalau sama.
@export var lose_scale_ratio: float = 1.0
## Jeda antar hati saat restore (detik). 0 = semua restore bersamaan.
@export var restore_stagger: float = 0.12
@export var debug_hearts: bool = false
@export_group("Gaya Banner Pesan")
@export var toast_info_style: StyleBox
@export var toast_info_color: Color = Color("#fcd34d")
@export var toast_success_style: StyleBox
@export var toast_success_color: Color = Color("#6ee7b7")
@export var toast_danger_style: StyleBox
@export var toast_danger_color: Color = Color("#fda4af")

@onready var _score_label: Label = %ScoreLabel
@onready var _lives_box: Control = %LivesBox
@onready var _pause_button: Button = %PauseButton
@onready var _toast_panel: PanelContainer = %ToastPanel
@onready var _toast_label: Label = %ToastLabel

var _last_score: int = 0
var _last_lives: int = -1
var _base_scale: Vector2 = Vector2.ONE
var _base_scale_set: bool = false

func _ready() -> void:
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())


func set_score(value: int) -> void:
	_score_label.text = str(value)
	if value > _last_score:
		Juice.pop(_score_label, 1.5, 0.4)
	_last_score = value

## Dipanggil saat shift baru. Status hati TIDAK dihapus, supaya set_lives()
## bisa mendeteksi hati mana yang kosong lalu merestorenya dengan animasi.
func reset_lives() -> void:
	_last_score = 0

## current = nyawa sekarang, maximum = nyawa maksimum.
## - Nyawa berkurang  -> hati yang hilang memutar "lose".
## - Nyawa bertambah (restart / bonus) -> hati yang tadinya kosong memutar "lose" terbalik.
func set_lives(current: int, maximum: int) -> void:
	while _lives_box.get_child_count() < maximum:
		_lives_box.add_child(_lives_box.get_child(_lives_box.get_child_count() - 1).duplicate())

	if not _base_scale_set and _lives_box.get_child_count() > 0:
		var first := _lives_box.get_child(0) as AnimatedSprite2D
		if first != null:
			_base_scale = first.scale
			_base_scale_set = true

	_lives_box.custom_minimum_size.x = heart_spacing * maximum

	var first_time := _last_lives == -1
	var restore_index := 0
	for i in _lives_box.get_child_count():
		var heart := _lives_box.get_child(i) as AnimatedSprite2D
		if heart == null:
			continue
		heart.visible = i < maximum
		if heart_spacing > 0.0:
			heart.position.x = heart_spacing * i + heart_spacing * 0.5

		var want_full := i < current
		var was_full := (not first_time) and i < _last_lives

		if debug_hearts:
			print("heart ", i, " want_full=", want_full, " was_full=", was_full, " first=", first_time)

		if want_full:
			if first_time:
				_play_full(heart)
			elif not was_full:
				# Tadinya kosong -> restore (lose dimainkan terbalik)
				_play_restore(heart, restore_stagger * restore_index)
				restore_index += 1
			# kalau tadinya sudah penuh: biarkan, jangan restart animasinya
		else:
			if first_time:
				_play_empty(heart)
			elif was_full:
				_play_lose(heart)
			# kalau tadinya sudah kosong: biarkan
	_last_lives = current

# ---------------------------------------------------------------- Animasi hati
# Tiap hati punya "token". Setiap animasi baru menaikkan token, jadi await dari
# animasi lama otomatis dibatalkan kalau sudah ada animasi lain yang dimulai.
func _new_token(heart: AnimatedSprite2D) -> int:
	var token: int = int(heart.get_meta("token", 0)) + 1
	heart.set_meta("token", token)
	return token

func _token_valid(heart: AnimatedSprite2D, token: int) -> bool:
	return is_instance_valid(heart) and int(heart.get_meta("token", 0)) == token

func _play_full(heart: AnimatedSprite2D) -> void:
	_new_token(heart)
	heart.scale = _base_scale
	heart.stop()
	heart.play(anim_full)

func _play_empty(heart: AnimatedSprite2D) -> void:
	_new_token(heart)
	heart.scale = _base_scale
	heart.stop()
	heart.play(anim_empty)

func _play_lose(heart: AnimatedSprite2D) -> void:
	var token := _new_token(heart)
	heart.scale = _base_scale * lose_scale_ratio
	heart.stop()
	heart.play(anim_lose)
	await heart.animation_finished
	if not _token_valid(heart, token):
		return
	_play_empty(heart)

## Restore: animasi "lose" dimainkan mundur (dari frame terakhir ke pertama), lalu "full".
func _play_restore(heart: AnimatedSprite2D, delay: float) -> void:
	var token := _new_token(heart)
	# Selama menunggu giliran, hati tetap terlihat kosong
	heart.scale = _base_scale
	heart.stop()
	heart.play(anim_empty)
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
		if not _token_valid(heart, token):
			return
	heart.scale = _base_scale * lose_scale_ratio
	heart.play(anim_lose, -1.0, true)   # custom_speed -1 = mundur, from_end = true
	AudioManager.play_sfx("coin", 1.2)
	await heart.animation_finished
	if not _token_valid(heart, token):
		return
	_play_full(heart)

# ---------------------------------------------------------------------- Toast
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
	Juice.pop(_toast_panel, 1.05, 0.3)
	if kind == ToastKind.DANGER:
		Juice.wobble(_toast_panel, 1.0, 0.3)
