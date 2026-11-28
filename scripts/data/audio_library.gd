class_name AudioLibrary
extends Resource
## Daftar semua audio game. Ganti / tambah audio cukup lewat Inspector
## (data/resources/audio_library.tres) - kunci (nama) dipakai oleh kode, file bebas diganti.

## Musik latar. Kunci yang dipakai game: "menu", "game". Boleh kosong.
@export var music: Dictionary = {}
## Efek suara. Kunci yang dipakai game: "click", "zap", "error", "success", "spawn".
@export var sfx: Dictionary = {}
## Suara karakter / narator (belum dipakai game, disediakan untuk pengembangan).
@export var voice: Dictionary = {}
