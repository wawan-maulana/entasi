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

## 3. Prinsip: semuanya adalah NODE yang bisa diedit di editor
Tidak ada scene yang hanya berisi script. Setiap tampilan, tombol, label, panel, ikon, dan suara adalah
node sungguhan di scene. Buka scene, klik node, ubah di Inspector. Gaya (warna, bingkai, sudut) adalah
`StyleBox` yang bisa diedit atau diganti dengan `StyleBoxTexture` (gambar sendiri). Script hanya mengambil
node-node itu dan menjalankan logikanya.

## 4. Struktur folder
```
project.godot, default_bus_layout.tres   Pengaturan project, Input Map, bus audio (Master/Music/SFX/Voice)
scenes/
  main/      main_menu.tscn (scene awal), audio_manager.tscn (autoload, berisi node suara)
  gameplay/  game.tscn (scene permainan), factory_view.tscn (jalur pabrik)
  objects/   mutant.tscn (satu hewan di ban)
  ui/        hud, monitor, pause_menu, game_over, settings_panel, legend_item
  minigames/ minigame_dna/anatomy/rhythm/alchemy/terminal.tscn
             + komponen: dna_row, recipe_badge, terminal_slot
scripts/     (mengikuti struktur scenes/)  data/ managers/ gameplay/ objects/ ui/ minigames/ utilities/
assets/      sprites/ (mutants, factory, ui, chicken.png), backgrounds/, fonts/, icons/
audio/       sfx/ (WAV placeholder), music/, voice/
data/resources/  game_config.tres, ui_theme.tres, mutants/*.tres
tests/       smoke_test.* dan screenshot.* (opsional)
```

## 5. Cara mengganti VISUAL (semua lewat node / Inspector)
| Yang diganti | Di mana | Cara |
|---|---|---|
| Sprite tiap mutan | `data/resources/mutants/mutant_xxx.tres` | Properti `Sprite` (atau timpa PNG di `assets/sprites/mutants/`) |
| Sprite ayam murni | `data/resources/game_config.tres` | `Chicken Sprite` |
| Ikon Inkubator / Pintu Kirim | `scenes/gameplay/factory_view.tscn` | Node `Incubator/Box/Icon` dan `Dispatch/Box/Icon` > `Texture` |
| Gambar ban berjalan | `factory_view.tscn` > node `Belt` | `Tile Texture` (lebar gambar = `Tile Width` x 2). Kosongkan untuk ban dua-warna |
| Background | `game.tscn` & `main_menu.tscn` > node `Background` | `Texture` (1280x720) |
| Logo | node `Logo` di `hud.tscn` & `main_menu.tscn` | `Texture` |
| Ikon nyawa | `hud.tscn` | Root `Hud` > `Heart Full / Heart Empty`; node `LivesBox/Heart1..3` untuk tata letak |
| Gaya label mutan / ayam | `mutant.tscn` root | `Mutant Tag Style`, `Chicken Tag Style`, warna teksnya |
| Gaya banner pesan | `hud.tscn` root | `Toast Info/Success/Danger Style` + warna |
| Teks & warna status mesin, tombol "siap" | `factory_view.tscn` root | grup `Teks Status Mesin`, `Warna Status Mesin`, `Tombol Akses Monitor` |
| Tampilan monitor / layar CRT | `monitor.tscn` | Node `Frame`, `CrtPanel` (StyleBox), `ClampBar`; root: `Error Flash Color` |
| Tampilan tiap minigame | `scenes/minigames/*.tscn` | Edit node langsung (lihat bagian 6) |
| Menu, Pause, Game Over, Pengaturan | `scenes/main/`, `scenes/ui/` | Edit node / teks / warna langsung |
| Semua tombol, panel, slider, font | `data/resources/ui_theme.tres` | Editor Theme. Font: `Default Font` (taruh .ttf di `assets/fonts/`) |

Catatan: game asli memakai emoji; di sini diganti sprite placeholder karena font bawaan Godot tidak memuat emoji.


### Elemen yang sebelumnya blok warna / kode - kini punya slot gambar
| Elemen | Node | Cara ganti |
|---|---|---|
| Marker target DNA | `dna_row.tscn` > `Marker` | `TextureRect`: ganti `Texture`; warna = `Self Modulate` |
| Zona hijau & jarum Pulse Zap | `minigame_rhythm.tscn` > `Zone`, `Needle` | sama (ukuran/posisi diatur script) |
| Panah terminal | node `Icon` (ArrowIcon) di `terminal_slot.tscn` & tombol panah | properti `Texture` (gambar MENGHADAP ATAS; diputar otomatis) |
| Titik status mesin, titik merah monitor | `StatusDot`, `RedDot` | `Texture` + `Self Modulate` |
| Latar gelap overlay (monitor, pause, game over, pengaturan) | node `Dim` | `Texture` + `Self Modulate` |
| Layar fade antar scene | `scene_transition.tscn` > `Fade` | `Texture` + `Self Modulate` |
| Vignette & kilatan merah saat kena | `game.tscn` > `Vignette`, `DamageFlash` | `Texture` (assets/ui/vignette.png) |
| Garis scanline layar CRT | `monitor.tscn` > `CrtPanel/Scanlines` | `Texture` (kosongkan = tanpa scanline) |
| Bayangan hewan | `mutant.tscn` > `Shadow` | `Texture` |
| Debu melayang | node `AmbientDust` (game & menu) | CPUParticles2D: `Texture`, jumlah, warna |

### Tekstur UI (nine-patch) - ganti file = ganti tampilan seluruh UI
Folder `assets/ui/`: `button_normal/hover/pressed/disabled/focus.png`, `panel_container.png`, `panel_dark.png`,
`progress_bg/fill.png`, `slider_track/fill/grabber.png`. Semuanya dipakai oleh `data/resources/ui_theme.tres`
sebagai `StyleBoxTexture` (margin potong diatur di editor Theme). Timpa PNG-nya dengan gambar Anda (ukuran bebas,
sesuaikan *Texture Margin*).

### Efek partikel (scene BurstFx, semua node CPUParticles2D)
`scenes/effects/fx_success.tscn` (mutan berhasil), `fx_spawn.tscn` (mutan muncul), `fx_dispatch.tscn` (ayam terkirim),
`fx_hit.tscn` (mutan lolos). Ubah `Texture` (assets/particles/), warna (`Color Ramp`), jumlah, kecepatan, gravitasi
di Inspector. Teks melayang ("+1", "-1 NYAWA"): `scenes/ui/floating_text.tscn` (font, ukuran, outline).

### Teks yang tampil saat bermain
Semua pesan banner & teks melayang kini properti export di node root `Game` (`game.tscn`): grup `Pesan Banner` dan
`Teks Melayang`. Format SUBJEK monitor: `monitor.tscn` > root > `Subject Format`.

## 6. Isi tiap minigame (semua node, bisa diubah / ditambah)
- **DNA** (`minigame_dna.tscn`): node `Rows` berisi `DnaRow`. Duplikat `DnaRow` untuk menambah slider; ubah
  properti `Title`, `Value Format`, `Target Min/Max`. Marker kuning, panel, dan label = node di `dna_row.tscn`.
- **Anatomy** (`minigame_anatomy.tscn`): `MutantButtons` dan `ChickenButtons` berisi Button. Ganti teks, tambah, atau
  hapus tombol sesuka Anda. Teks akhiran (`[CABUT]`, dst.) ada di properti root.
- **Pulse Zap** (`minigame_rhythm.tscn`): node `Bar`, `Zone`, `Needle`, `FireButton`, `CounterLabel` (warna/ukuran bebas).
  Posisi zona & kecepatan jarum dari `game_config.tres`.
- **Serum Mix** (`minigame_alchemy.tscn`): `Chemicals` berisi `ChemicalButton` (properti `Chemical Id`, `Chemical Name`;
  warna di Theme Overrides). Duplikat tombol untuk menambah cairan. Lencana resep memakai `recipe_badge.tscn`.
- **DOS Terminal** (`minigame_terminal.tscn`): `Pad` berisi `ArrowButton` (properti `Action` = aksi Input Map; anak node `Icon`
  mengatur arah panah). Kotak urutan memakai `terminal_slot.tscn` (3 gaya: menunggu / aktif / selesai).

## 7. Cara mengganti AUDIO (semua lewat node)
Buka `scenes/main/audio_manager.tscn`. Isinya node `AudioStreamPlayer`:
```
AudioManager
  Music/  Menu, Game          <- musik latar (loop otomatis), placeholder chiptune
  Sfx/    Click, Zap, Error, Success, Spawn,
          UiHover, UiClick, Whoosh, Tick, GameOver, Start, Coin   <- efek suara (WAV placeholder)
  Voice/  Narrator            <- slot suara (kosong)
```
- **Ganti suara:** klik node-nya > seret file (.wav/.ogg/.mp3) ke `Stream`. Volume, pitch, dan bus bisa diatur di node yang sama.
- **Tambah suara baru:** Duplicate node, beri nama baru, ganti `Stream`, lalu panggil `AudioManager.play_sfx("NamaBaru")`.
- **Nama node = kunci** (tidak peka huruf besar/kecil). Kunci yang dipakai game: SFX `click, zap, error, success, spawn`;
  `uihover, uiclick` (otomatis di semua tombol), `whoosh` (monitor buka/tutup), `tick` (waktu hampir habis),
  `coin` (+skor), `game_over`, `start`; musik `menu, game`. Garis bawah diabaikan ("game_over" = "GameOver").
  Node tanpa Stream = diam (aman).
- Musik diulang otomatis oleh script (tidak perlu mengatur Loop di Import).
- Dari kode: `AudioManager.play_sfx("click")`, `play_music("game")`, `stop_music()`, `play_voice("narrator")`.
- Volume Master/Music/SFX diatur lewat menu Pengaturan dan tersimpan di `user://audio_settings.cfg`.

## 8. Cara memodifikasi gameplay
Buka **`data/resources/game_config.tres`** dan ubah lewat Inspector: nyawa, skor, jeda & percepatan spawn, kecepatan ban,
posisi zona mesin / pintu, lama penjepit, penalti salah, toleransi DNA, jumlah tembakan, panjang resep / urutan, dan
daftar jenis mutan (`Mutant Types`).

## 9. Menambah mutan, minigame, atau tingkat kesulitan
Game asli tidak punya level terpisah (kesulitan naik lewat skor).
- **Mutan baru (minigame yang ada):** Duplicate salah satu `data/resources/mutants/*.tres`, ubah nama/sprite, tambahkan ke
  `Mutant Types` di `game_config.tres`.
- **Minigame baru:** buat scene root `Control` dan susun tampilannya dari node; pasang script `extends MinigameBase`
  (ambil node dengan `%NamaUnik`, isi `_start()`, panggil `completed.emit()` / `penalty_requested.emit(detik)`). Buat `MutantType`
  yang menunjuk scene itu.
- **Tingkat kesulitan:** Duplicate `game_config.tres` (mis. `config_hard.tres`) lalu tunjuk dari node root `Game` > `Config`.

## 10. Daftar file yang paling sering diubah
1. `data/resources/game_config.tres` - keseimbangan game
2. `data/resources/mutants/*.tres` - data & sprite mutan
3. `scenes/main/audio_manager.tscn` - semua audio (node)
4. `data/resources/ui_theme.tres` - tampilan UI umum
5. `scenes/minigames/*.tscn` - tampilan minigame
6. `scripts/gameplay/game_controller.gd` - aturan inti
7. Project Settings > Input Map - kontrol


## 13. Juice (rasa "polish") - dan cara menyetelnya
| Efek | Di mana diatur |
|---|---|
| Hewan: pop saat muncul, goyang/squash saat berjalan, bayangan, kilat + lompat saat jadi ayam, mengecil saat terkirim | `mutant.tscn` root (grup `Animasi Jalan`, `Animasi Lain`) |
| Getar layar, hit stop, kilatan merah, partikel, teks melayang saat sukses / kehilangan nyawa | `game.tscn` root > `Kekuatan Juice`, `Efek Partikel` |
| Skor membesar saat naik, hati pecah + goyang saat nyawa hilang, banner pop | `hud.tscn` (kode: `scripts/ui/hud.gd`) |
| Monitor: buka/tutup dengan zoom + fade + "whoosh", bar waktu berkedip merah + "tick" saat hampir habis, goyang saat salah | `monitor.tscn` root (`Animasi`, `Peringatan Waktu`) |
| Mesin berguncang saat memproses, berdenyut saat siap; Inkubator & Pintu Kirim memantul | `factory_view.tscn` root |
| Tombol: membesar saat disorot, menciut saat ditekan, suara hover/klik | autoload `UiJuice` (konstanta di atas `scripts/managers/ui_juice.gd`) |
| Transisi fade antar scene | autoload `SceneTransition` (`fade_time`) |
| Menu: animasi masuk berurutan, logo bergoyang, rekor skor | `main_menu.tscn` root (`Animasi`) |
| Game Over: panel pop, skor hitung naik, "REKOR BARU!" | `game_over.tscn` |
| Minigame: pop saat benar, goyang saat salah | masing-masing script `minigame_*.gd` |
Semua efek memakai fungsi di `scripts/utilities/juice.gd` (`Juice.pop`, `wobble`, `flash`, `shake`, `pop_in`, `count_up`).
Rekor skor disimpan di `user://save.cfg`.

## 11. Perbedaan dengan game HTML original
- Emoji diganti sprite placeholder; font VT323 tidak disertakan (lihat bagian 6).
- Ditambahkan: Main Menu, Pause Menu, Pengaturan volume, rekor skor, tombol WASD & Spasi, ikon hati bergambar, serta seluruh lapisan juice (bagian 13), SFX UI, dan musik latar placeholder.
- Perilaku inti (alur, skor, nyawa, 5 minigame, penalti, percepatan) mengikuti original. Zona hijau Pulse Zap & kecepatan jarum diturunkan dari angka original (per-frame 60 FPS -> per-detik).
- Tidak ada layar Victory karena game asli tidak punya kondisi menang.

## 12. Tes otomatis (opsional)
```
godot --headless --path . res://tests/smoke_test.tscn
```
Memeriksa Input Map, pemuatan scene/resource, audio, alur menu, tiap minigame (jalur salah & benar),
skor, nyawa, game over, timeout penjepit, pause, restart. Hasil saat dibuat: 147 pemeriksaan, 0 gagal (termasuk audit scene kosong, slot gambar, autoload, FX, dan musik) (Godot 4.3, headless).
`tests/screenshot.tscn` mengambil screenshot tiap layar (butuh tampilan/xvfb). `minigame_*.gd` punya fungsi
`debug_solve()` yang hanya dipakai tes.
