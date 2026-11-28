class_name LegendItem
extends PanelContainer
## Satu kotak legenda di bawah layar game (nama modul + petunjuk). Diedit di legend_item.tscn.

@onready var _title_label: Label = %TitleLabel
@onready var _hint_label: Label = %HintLabel

func setup(type: MutantType) -> void:
	_title_label.text = type.module_name
	_title_label.add_theme_color_override("font_color", type.accent_color)
	_hint_label.text = type.module_hint
