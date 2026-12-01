extends Node
## Tes otomatis headless (tanpa tampilan). Menjalankan logika game dan mencetak PASS/FAIL.
##   godot --headless --path . res://tests/smoke_test.tscn
## Catatan: tes ini memeriksa LOGIKA & wiring scene, bukan tampilan visual / rasa bermain.

var _fails: int = 0
var _checks: int = 0

func _ready() -> void:
	_run()

func _check(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("  PASS  ", label)
	else:
		_fails += 1
		print("  FAIL  ", label)

func _frames(n: int = 2) -> void:
	for i in n:
		await get_tree().process_frame

func _action_event(action: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	return ev

func _place(game: GameController, type: MutantType, x: float) -> MutantEntity:
	var e := game.mutant_scene.instantiate() as MutantEntity
	game._factory.add_entity(e)
	e.setup(type)
	e.x_percent = x
	game._factory.place_entity(e, x)
	game._entities.append(e)
	return e

func _run() -> void:
	await _frames(1) # tunggu tree selesai menyiapkan node sebelum menambah child
	print("== 1. Input Map")
	for action in ["move_up", "move_down", "move_left", "move_right", "interact", "cancel", "pause_game"]:
		_check(InputMap.has_action(action), "action '%s' terdaftar" % action)

	print("== 2. Semua scene & resource termuat")
	var paths := [
		"res://scenes/main/main_menu.tscn", "res://scenes/main/audio_manager.tscn", "res://scenes/gameplay/game.tscn",
		"res://scenes/gameplay/factory_view.tscn", "res://scenes/objects/mutant.tscn", "res://scenes/ui/hud.tscn",
		"res://scenes/ui/monitor.tscn", "res://scenes/ui/pause_menu.tscn", "res://scenes/ui/game_over.tscn",
		"res://scenes/ui/settings_panel.tscn", "res://data/resources/game_config.tres",
		"res://data/resources/ui_theme.tres", "res://scenes/ui/legend_item.tscn", "res://scenes/minigames/dna_row.tscn", "res://scenes/ui/floating_text.tscn", "res://scenes/main/scene_transition.tscn", "res://scenes/effects/fx_success.tscn", "res://scenes/effects/fx_spawn.tscn", "res://scenes/effects/fx_dispatch.tscn", "res://scenes/effects/fx_hit.tscn",
		"res://scenes/minigames/minigame_dna.tscn", "res://scenes/minigames/minigame_anatomy.tscn",
		"res://scenes/minigames/minigame_rhythm.tscn", "res://scenes/minigames/minigame_alchemy.tscn",
		"res://scenes/minigames/minigame_terminal.tscn",
	]
	for p in paths:
		_check(ResourceLoader.exists(p) and load(p) != null, "load " + p)

	print("== 2b. Audit: tidak ada scene yang hanya berisi script")
	for dir_path in ["res://scenes/main", "res://scenes/gameplay", "res://scenes/objects", "res://scenes/ui", "res://scenes/minigames", "res://scenes/effects"]:
		for file_name in DirAccess.get_files_at(dir_path):
			if file_name.ends_with(".tscn"):
				var packed := load(dir_path + "/" + file_name) as PackedScene
				var state := packed.get_state()
				var count := state.get_node_count()
				var root_type := String(state.get_node_type(0))
				# "Kosong" = root Control/Node polos tanpa isi. Satu node visual (mis. Label) dianggap isi.
				var is_bare := count < 2 and (root_type == "Control" or root_type == "Node")
				_check(not is_bare, "%s: %d node (root %s)" % [file_name, count, root_type])

	print("== 2c. Autoload & slot gambar")
	_check(get_tree().root.has_node("SceneTransition") and get_tree().root.has_node("UiJuice"), "autoload SceneTransition & UiJuice aktif")
	var checks := {
		"res://scenes/minigames/minigame_rhythm.tscn": ["Zone", "Needle"],
		"res://scenes/minigames/dna_row.tscn": ["Marker"],
		"res://scenes/ui/monitor.tscn": ["RedDot", "Dim"],
		"res://scenes/gameplay/factory_view.tscn": ["StatusDot"],
	}
	for scene_path in checks:
		var inst := (load(scene_path) as PackedScene).instantiate()
		for n in checks[scene_path]:
			var node := inst.find_child(n, true, false)
			_check(node is TextureRect and (node as TextureRect).texture != null, "%s/%s = TextureRect ber-texture" % [scene_path.get_file(), n])
		inst.free()
	var term := (load("res://scenes/minigames/terminal_slot.tscn") as PackedScene).instantiate()
	_check((term.get_node("Icon") as ArrowIcon).texture != null, "ArrowIcon punya texture")
	term.free()

	print("== 3. AudioManager")
	_check(AudioManager != null, "AudioManager autoload")
	for key in ["click", "zap", "error", "success", "spawn"]:
		_check(AudioManager.has_sfx(key), "node sfx '%s' ada dan punya Stream" % key)
	for key in ["ui_hover", "ui_click", "whoosh", "tick", "game_over", "start", "coin"]:
		_check(AudioManager.has_sfx(key), "node sfx baru '%s' punya Stream" % key)
	for key in ["Menu", "Game"]:
		var mp := AudioManager.get_node("Music").get_node(key) as AudioStreamPlayer
		_check(mp.stream != null, "musik '%s' punya Stream" % key)
	for key in ["Menu", "Game"]:
		_check(AudioManager.get_node("Music").get_node_or_null(key) is AudioStreamPlayer, "slot musik '%s' (node) ada" % key)
	for bus in ["Master", "Music", "SFX", "Voice"]:
		_check(AudioServer.get_bus_index(bus) != -1, "bus '%s' ada" % bus)
	AudioManager.set_volume("Music", 0.5)
	_check(absf(AudioManager.get_volume("Music") - 0.5) < 0.02, "set/get volume Music")
	AudioManager.set_volume("Music", 1.0)
	AudioManager.play_sfx("click")
	AudioManager.play_sfx("nama_tidak_ada") # harus aman (tidak crash)
	AudioManager.play_music("tidak_ada")    # slot kosong harus aman
	AudioManager.stop_music()
	_check(true, "play_sfx/play_music dengan kunci kosong tidak crash")

	print("== 4. Main Menu")
	var menu := (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _frames()
	_check(menu.get_node("%StartButton") is Button, "StartButton ada")
	var settings := menu.get_node("%Settings") as SettingsPanel
	settings.open()
	_check(settings.visible, "Settings terbuka")
	settings.close()
	_check(not settings.visible, "Settings tertutup")
	menu.queue_free()
	await _frames()

	print("== 5. Gameplay")
	var game := (load("res://scenes/gameplay/game.tscn") as PackedScene).instantiate() as GameController
	get_tree().root.add_child(game)
	await _frames(3)
	game.hit_stop_time = 0.0 # hit stop memperlambat waktu; dimatikan agar tes deterministik
	var config := game.config
	_check(game._running and game._lives == config.starting_lives, "shift mulai, nyawa = %d" % config.starting_lives)
	_check(config.mutant_types.size() == 5, "5 jenis mutan terdaftar")
	_check(game._legend.get_child_count() == 5, "legenda 5 modul terbentuk")

	# Spawn otomatis
	game._spawn_timer = game._spawn_interval
	await _frames(2)
	_check(game._entities.size() == 1, "spawn otomatis setelah timer penuh")
	_check(game._entities[0].x_percent > config.spawn_x - 0.01, "mutan bergerak ke kanan")
	game._entities[0].queue_free()
	game._entities.clear()

	# Tiap minigame: jalur salah (penalti) lalu jalur benar (menang)
	for type in config.mutant_types:
		print("-- minigame: ", type.id)
		var e := _place(game, type, 50.0)
		await _frames(2)
		_check(game._find_mutant_in_zone() == e, "mutan %s terdeteksi di zona mesin" % type.id)
		game._try_open_monitor()
		await _frames(2)
		_check(game._monitor.is_active() and game._monitor._minigame != null, "monitor terbuka & minigame dimuat")
		var mg := game._monitor._minigame
		var t0: float = game._monitor._time_left
		# jalur salah
		match type.id:
			"dna":
				mg._on_submit()
			"anatomy":
				pass # tidak ada penalti di minigame ini (sesuai game original)
			"rhythm":
				mg._pos = 0.0
				mg._fire()
			"alchemy":
				var wrong := "B" if mg._recipe[0] != "B" else "K"
				mg._on_chemical(wrong)
			"terminal":
				var wrong_action := "move_up" if mg._sequence[0] != "move_up" else "move_down"
				mg._handle_direction(wrong_action)
		if type.id != "anatomy":
			_check(game._monitor._time_left < t0, "jawaban salah mengurangi waktu penjepit")
		_check(game._monitor.is_active(), "monitor tetap terbuka setelah salah")
		# jalur benar
		mg.debug_solve()
		await _frames(2)
		_check(not game._monitor.is_active(), "monitor tertutup setelah menang")
		_check(e.is_chicken, "mutan %s berubah jadi ayam murni" % type.id)
		_check(game._active_entity == null, "active_entity dilepas")
		e.queue_free()
		game._entities.erase(e)

	# Skor: ayam sampai Pintu Kirim
	var chicken_type: MutantType = config.mutant_types[0]
	var c := _place(game, chicken_type, 87.95)
	c.become_chicken(config.chicken_sprite, config.chicken_label)
	await _frames(3)
	_check(game._score == 1, "ayam sampai Pintu Kirim: skor = 1")
	_check((game._hud.get_node("%ScoreLabel") as Label).text == "1", "HUD menampilkan skor")

	# Nyawa: mutan lolos
	var m := _place(game, chicken_type, 87.9)
	await _frames(3)
	_check(game._lives == config.starting_lives - 1, "mutan lolos: nyawa berkurang")
	_check(game._running, "game masih berjalan setelah kehilangan 1 nyawa")

	# Timeout penjepit
	var t := _place(game, chicken_type, 50.0)
	await _frames(2)
	game._try_open_monitor()
	await _frames(2)
	game._monitor._time_left = 0.01
	await _frames(3)
	_check(not game._monitor.is_active(), "penjepit habis: monitor tertutup")
	_check(not t.is_chicken and game._active_entity == null, "penjepit habis: mutan tetap mutan")
	t.queue_free()
	game._entities.erase(t)

	# Pause
	game._toggle_pause()
	_check(get_tree().paused and game._pause_menu.visible, "pause aktif + menu tampil")
	game._toggle_pause()
	_check(not get_tree().paused and not game._pause_menu.visible, "resume menutup menu")

	# Tombol Esc / Spasi lewat Input Map
	var e2 := _place(game, chicken_type, 50.0)
	await _frames(2)
	game._unhandled_input(_action_event("interact"))
	await _frames(2)
	_check(game._monitor.is_active(), "aksi 'interact' membuka monitor")
	game._unhandled_input(_action_event("cancel"))
	await _frames(2)
	_check(not game._monitor.is_active(), "aksi 'cancel' menutup monitor")
	e2.queue_free()
	game._entities.erase(e2)

	# Game over
	for i in config.starting_lives:
		_place(game, chicken_type, 87.9)
		await _frames(2)
	_check(not game._running, "nyawa habis: game berhenti")
	_check(game._game_over.visible, "layar Game Over tampil")
	await get_tree().create_timer(0.5).timeout # tunggu animasi hitung naik
	_check((game._game_over.get_node("%FinalScoreLabel") as Label).text == "1", "skor akhir (hitung naik) tampil di Game Over")

	_check(SaveData.get_best() >= 1, "rekor skor tersimpan (>= 1)")
	# Teks melayang & FX
	game._factory.show_popup("+9", 50.0, Color.WHITE)
	game._factory.play_fx(game.success_fx_scene, 50.0)
	await _frames(2)
	_check(game._factory.get_node("%FxLayer").get_child_count() >= 2, "popup + partikel dimunculkan di FxLayer")
	# Restart
	game.start_shift()
	await _frames(2)
	_check(game._running and game._score == 0 and game._lives == config.starting_lives and game._entities.is_empty(), "restart mereset state")
	_check(not game._game_over.visible, "Game Over tertutup setelah restart")

	game.queue_free()
	await _frames(2)
	print("")
	print("HASIL: %d pemeriksaan, %d gagal" % [_checks, _fails])
	get_tree().quit(1 if _fails > 0 else 0)
