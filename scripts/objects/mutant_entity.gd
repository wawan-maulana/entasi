class_name MutantEntity
extends Control
## Satu hewan di ban berjalan (mutan, lalu berubah jadi ayam murni setelah direstorasi).
## Tampilan = Shadow + Sprite + label (semuanya node). Logika gerak ada di GameController.

@export_group("Gaya Label")
## Gaya label saat masih mutan / sudah jadi ayam. Ganti lewat Inspector.
@export var mutant_tag_style: StyleBox
@export var mutant_tag_color: Color = Color("#e9d5ff")
@export var chicken_tag_style: StyleBox
@export var chicken_tag_color: Color = Color("#6ee7b7")
@export_group("Animasi Jalan")
@export var waddle_speed: float = 12.0
## Sudut goyang badan (radian).
@export var waddle_angle: float = 0.08
@export var squash_amount: float = 0.06
@export_group("Animasi Lain")
@export var spawn_pop_time: float = 0.4
@export var transform_flash_color: Color = Color(3.0, 3.0, 3.0)
@export var bounce_height: float = 6.0
@export var bounce_time: float = 0.25

var type: MutantType
var is_chicken: bool = false
## Posisi horizontal dalam persen lebar ban (0 - 100).
var x_percent: float = 0.0
## Jika true, animasi jalan berhenti (mis. saat monitor terbuka).
var frozen: bool = false

@onready var _sprite: TextureRect = %Sprite
@onready var _tag: Label = %TagLabel

var _sprite_base_y: float = 0.0
var _clock: float = 0.0

func _ready() -> void:
	size = custom_minimum_size
	_sprite_base_y = _sprite.position.y
	_clock = randf() * TAU
	# Muncul dengan "pop".
	pivot_offset = size * 0.5
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", Vector2.ONE, spawn_pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	_sprite.pivot_offset = _sprite.size * 0.5
	if frozen:
		return
	_clock += delta * waddle_speed
	_sprite.rotation = sin(_clock) * waddle_angle
	var squash := cos(_clock * 2.0) * squash_amount
	_sprite.scale = Vector2(1.0 - squash * 0.5, 1.0 + squash)

func setup(mutant_type: MutantType) -> void:
	type = mutant_type
	is_chicken = false
	_sprite.texture = mutant_type.sprite
	_apply_tag(mutant_type.id.to_upper(), mutant_tag_style, mutant_tag_color)

## Dipanggil saat minigame berhasil.
func become_chicken(chicken_texture: Texture2D, label_text: String) -> void:
	is_chicken = true
	_sprite.texture = chicken_texture
	_apply_tag(label_text, chicken_tag_style, chicken_tag_color)
	Juice.flash(_sprite, transform_flash_color, 0.5)
	Juice.pop(self, 1.35, 0.5)
	# Animasi melompat-lompat kecil
	var tween := create_tween().set_loops()
	tween.tween_property(_sprite, "position:y", _sprite_base_y - bounce_height, bounce_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_sprite, "position:y", _sprite_base_y, bounce_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

## Menghilang (mengecil + fade) lalu dihapus. Dipakai saat sampai Pintu Kirim.
func play_exit() -> void:
	pivot_offset = size * 0.5
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2.ONE * 0.2, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)

func _apply_tag(text: String, style: StyleBox, text_color: Color) -> void:
	_tag.text = text
	_tag.add_theme_stylebox_override("normal", style)
	_tag.add_theme_color_override("font_color", text_color)
