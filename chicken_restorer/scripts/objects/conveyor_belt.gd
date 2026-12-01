class_name ConveyorBelt
extends Control
## Ban berjalan yang digambar lewat kode. Bisa dipause lewat properti `running`.
## Ingin memakai gambar sendiri? Isi `tile_texture` di Inspector (satu petak ban).

@export var color_a: Color = Color("#334155")
@export var color_b: Color = Color("#1e293b")
@export var border_color: Color = Color("#475569")
@export var tile_width: float = 20.0
## Kecepatan animasi ban (piksel per detik).
@export var scroll_speed: float = 40.0
## Texture satu periode ban (lebar gambar = Tile Width x 2). Jika kosong, ban digambar dengan dua warna.
@export var tile_texture: Texture2D
@export var running: bool = true

var _offset: float = 0.0

func _ready() -> void:
	clip_contents = true

func _process(delta: float) -> void:
	if not running:
		return
	_offset = fposmod(_offset + scroll_speed * delta, tile_width * 2.0)
	queue_redraw()

func _draw() -> void:
	var x := _offset - tile_width * 2.0
	if tile_texture != null:
		while x < size.x:
			draw_texture_rect(tile_texture, Rect2(x, 0, tile_width * 2.0, size.y), false)
			x += tile_width * 2.0
		return
	var index := 0
	while x < size.x:
		draw_rect(Rect2(x, 0, tile_width, size.y), color_a if index % 2 == 0 else color_b)
		x += tile_width
		index += 1
	draw_rect(Rect2(0, 0, size.x, 2), border_color)
	draw_rect(Rect2(0, size.y - 2, size.x, 2), border_color)
