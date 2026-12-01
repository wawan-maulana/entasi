class_name UiUtil
extends RefCounted
## Fungsi bantu kecil untuk membuat style UI lewat kode.

static func flat_box(bg: Color, border: Color = Color(0, 0, 0, 0), border_width: int = 0, radius: int = 8, margin: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb

## Beri tombol warna khusus (normal / hover / pressed).
static func style_button(button: Button, color: Color, border: Color) -> void:
	button.add_theme_stylebox_override("normal", flat_box(color, border, 2, 10, 10))
	button.add_theme_stylebox_override("hover", flat_box(color.lightened(0.15), border, 2, 10, 10))
	button.add_theme_stylebox_override("pressed", flat_box(color.darkened(0.2), border, 2, 10, 10))

static func clear_button_style(button: Button) -> void:
	for style_name in ["normal", "hover", "pressed"]:
		button.remove_theme_stylebox_override(style_name)
