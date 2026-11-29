class_name FloatingText
extends Label
## Teks yang melayang naik lalu memudar (mis. "+1", "-1 NYAWA"). Font, ukuran, dan outline
## diatur di Inspector scene floating_text.tscn.

@export var rise: float = 70.0
@export var duration: float = 0.9
@export var pop_scale: float = 1.4

func show_text(message: String, center_position: Vector2, color: Color) -> void:
	text = message
	add_theme_color_override("font_color", color)
	reset_size()
	pivot_offset = size * 0.5
	position = center_position - size * 0.5
	scale = Vector2.ONE * 0.5
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE * pop_scale, duration * 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", position.y - rise, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", 0.0, duration * 0.4).set_delay(duration * 0.6)
	tw.chain().tween_callback(queue_free)
