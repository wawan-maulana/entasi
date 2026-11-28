class_name MinigameBase
extends Control
## Kelas dasar semua minigame. Untuk membuat minigame baru:
##  1. Buat scene (root Control) dan susun tampilannya dari NODE di editor.
##  2. Pasang script yang `extends MinigameBase`, ambil node dengan %NamaUnik.
##  3. Isi logika di _start(). Panggil `completed.emit()` saat pemain menang,
##     dan `penalty_requested.emit(detik)` saat pemain salah.

## Pemain menyelesaikan minigame.
signal completed
## Pemain salah: kurangi waktu penjepit sebanyak `seconds`.
signal penalty_requested(seconds: float)

var config: GameConfig

## Dipanggil oleh MonitorScreen setelah scene masuk ke tree.
func setup(game_config: GameConfig) -> void:
	config = game_config
	_start()

## Override di script turunan.
func _start() -> void:
	pass

## Hanya untuk tes otomatis (tests/smoke_test.gd): menyelesaikan minigame tanpa input pemain.
func debug_solve() -> void:
	pass

func _sfx(sfx_name: String) -> void:
	AudioManager.play_sfx(sfx_name)
