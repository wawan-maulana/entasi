# Back to Basic: Chicken Restorer (Godot 4)

Konversi prototipe game HTML/JS "Back to Basic: Chicken Restorer" ke project **Godot 4** (GDScript).

**Inti game:** mutan keluar dari Inkubator (kiri) dan berjalan di ban berjalan. Saat mutan berada di
zona Mesin De-Mutasi (tengah), buka monitor dan selesaikan salah satu dari **5 minigame** untuk
mengubahnya jadi ayam murni. Ayam yang sampai Pintu Kirim (kanan) = +1 skor. Mutan yang lolos =
-1 nyawa (3 nyawa). Makin tinggi skor, ban makin cepat dan mutan makin sering muncul.

## 1. Cara membuka dan menjalankan
1. Pasang **Godot 4.3 atau lebih baru** (versi "Standard", bukan .NET) dari https://godotengine.org.
2. Ekstrak ZIP, buka Godot > **Import** > pilih file `project.godot` di folder ini.
3. Pertama kali dibuka, Godot mengimpor aset (beberapa detik). Tekan **F5** untuk bermain.
4. Renderer: *GL Compatibility* (jalan di hampir semua perangkat, termasuk export Web).

## 2. Kontrol (bisa diubah di Project > Project Settings > Input Map)
| Aksi Input Map | Tombol | Fungsi |
|---|---|---|
| `interact` | Spasi / Enter | Buka monitor; tembak di minigame Pulse Zap |
| `cancel` | Esc | Tutup monitor; jika monitor tertutup = pause |
| `pause_game` | P | Pause / lanjut |
| `move_up/down/left/right` | Panah atau WASD | Minigame DOS Terminal |

Semua tombol juga bisa diklik dengan mouse / disentuh.

## 3. Struktur folder
```
project.godot            Pengaturan project, Input Map, Autoload
scenes/
  main/    main_menu.tscn (scene awal), audio_manager.tscn (autoload)
  gameplay/ game.tscn (scene utama permainan), factory_view.tscn (jalur pabrik)
  objects/ mutant.tscn (satu hewan di ban)
  ui/      hud, monitor, pause_menu, game_over, settings_panel
  minigames/ minigame_dna / anatomy / rhythm / alchemy / terminal .tscn
scripts/   (script GDScript, struktur folder mengikuti scenes/)
  data/        mutant_type.gd, game_config.gd, audio_library.gd  (definisi Resource)
  managers/    audio_manager.gd
  gameplay/    game_controller.gd, factory_view.gd
  objects/     mutant_entity.gd, conveyor_belt.gd
  ui/          hud.gd, monitor_screen.gd, pause_menu.gd, ...
  minigames/   minigame_base.gd + 5 minigame
  utilities/   ui_util.gd, arrow_icon.gd
assets/        sprites/ (mutants, factory, ui, chicken.png), backgrounds/, fonts/, icons/
audio/         sfx/ (WAV), music/ (kosong), voice/ (kosong)
data/resources/ game_config.tres, audio_library.tres, ui_theme.tres, mutants/*.tres
tools/         build_project.gd (pembuat ulang scene, opsional)
tests/         smoke_test.* dan screenshot.* (tes otomatis, opsional)
```

## 4. Fungsi scene penting
- **main_menu.tscn** - menu utama: Mulai Shift, Pengaturan, Keluar.
- **game.tscn** - scene permainan: gabungan HUD + FactoryView + Monitor + Pause + Game Over, dikendalikan `GameController`.
- **factory_view.tscn** - tampilan Inkubator, Mesin (tombol AKSES MONITOR), Pintu Kirim, ban berjalan. Hanya tampilan.
- **mutant.tscn** - satu hewan (sprite + label). Berubah jadi ayam lewat `become_chicken()`.
- **monitor.tscn** - layar minigame + timer penjepit (12 dtk). Memuat scene minigame sesuai jenis mutan.
- **hud.tscn** - skor, nyawa (ikon hati), tombol SFX & Pause, banner pesan.
- **pause_menu / game_over / settings_panel** - menu overlay.

## 5. Script penting
| Script | Peran |
|---|---|
| `game_controller.gd` | Aturan game: spawn, gerak, skor, nyawa, buka/tutup monitor, pause |
| `monitor_screen.gd` | Timer penjepit, memuat minigame, penalti waktu |
| `minigame_base.gd` | Kelas induk minigame (`completed`, `penalty_requested`) |
| `audio_manager.gd` | Autoload audio: `play_sfx`, `play_music`, `stop_music`, volume |
| `game_config.gd` | Semua angka keseimbangan (Resource) |
| `mutant_type.gd` | Data 1 jenis mutan (Resource) |

## 6. Cara mengganti aset (gambar)
Logika game tidak terikat nama file - semua gambar dipasang lewat Inspector.
| Yang diganti | File placeholder | Cara |
|---|---|---|
| Sprite tiap mutan | `assets/sprites/mutants/mutant_*.png` (64x64) | Timpa file PNG (nama sama), **atau** buka `data/resources/mutants/mutant_xxx.tres` > properti `Sprite` |
| Sprite ayam murni | `assets/sprites/chicken.png` | Buka `data/resources/game_config.tres` > `Chicken Sprite` |
| Ikon Inkubator / Pintu Kirim | `assets/sprites/factory/*.png` | Buka `scenes/gameplay/factory_view.tscn` > pilih node `Icon` di Incubator / Dispatch > `Texture` |
| Ikon nyawa | `assets/sprites/ui/heart_full.png`, `heart_empty.png` | Buka `scenes/ui/hud.tscn` > node root `Hud` > `Heart Full / Heart Empty` |
| Logo | `assets/sprites/ui/logo.png` | Node `Logo` di `hud.tscn` dan `main_menu.tscn` |
| Background | `assets/backgrounds/factory_bg.png` (1280x720) | Node `Background` di `game.tscn` dan `main_menu.tscn` |
| Gambar ban berjalan | (digambar kode) | Node `Belt` di `factory_view.tscn` > `Tile Texture` |
| Font | `assets/fonts/` (kosong) | Buka `data/resources/ui_theme.tres` > `Default Font`. Game asli memakai VT323 (Google Fonts, gratis) - unduh lalu pasang di sini |
| Warna / gaya tombol & panel | - | Edit `data/resources/ui_theme.tres` di editor Theme |

Format: PNG dengan transparansi. Godot memakai filter *nearest* (pixel art tajam) - ubah di
Project Settings > Rendering > Textures > Default Texture Filter bila memakai gambar halus.
Catatan: game asli memakai emoji; di sini diganti sprite placeholder karena font bawaan Godot tidak memuat emoji.

## 7. Cara mengganti audio
Game asli membuat suara sintetis dengan Tone.js (tanpa file). Di sini nada yang sama dibuat
menjadi WAV placeholder di `audio/sfx/`.
1. Taruh file audio Anda (.wav / .ogg / .mp3) di `audio/sfx/`, `audio/music/` atau `audio/voice/`.
2. Buka `data/resources/audio_library.tres` di Inspector.
3. Pada `Sfx` / `Music` / `Voice` (Dictionary) ganti isi nilai kunci, atau tambah kunci baru.
   - SFX yang dipakai game: `click`, `zap`, `error`, `success`, `spawn`
   - Musik yang dipakai: `menu`, `game` (kosong = diam; **isi untuk menambahkan musik latar**, aktifkan *Loop* di tab Import untuk file musik)
4. Dari kode: `AudioManager.play_sfx("nama")`, `AudioManager.play_music("nama")`, `AudioManager.stop_music()`.
Kunci yang tidak ada aman (tidak error, tidak ada suara). Volume Master/Music/SFX diatur di menu
Pengaturan dan tersimpan di `user://audio_settings.cfg`.

## 8. Cara memodifikasi gameplay
Buka **`data/resources/game_config.tres`** dan ubah lewat Inspector (tanpa menyentuh kode):
- Nyawa awal, skor per ayam
- Jeda spawn awal, interval spawn, percepatan spawn per skor
- Kecepatan ban dan tambahan per skor; lokasi zona mesin & pintu kirim (persen lebar ban)
- Lama penjepit mesin, penalti waktu tiap minigame
- Toleransi DNA, jumlah tembakan Pulse Zap, kecepatan jarum, panjang resep serum, panjang urutan terminal
- Daftar jenis mutan (`Mutant Types`)

Isi minigame tertentu (nama slider DNA, nama organ, daftar cairan) ada di bagian `@export`/`const`
paling atas script `scripts/minigames/minigame_*.gd`.

## 9. Menambah level, mutan, atau minigame
Game asli tidak memiliki level terpisah; kesulitan naik otomatis lewat skor (diatur di `game_config.tres`).
Untuk menambah variasi:
- **Mutan baru dengan minigame yang sudah ada:** di `data/resources/mutants/` klik kanan > Duplicate salah satu `.tres`,
  ubah nama/sprite, lalu tambahkan ke `Mutant Types` di `game_config.tres`.
- **Minigame baru:**
  1. Buat script `extends MinigameBase` (lihat `minigame_base.gd` untuk contoh singkat). Bangun UI di `_start()`.
  2. Panggil `completed.emit()` saat menang, `penalty_requested.emit(detik)` saat salah.
  3. Buat scene dengan root `Control` + script itu di `scenes/minigames/`.
  4. Buat `MutantType` baru, isi `Minigame Scene`, tambahkan ke `game_config.tres`.
- **Level / tingkat kesulitan:** buat salinan `game_config.tres` (mis. `config_hard.tres`) lalu tunjuk dari node root `Game` > `Config`.
- **Kondisi menang:** game asli tidak punya (endless). Tambahkan cek skor di `_move_entities()` pada `game_controller.gd`.

## 10. Daftar file yang paling sering diubah
1. `data/resources/game_config.tres` - keseimbangan game
2. `data/resources/mutants/*.tres` - data & sprite mutan
3. `data/resources/audio_library.tres` - semua audio
4. `data/resources/ui_theme.tres` - tampilan UI
5. `scripts/minigames/minigame_*.gd` - isi minigame
6. `scripts/gameplay/game_controller.gd` - aturan inti
7. Project Settings > Input Map - kontrol

## 11. Perbedaan dengan game HTML original
- Emoji diganti sprite placeholder; font VT323 tidak disertakan (lihat bagian 6).
- Ditambahkan: Main Menu, Pause Menu, Pengaturan volume, tombol WASD & Spasi di minigame, ikon hati bergambar.
- Perilaku inti (alur, skor, nyawa, 5 minigame, penalti, percepatan) mengikuti original. Zona hijau Pulse Zap & kecepatan jarum diturunkan dari angka original (per-frame 60 FPS -> per-detik).
- Tidak ada layar Victory karena game asli tidak punya kondisi menang.

## 12. Tes otomatis (opsional)
```
godot --headless --path . res://tests/smoke_test.tscn
```
Memeriksa Input Map, pemuatan scene/resource, audio, alur menu, tiap minigame (jalur salah & benar),
skor, nyawa, game over, timeout penjepit, pause, restart. Hasil saat dibuat: 94 pemeriksaan, 0 gagal (Godot 4.3, headless).
`tests/screenshot.tscn` mengambil screenshot tiap layar (butuh tampilan/xvfb). `minigame_*.gd` punya fungsi
`debug_solve()` yang hanya dipakai tes.
`tools/build_project.gd` membuat ulang semua scene/resource (lihat komentar di dalamnya) - tidak perlu untuk pemakaian normal.
