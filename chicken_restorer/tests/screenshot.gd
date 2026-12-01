extends Node
## Alat bantu: mengambil screenshot tiap layar ke folder /tmp/shots (butuh tampilan, mis. xvfb-run).
##   xvfb-run -a godot --path . res://tests/screenshot.tscn

const OUT := "/tmp/shots/"

func _ready() -> void:
	_run()

func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.15).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png(OUT + name + ".png")
	print("shot ", name, " ", img.get_size())

func _place(game: GameController, type: MutantType, x: float, chicken: bool = false) -> MutantEntity:
	var e := game.mutant_scene.instantiate() as MutantEntity
	game._factory.add_entity(e)
	e.setup(type)
	e.x_percent = x
	game._factory.place_entity(e, x)
	game._entities.append(e)
	if chicken:
		e.become_chicken(game.config.chicken_sprite, game.config.chicken_label)
	return e

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	await get_tree().process_frame
	var menu := (load("res://scenes/main/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await _shot("01_menu")
	menu.get_node("%Settings").open()
	await _shot("02_settings")
	menu.queue_free()
	await get_tree().process_frame

	var game := (load("res://scenes/gameplay/game.tscn") as PackedScene).instantiate() as GameController
	add_child(game)
	await get_tree().process_frame
	var types := game.config.mutant_types
	game._spawn_timer = -999.0 # cegah spawn acak selama screenshot
	_place(game, types[0], 14.0)
	_place(game, types[2], 50.0)
	_place(game, types[1], 72.0, true)
	await _shot("03_gameplay")
	var idx := 4
	for type in types:
		game._active_entity = null
		var target := game._find_mutant_in_zone()
		if target == null:
			target = _place(game, type, 50.0)
		target.setup(type)
		game._monitor._active = false
		game._try_open_monitor()
		await _shot("%02d_monitor_%s" % [idx, type.id])
		game._monitor.cancel()
		idx += 1
	game._toggle_pause()
	await _shot("%02d_pause" % idx)
	game._toggle_pause()
	game._end_shift()
	await _shot("%02d_gameover" % (idx + 1))
	get_tree().quit()
