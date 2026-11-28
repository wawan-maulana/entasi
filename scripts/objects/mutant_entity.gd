class_name MutantEntity
extends Control
## Satu hewan di ban berjalan (mutan, lalu berubah jadi ayam murni setelah direstorasi).
## Tampilan = Sprite + label. Logika gerak ada di GameController.

@export_group("Gaya Label")
## Gaya label saat masih mutan / sudah jadi ayam. Ganti lewat Inspector.
@export var mutant_tag_style: StyleBox
@export var mutant_tag_color: Color = Color("#e9d5ff")
@export var chicken_tag_style: StyleBox
@export var chicken_tag_color: Color = Color("#6ee7b7")
@export_group("Animasi Ayam")
@export var bounce_height: float = 6.0
@export var bounce_time: float = 0.25

var type: MutantType
var is_chicken: bool = false
## Posisi horizontal dalam persen lebar ban (0 - 100).
var x_percent: float = 0.0

@onready var _sprite: TextureRect = %Sprite
@onready var _tag: Label = %TagLabel

var _sprite_base_y: float = 0.0

func _ready() -> void:
	size = custom_minimum_size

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
	# Animasi memantul kecil
	_sprite_base_y = _sprite.position.y
	var tween := create_tween().set_loops()
	tween.tween_property(_sprite, "position:y", _sprite_base_y - bounce_height, bounce_time)
	tween.tween_property(_sprite, "position:y", _sprite_base_y, bounce_time)

func _apply_tag(text: String, style: StyleBox, text_color: Color) -> void:
	_tag.text = text
	_tag.add_theme_stylebox_override("normal", style)
	_tag.add_theme_color_override("font_color", text_color)
