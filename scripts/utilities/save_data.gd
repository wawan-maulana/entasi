class_name SaveData
extends RefCounted
## Penyimpanan sederhana (rekor skor) di user://save.cfg.

const PATH := "user://save.cfg"

static func get_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return 0
	return int(cfg.get_value("score", "best", 0))

## Simpan jika skor lebih tinggi dari rekor. Mengembalikan true jika rekor baru.
static func submit_score(score: int) -> bool:
	if score <= get_best():
		return false
	var cfg := ConfigFile.new()
	cfg.set_value("score", "best", score)
	cfg.save(PATH)
	return true
