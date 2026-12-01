class_name GameConfig
extends Resource
## Semua angka keseimbangan (balancing) game ada di sini.
## Buka data/resources/game_config.tres lalu ubah lewat Inspector - tanpa menyentuh kode.

@export_group("Nyawa & Skor")
@export var starting_lives: int = 3
@export var score_per_chicken: int = 1

@export_group("Spawn Mutan (detik)")
## Jeda sebelum mutan pertama muncul setelah shift dimulai.
@export var first_spawn_delay_sec: float = 2.0
@export var spawn_interval_start_sec: float = 5.5
@export var spawn_interval_min_sec: float = 3.0
## Setiap 1 skor, interval spawn berkurang sebanyak ini.
@export var spawn_interval_reduction_per_score_sec: float = 0.15

@export_group("Ban Berjalan (posisi dalam persen lebar ban)")
## Kecepatan dasar, dalam persen lebar ban per detik.
@export var belt_speed_base: float = 7.5
## Tambahan kecepatan untuk tiap 1 skor.
@export var belt_speed_per_score: float = 0.25
@export var spawn_x: float = 12.0
@export var machine_zone_min: float = 37.0
@export var machine_zone_max: float = 63.0
## Hewan yang melewati posisi ini dianggap sampai di Pintu Kirim.
@export var dispatch_x: float = 88.0

@export_group("Monitor")
## Lama penjepit mesin (detik) sebelum mutan terlepas.
@export var clamp_time_sec: float = 12.0

@export_group("Penalti Waktu Salah (detik)")
@export var penalty_dna_sec: float = 1.5
@export var penalty_rhythm_sec: float = 1.2
@export var penalty_alchemy_sec: float = 1.5
@export var penalty_terminal_sec: float = 1.0

@export_group("Pengaturan Minigame")
@export var dna_tolerance: int = 8
@export var rhythm_required_hits: int = 3
## Kecepatan jarum (persen/detik) dan tambahan per hit berhasil.
@export var rhythm_needle_speed_base: float = 108.0
@export var rhythm_needle_speed_per_hit: float = 27.0
@export var rhythm_zone_start: float = 38.0
@export var rhythm_zone_end: float = 62.0
@export var alchemy_recipe_length: int = 4
@export var terminal_sequence_length: int = 5

@export_group("Hasil Restorasi")
@export var chicken_sprite: Texture2D
@export var chicken_label: String = "AYAM MURNI"

@export_group("Daftar Mutan")
## Tambah / hapus jenis mutan di sini. Urutan menentukan urutan legenda.
@export var mutant_types: Array[MutantType] = []
