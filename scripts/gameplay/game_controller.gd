class_name GameController
extends Control
## Otak gameplay: spawn mutan, gerakkan di ban, buka monitor, hitung skor & nyawa.
## Semua angka (kecepatan, interval, nyawa) dibaca dari GameConfig - ubah di game_config.tres.

## Aturan keseimbangan game. Diisi di scene game.tscn.
@export var config: GameConfig
## Scene satu hewan di ban berjalan.
@export var mutant_scene: PackedScene
## Scene tujuan saat kembali ke menu utama.
@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main/main_menu.tscn"

@onready var _hud: Hud = %Hud
@onready var _factory: FactoryView = %FactoryView
@onready var _monitor: MonitorScreen = %Monitor
@onready var _pause_menu: PauseMenu = %PauseMenu
@onready var _game_over: GameOverScreen = %GameOver
@onready var _legend: HBoxContainer = %Legend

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
	_build_legend()
	start_shift()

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
	_hud.set_score(_score)
	_hud.set_lives(_lives, config.starting_lives)
	_hud.show_toast("Shift dimulai! Awasi mutan yang keluar dari Inkubator kiri!", Hud.ToastKind.INFO)
	AudioManager.play_music("game")

func _end_shift() -> void:
	_running = false
	if _monitor.is_active():
		_monitor.cancel()
	_factory.set_machine_state(FactoryView.MachineState.IDLE)
	_game_over.open(_score)

func _on_restart_requested() -> void:
	get_tree().paused = false
	start_shift()

func _go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)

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
		entity.queue_free()
		if entity.is_chicken:
			_score += config.score_per_chicken
			AudioManager.play_sfx("success")
			_hud.show_toast("Ayam murni berhasil dikirim! (+%d Skor)" % config.score_per_chicken, Hud.ToastKind.SUCCESS)
		else:
			_lives -= 1
			AudioManager.play_sfx("error")
			_hud.show_toast("BAHAYA! %s masuk ke Pintu Kirim! (-1 Nyawa)" % entity.type.display_name, Hud.ToastKind.DANGER)
			if _lives <= 0:
				_hud.set_lives(0, config.starting_lives)
				_hud.set_score(_score)
				_end_shift()
				return false
		_hud.set_score(_score)
		_hud.set_lives(_lives, config.starting_lives)
	return true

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

# ================================================================= Monitor
func _try_open_monitor() -> void:
	if not _running or _active_entity != null or get_tree().paused:
		return
	var target := _find_mutant_in_zone()
	if target == null:
		_hud.show_toast("Belum ada mutan di zona mesin tengah!", Hud.ToastKind.INFO)
		return
	AudioManager.play_sfx("click")
	_active_entity = target
	_factory.set_belt_running(false)
	_monitor.open(target.type, config)

func _on_monitor_timed_out() -> void:
	_hud.show_toast("Penjepit mesin lepas! Mutan terlepas sebelum selesai!", Hud.ToastKind.DANGER)

func _on_monitor_finished(success: bool) -> void:
	if success and _active_entity != null:
		AudioManager.play_sfx("success")
		_active_entity.become_chicken(config.chicken_sprite, config.chicken_label)
		_hud.show_toast("Berhasil! Mutan telah dikembalikan ke bentuk Ayam Murni!", Hud.ToastKind.SUCCESS)
	_active_entity = null
	_factory.set_belt_running(true)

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
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var box := VBoxContainer.new()
		panel.add_child(box)
		var title := Label.new()
		title.text = type.module_name
		title.add_theme_font_size_override("font_size", 14)
		title.add_theme_color_override("font_color", type.accent_color)
		box.add_child(title)
		var hint := Label.new()
		hint.text = type.module_hint
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.custom_minimum_size = Vector2(150, 0)
		hint.add_theme_font_size_override("font_size", 12)
		hint.add_theme_color_override("font_color", Color("#94a3b8"))
		box.add_child(hint)
		_legend.add_child(panel)
