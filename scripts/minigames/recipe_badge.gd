class_name RecipeBadge
extends Label
## Satu lencana langkah resep. Tampilan "kosong" dan "terisi" diatur lewat export di Inspector.

@export var text_format: String = " %d. %s "
@export var style_empty: StyleBox
@export var style_filled: StyleBox
@export var color_empty: Color = Color("#6ee7b7")
@export var color_filled: Color = Color("#020617")

func show_step(number: int, chemical_name: String, filled: bool) -> void:
	text = text_format % [number, chemical_name]
	add_theme_color_override("font_color", color_filled if filled else color_empty)
	add_theme_stylebox_override("normal", style_filled if filled else style_empty)
