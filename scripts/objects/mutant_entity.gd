class_name MutantEntity
extends Control
## Satu hewan di ban berjalan (mutan, lalu berubah jadi ayam murni setelah direstorasi).
## Tampilan = Sprite + label. Logika gerak ada di GameController.

const TAG_MUTANT_BG := Color("#3b0764")
const TAG_MUTANT_BORDER := Color("#a855f7")
const TAG_MUTANT_TEXT := Color("#e9d5ff")
const TAG_CHICKEN_BG := Color("#022c22")
const TAG_CHICKEN_BORDER := Color("#10b981")
const TAG_CHICKEN_TEXT := Color("#6ee7b7")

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
	_apply_tag(mutant_type.id.to_upper(), TAG_MUTANT_BG, TAG_MUTANT_BORDER, TAG_MUTANT_TEXT)

## Dipanggil saat minigame berhasil.
func become_chicken(chicken_texture: Texture2D, label_text: String) -> void:
	is_chicken = true
	_sprite.texture = chicken_texture
	_apply_tag(label_text, TAG_CHICKEN_BG, TAG_CHICKEN_BORDER, TAG_CHICKEN_TEXT)
	# Animasi memantul kecil
	_sprite_base_y = _sprite.position.y
	var tween := create_tween().set_loops()
	tween.tween_property(_sprite, "position:y", _sprite_base_y - 6.0, 0.25)
	tween.tween_property(_sprite, "position:y", _sprite_base_y, 0.25)

func _apply_tag(text: String, bg: Color, border: Color, text_color: Color) -> void:
	_tag.text = text
	_tag.add_theme_stylebox_override("normal", UiUtil.flat_box(bg, border, 1, 4, 2))
	_tag.add_theme_color_override("font_color", text_color)
