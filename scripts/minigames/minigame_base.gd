class_name MinigameBase
extends Control
## Kelas dasar semua minigame. Untuk membuat minigame baru:
##  1. Buat script baru yang `extends MinigameBase`.
##  2. Isi UI di fungsi _start() (bisa lewat kode, atau susun node di scene).
##  3. Panggil `completed.emit()` saat pemain menang,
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

func _make_label(text: String, size_px: int = 16, color: Color = Color("#a7f3d0")) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	return label

func _make_button(text: String, size_px: int = 16) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", size_px)
	return button
