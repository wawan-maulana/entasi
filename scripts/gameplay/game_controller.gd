class_name GameController
extends Control
## Otak gameplay: spawn mutan, gerakkan di ban, buka monitor, hitung skor & nyawa,
## dan memicu efek juice (partikel, getar layar, teks melayang, suara).
## Semua angka dibaca dari GameConfig; semua teks & efek bisa diganti lewat Inspector.

## Aturan keseimbangan game. Diisi di scene game.tscn.
@export var config: GameConfig
## Scene satu hewan di ban berjalan.
@export var mutant_scene: PackedScene
## Scene satu kotak legenda di bawah layar (legend_item.tscn).
@export var legend_item_scene: PackedScene
## Scene tujuan saat kembali ke menu utama.
@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main/main_menu.tscn"

@export_group("Efek Partikel (scene BurstFx)")
@export var spawn_fx_scene: PackedScene
@export var success_fx_scene: PackedScene
@export var dispatch_fx_scene: PackedScene
@export var hit_fx_scene: PackedScene

@export_group("Kekuatan Juice")
@export var shake_on_hit: float = 14.0
@export var shake_on_success: float = 5.0
## Jeda "hit stop" (detik nyata) saat kehilangan nyawa. 0 = mati.
@export var hit_stop_time: float = 0.1
## Kekuatan kedipan merah di tepi layar saat kehilangan nyawa (0 - 1).
@export_range(0.0, 1.0) var damage_flash_alpha: float = 0.7

@export_group("Pesan Banner")
@export var msg_start: String = "Shift dimulai! Awasi mutan yang keluar dari Inkubator kiri!"
@export var msg_chicken_shipped: String = "Ayam murni berhasil dikirim! (+%d Skor)"
@export var msg_mutant_escaped: String = "BAHAYA! %s masuk ke Pintu Kirim! (-1 Nyawa)"
@export var msg_no_mutant: String = "Belum ada mutan di zona mesin tengah!"
@export var msg_clamp_lost: String = "Penjepit mesin lepas! Mutan terlepas sebelum selesai!"
@export var msg_restored: String = "Berhasil! Mutan telah dikembalikan ke bentuk Ayam Murni!"

@export_group("Teks Melayang")
@export var popup_restored: String = "SUKSES!"
@export var popup_score: String = "+%d"
@export var popup_hit: String = "-1 NYAWA"
@export var popup_good_color: Color = Color("#6ee7b7")
@export var popup_bad_color: Color = Color("#fb7185")

@onready var _hud: Hud = %Hud
@onready var _factory: FactoryView = %FactoryView
@onready var _monitor: MonitorScreen = %Monitor
@onready var _pause_menu: PauseMenu = %PauseMenu
@onready var _game_over: GameOverScreen = %GameOver
@onready var _legend: HBoxContainer = %Legend
@onready var _shake_root: Control = %Margin
@onready var _damage_flash: Control = %DamageFlash

var _score: int = 0
var _lives: int = 0
var _entities: Array[MutantEntity] = []
var _spawn_timer: float = 0.0
var _spawn_interval: float = 0.0
var _running: bool = false
var _active_entity: MutantEntity = null

func _ready() -> void:
	_factory.open_monitor_requested.connect(_try_open_monitor)
	_monitor.finished.connect(_on_monitor_finished)
	_monitor.timed_out.connect(_on_monitor_timed_out)
	_hud.pause_pressed.connect(_toggle_pause)
	_pause_menu.resume_requested.connect(_toggle_pause)
	_pause_menu.restart_requested.connect(_on_restart_requested)
	_pause_menu.quit_requested.connect(_go_to_menu)
	_game_over.restart_requested.connect(start_shift)
	_game_over.menu_requested.connect(_go_to_menu)
	_damage_flash.modulate.a = 0.0
	_build_legend()
	start_shift()

func _exit_tree() -> void:
	Engine.time_scale = 1.0 # jaga-jaga jika keluar saat hit stop

# ============================================================ Siklus game
func start_shift() -> void:
	for entity in _entities:
		entity.queue_free()
	_entities.clear()
	_factory.clear_entities()
	_active_entity = null
	_score = 0
	_lives = config.starting_lives
	_spawn_interval = config.spawn_interval_start_sec
	_spawn_timer = config.spawn_interval_start_sec - config.first_spawn_delay_sec
	_running = true
	_game_over.close()
	_pause_menu.close()
	_factory.set_belt_running(true)
	_factory.set_spawn_progress(0.0)
	_hud.reset_lives()
	_hud.set_score(_score)
	_hud.set_lives(_lives, config.starting_lives)
	_hud.show_toast(msg_start, Hud.ToastKind.INFO)
	AudioManager.play_sfx("start")
	AudioManager.play_music("game")

func _end_shift() -> void:
	_running = false
	if _monitor.is_active():
		_monitor.cancel()
	_factory.set_machine_state(FactoryView.MachineState.IDLE)
	AudioManager.stop_music()
	AudioManager.play_sfx("game_over")
	var best_before := SaveData.get_best()
	var is_new_best := SaveData.submit_score(_score)
	_game_over.open(_score, maxi(best_before, _score), is_new_best)

func _on_restart_requested() -> void:
	get_tree().paused = false
	start_shift()

func _go_to_menu() -> void:
	get_tree().paused = false
	SceneTransition.change_scene(main_menu_scene)

func _toggle_pause() -> void:
	if not _running:
		return
	var now_paused := not get_tree().paused
	get_tree().paused = now_paused
	if now_paused:
		_pause_menu.open()
	else:
		_pause_menu.close()

# ============================================================= Loop utama
func _process(delta: float) -> void:
	if not _running:
		return
	if _active_entity == null:
		_update_spawner(delta)
		if not _move_entities(delta):
			return # shift berakhir
	_update_machine_visual()

func _update_spawner(delta: float) -> void:
	_spawn_timer += delta
	_factory.set_spawn_progress(clampf(_spawn_timer / _spawn_interval, 0.0, 1.0))
	if _spawn_timer >= _spawn_interval:
		_spawn_timer = 0.0
		_spawn_mutant()
		# Makin tinggi skor, makin cepat mutan muncul.
		_spawn_interval = maxf(config.spawn_interval_min_sec,
			config.spawn_interval_start_sec - _score * config.spawn_interval_reduction_per_score_sec)

func _spawn_mutant() -> void:
	if config.mutant_types.is_empty():
		push_error("GameConfig.mutant_types kosong - tidak ada mutan untuk di-spawn.")
		return
	var type: MutantType = config.mutant_types[randi() % config.mutant_types.size()]
	var entity := mutant_scene.instantiate() as MutantEntity
	_factory.add_entity(entity)
	entity.setup(type)
	entity.x_percent = config.spawn_x
	_factory.place_entity(entity, entity.x_percent)
	_entities.append(entity)
	AudioManager.play_sfx("spawn")
	_factory.play_fx(spawn_fx_scene, config.spawn_x)
	_factory.pop_zone("incubator")

## Menggerakkan semua hewan. Mengembalikan false jika game over terjadi.
func _move_entities(delta: float) -> bool:
	var speed := config.belt_speed_base + _score * config.belt_speed_per_score
	for i in range(_entities.size() - 1, -1, -1):
		var entity := _entities[i]
		entity.x_percent += speed * delta
		_factory.place_entity(entity, entity.x_percent)
		if entity.x_percent < config.dispatch_x:
			continue
		# Sampai di Pintu Kirim
		_entities.remove_at(i)
		entity.play_exit()
		if entity.is_chicken:
			_on_chicken_shipped()
		else:
			_on_mutant_escaped(entity)
			if _lives <= 0:
				_hud.set_lives(0, config.starting_lives)
				_hud.set_score(_score)
				_end_shift()
				return false
		_hud.set_score(_score)
		_hud.set_lives(_lives, config.starting_lives)
	return true

func _on_chicken_shipped() -> void:
	_score += config.score_per_chicken
	AudioManager.play_sfx("coin")
	_hud.show_toast(msg_chicken_shipped % config.score_per_chicken, Hud.ToastKind.SUCCESS)
	_factory.play_fx(dispatch_fx_scene, config.dispatch_x)
	_factory.show_popup(popup_score % config.score_per_chicken, config.dispatch_x - 4.0, popup_good_color)
	_factory.pop_zone("dispatch")
	_factory.flash_dispatch(Color(1.8, 2.2, 1.8))
	Juice.shake(_shake_root, shake_on_success * 0.5, 0.2)

func _on_mutant_escaped(entity: MutantEntity) -> void:
	_lives -= 1
	AudioManager.play_sfx("error")
	_hud.show_toast(msg_mutant_escaped % entity.type.display_name, Hud.ToastKind.DANGER)
	_factory.play_fx(hit_fx_scene, config.dispatch_x)
	_factory.show_popup(popup_hit, config.dispatch_x - 4.0, popup_bad_color)
	_factory.flash_dispatch(Color(3.0, 0.6, 0.6))
	Juice.shake(_shake_root, shake_on_hit, 0.4)
	_flash_damage()
	_hit_stop()

func _flash_damage() -> void:
	var tw := _damage_flash.create_tween()
	_damage_flash.modulate.a = damage_flash_alpha
	tw.tween_property(_damage_flash, "modulate:a", 0.0, 0.5)

func _hit_stop() -> void:
	if hit_stop_time <= 0.0:
		return
	Engine.time_scale = 0.15
	# ignore_time_scale = true: durasi dihitung dalam detik nyata.
	get_tree().create_timer(hit_stop_time, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)

func _find_mutant_in_zone() -> MutantEntity:
	for entity in _entities:
		if not entity.is_chicken and entity.x_percent >= config.machine_zone_min and entity.x_percent <= config.machine_zone_max:
			return entity
	return null

func _update_machine_visual() -> void:
	if _active_entity != null:
		_factory.set_machine_state(FactoryView.MachineState.BUSY)
		return
	var target := _find_mutant_in_zone()
	if target != null:
		_factory.set_machine_state(FactoryView.MachineState.READY, target.type.id.to_upper())
	else:
		_factory.set_machine_state(FactoryView.MachineState.IDLE)

func _freeze_entities(frozen: bool) -> void:
	for entity in _entities:
		entity.frozen = frozen

# ================================================================= Monitor
func _try_open_monitor() -> void:
	if not _running or _active_entity != null or get_tree().paused:
		return
	var target := _find_mutant_in_zone()
	if target == null:
		_hud.show_toast(msg_no_mutant, Hud.ToastKind.INFO)
		AudioManager.play_sfx("error", 0.8)
		return
	AudioManager.play_sfx("click")
	_active_entity = target
	_factory.set_belt_running(false)
	_freeze_entities(true)
	_factory.pop_zone("machine")
	_monitor.open(target.type, config)

func _on_monitor_timed_out() -> void:
	_hud.show_toast(msg_clamp_lost, Hud.ToastKind.DANGER)
	Juice.shake(_shake_root, shake_on_hit * 0.6, 0.3)

func _on_monitor_finished(success: bool) -> void:
	if success and _active_entity != null:
		AudioManager.play_sfx("success")
		var x := _active_entity.x_percent
		_active_entity.become_chicken(config.chicken_sprite, config.chicken_label)
		_hud.show_toast(msg_restored, Hud.ToastKind.SUCCESS)
		_factory.play_fx(success_fx_scene, x)
		_factory.show_popup(popup_restored, x, popup_good_color)
		Juice.shake(_shake_root, shake_on_success, 0.25)
	_active_entity = null
	_factory.set_belt_running(true)
	_freeze_entities(false)

# ================================================================== Input
func _unhandled_input(event: InputEvent) -> void:
	if not _running:
		return
	if event.is_action_pressed("interact") and _active_entity == null:
		get_viewport().set_input_as_handled()
		_try_open_monitor()
	elif event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		if _monitor.is_active():
			_monitor.cancel()
		else:
			_toggle_pause()
	elif event.is_action_pressed("pause_game") and not _monitor.is_active():
		get_viewport().set_input_as_handled()
		_toggle_pause()

# ================================================================= Legenda
func _build_legend() -> void:
	for child in _legend.get_children():
		child.queue_free()
	for type in config.mutant_types:
		var item := legend_item_scene.instantiate() as LegendItem
		_legend.add_child(item)
		item.setup(type)
