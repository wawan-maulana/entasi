class_name ArrowIcon
extends Control
## Ikon panah. Isi `texture` dengan gambar panah MENGHADAP ATAS - script memutarnya sesuai `direction`.
## Jika texture kosong, panah digambar otomatis dari segitiga.

@export var direction: Vector2 = Vector2.UP:
	set(value):
		direction = value
		queue_redraw()
@export var color: Color = Color("#a7f3d0"):
	set(value):
		color = value
		queue_redraw()
@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()

func _init() -> void:
	custom_minimum_size = Vector2(28, 28)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var center := size * 0.5
	var dir := direction.normalized()
	if texture != null:
		var s := minf(size.x, size.y) * 0.85
		draw_set_transform(center, dir.angle() + PI * 0.5, Vector2.ONE)
		draw_texture_rect(texture, Rect2(-s * 0.5, -s * 0.5, s, s), false, color)
		return
	var radius := minf(size.x, size.y) * 0.4
	var perp := Vector2(-dir.y, dir.x)
	var tip := center + dir * radius
	var base_left := center - dir * radius * 0.8 + perp * radius * 0.9
	var base_right := center - dir * radius * 0.8 - perp * radius * 0.9
	draw_colored_polygon(PackedVector2Array([tip, base_left, base_right]), color)
