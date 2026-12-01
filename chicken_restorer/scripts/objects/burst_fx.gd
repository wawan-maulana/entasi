class_name BurstFx
extends CPUParticles2D
## Efek ledakan partikel sekali jalan. Semua tampilannya (tekstur, warna, jumlah, kecepatan,
## gravitasi) diatur di Inspector node ini. Otomatis dihapus setelah selesai.

func _ready() -> void:
	one_shot = true
	emitting = true
	get_tree().create_timer(lifetime * 2.0 + 0.2).timeout.connect(queue_free)
