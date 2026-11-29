class_name Juice
extends RefCounted
## Kumpulan efek "juicy" siap pakai (berbasis Tween). Semua fungsi static:
##   Juice.pop(node)      - membesar sebentar lalu kembali (memantul)
##   Juice.wobble(node)   - bergoyang kiri-kanan (tanda salah / terkejut)
##   Juice.flash(node)    - berkedip terang lalu normal
##   Juice.shake(node)    - bergetar (posisi)
##   Juice.pop_in(node)   - muncul: membesar + fade in
## Parameter `node` bisa Control atau Node2D. Mengubah angka di sini = mengubah rasa seluruh game.

static func _tween(node, key: String) -> Tween:
	var meta_key := "_juice_" + key
	if node.has_meta(meta_key):
		var old = node.get_meta(meta_key)
		if old is Tween and old.is_valid():
			old.kill()
	var tw: Tween = node.create_tween()
	node.set_meta(meta_key, tw)
	return tw

static func _center(node) -> void:
	if node is Control:
		node.pivot_offset = node.size * 0.5

static func pop(node, amount: float = 1.25, time: float = 0.3) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	_center(node)
	var tw := _tween(node, "pop")
	node.scale = Vector2.ONE
	tw.tween_property(node, "scale", Vector2.ONE * amount, time * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE, time * 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

static func wobble(node, degrees: float = 4.0, time: float = 0.35) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	_center(node)
	var tw := _tween(node, "wobble")
	var angle := deg_to_rad(degrees)
	for factor in [1.0, -1.0, 0.6, -0.6, 0.0]:
		tw.tween_property(node, "rotation", angle * factor, time / 5.0)

static func flash(node, color: Color = Color(2.2, 2.2, 2.2, 1.0), time: float = 0.3) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	var tw := _tween(node, "flash")
	node.modulate = color
	tw.tween_property(node, "modulate", Color.WHITE, time)

static func shake(node, strength: float = 8.0, time: float = 0.3) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	var origin: Vector2 = node.get_meta("_shake_origin") if node.has_meta("_shake_origin") else node.position
	node.set_meta("_shake_origin", origin)
	var tw := _tween(node, "shake")
	var steps := 6
	for i in steps:
		var falloff := 1.0 - float(i) / float(steps)
		var offset := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength * falloff
		tw.tween_property(node, "position", origin + offset, time / float(steps))
	tw.tween_property(node, "position", origin, 0.03)

static func pop_in(node, time: float = 0.3, from_scale: float = 0.85) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	_center(node)
	var tw := _tween(node, "popin")
	node.modulate.a = 0.0
	node.scale = Vector2.ONE * from_scale
	tw.set_parallel(true)
	tw.tween_property(node, "modulate:a", 1.0, time * 0.7)
	tw.tween_property(node, "scale", Vector2.ONE, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Hitung angka dari -> ke pada sebuah Label (mis. skor akhir).
static func count_up(label: Label, from_value: int, to_value: int, time: float = 0.8, format: String = "%d") -> void:
	if not is_instance_valid(label) or not label.is_inside_tree():
		label.text = format % to_value
		return
	var tw := _tween(label, "count")
	tw.tween_method(func(v: float) -> void: label.text = format % int(round(v)), float(from_value), float(to_value), time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
