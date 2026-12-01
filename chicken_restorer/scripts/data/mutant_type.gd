class_name MutantType
extends Resource
## Data satu jenis mutan. Setiap jenis terhubung ke SATU minigame.
## Buat jenis baru: Klik kanan folder data/resources/mutants > New Resource > MutantType.

## ID singkat, tampil di label atas hewan (mis. "dna").
@export var id: String = "dna"
## Nama lengkap mutan (muncul di pesan dan di monitor).
@export var display_name: String = "Ayam Gelombang Ganda"
## Judul modul di legenda bawah layar (mis. "1. DNA TUNING").
@export var module_name: String = "1. DNA TUNING"
## Petunjuk singkat di legenda bawah layar.
@export var module_hint: String = "Sejajarkan slider frekuensi ke wujud ayam."
## Judul minigame di dalam monitor.
@export var minigame_title: String = "MODUL 01: DNA FREQUENCY TUNING"
## Deskripsi minigame di dalam monitor.
@export var minigame_description: String = "Sejajarkan seluruh tuas genetik ke zona hijau!"
## Scene minigame (harus memakai script turunan MinigameBase).
@export var minigame_scene: PackedScene
## Gambar mutan di ban berjalan (ganti dengan sprite buatan sendiri).
@export var sprite: Texture2D
## Warna aksen untuk legenda.
@export var accent_color: Color = Color("#34d399")
