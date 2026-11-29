class_name FactoryView
extends Control
## Tampilan jalur pabrik: Inkubator (kiri) -> Mesin De-Mutasi (tengah) -> Pintu Kirim (kanan).
## Hanya mengurus TAMPILAN. Aturan game ada di GameController.

signal open_monitor_requested

enum MachineState { IDLE, READY, BUSY }

@export_group("Teks Status Mesin")
@export var text_idle: String = "MENUNGGU SUBJEK"
@export var text_busy: String = "SEDANG DIPROSES..."
@export var text_ready_format: String = "TERDETEKSI: %s"
@export_group("Warna Status Mesin")
@export var idle_dot_color: Color = Color("#64748b")
@export var ready_dot_color: Color = Color("#fbbf24")
@export var idle_text_color: Color = Color("#34d399")
@export var ready_text_color: Color = Color("#fcd34d")
## Warna kedip panel mesin saat siap.
@export var pulse_color: Color = Color(1.6, 1.45, 0.8)
@export_group("Tombol Akses Monitor (saat siap)")
@export var ready_button_style: StyleBox
@export var ready_button_font_color: Color = Color("#020617")

@export_group("Efek")
## Scene teks melayang (floating_text.tscn).
@export var floating_text_scene: PackedScene

@onready var _entities_layer: Control = %EntitiesLayer
@onready var _fx_layer: Control = %FxLayer
@onready var _incubator: Control = %Incubator
@onready var _dispatch: Control = %Dispatch
@onready var _belt: ConveyorBelt = %Belt
@onready var _spawn_progress: ProgressBar = %SpawnProgress
@onready var _machine: PanelContainer = %Machine
@onready var _status_dot: Control = %StatusDot
@onready var _status_label: Label = %MachineStatusLabel
@onready var _open_button: Button = %OpenMonitorButton

var _state: int = -1
var _state_text: String = ""
var _pulse_tween: Tween
var _busy_tween: Tween

func _ready() -> void:
	_open_button.pressed.connect(func() -> void: open_monitor_requested.emit())
	set_machine_state(MachineState.IDLE)

# ------------------------------------------------------------------ Entitas
func add_entity(entity: Control) -> void:
	_entities_layer.add_child(entity)

## Letakkan entitas pada posisi x (persen lebar ban), berdiri di atas ban.
func place_entity(entity: Control, x_percent: float) -> void:
	var belt_top := _belt.position.y
	entity.position = Vector2(
		_entities_layer.size.x * x_percent / 100.0 - entity.size.x * 0.5,
		belt_top - entity.size.y + 10.0)

func clear_entities() -> void:
	for child in _entities_layer.get_children():
		child.queue_free()

# ---------------------------------------------------------------- Tampilan
func set_spawn_progress(ratio: float) -> void:
	_spawn_progress.value = ratio * 100.0

func set_belt_running(is_running: bool) -> void:
	_belt.running = is_running

func set_machine_state(new_state: int, text: String = "") -> void:
	if new_state == _state and text == _state_text:
		return
	_state = new_state
	_state_text = text
	_stop_pulse()
	match new_state:
		MachineState.READY:
			_status_dot.self_modulate = ready_dot_color
			_status_label.text = text_ready_format % text
			_status_label.add_theme_color_override("font_color", ready_text_color)
			_open_button.disabled = false
			for style_name in ["normal", "hover", "pressed"]:
				_open_button.add_theme_stylebox_override(style_name, ready_button_style)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color"]:
				_open_button.add_theme_color_override(color_name, ready_button_font_color)
			_start_pulse()
		MachineState.BUSY:
			_set_idle_look(text_busy)
			_start_busy_shake()
		_:
			_set_idle_look(text_idle)

func _set_idle_look(label_text: String) -> void:
	_status_dot.self_modulate = idle_dot_color
	_status_label.text = label_text
	_status_label.add_theme_color_override("font_color", idle_text_color)
	_open_button.disabled = true
	for style_name in ["normal", "hover", "pressed"]:
		_open_button.remove_theme_stylebox_override(style_name)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color"]:
		_open_button.remove_theme_color_override(color_name)

func _start_pulse() -> void:
	_pulse_tween = create_tween().set_loops()
	_pulse_tween.tween_property(_machine, "self_modulate", pulse_color, 0.5)
	_pulse_tween.tween_property(_machine, "self_modulate", Color.WHITE, 0.5)

func _start_busy_shake() -> void:
	_machine.pivot_offset = _machine.size * 0.5
	_busy_tween = create_tween().set_loops()
	_busy_tween.tween_property(_machine, "rotation", deg_to_rad(1.2), 0.06)
	_busy_tween.tween_property(_machine, "rotation", deg_to_rad(-1.2), 0.06)

func _stop_pulse() -> void:
	if _busy_tween != null:
		_busy_tween.kill()
		_busy_tween = null
		_machine.rotation = 0.0
	if _pulse_tween != null:
		_pulse_tween.kill()
		_pulse_tween = null
	_machine.self_modulate = Color.WHITE

# ------------------------------------------------------------------- Efek
func _fx_position(x_percent: float, lift: float = 40.0) -> Vector2:
	return Vector2(_fx_layer.size.x * x_percent / 100.0, _belt.position.y - lift)

## Munculkan efek partikel (scene BurstFx) di posisi x (persen lebar ban).
func play_fx(fx_scene: PackedScene, x_percent: float, lift: float = 40.0) -> void:
	if fx_scene == null:
		return
	var fx := fx_scene.instantiate() as Node2D
	_fx_layer.add_child(fx)
	fx.position = _fx_position(x_percent, lift)

## Munculkan teks melayang (mis. "+1").
func show_popup(message: String, x_percent: float, color: Color) -> void:
	if floating_text_scene == null:
		return
	var label := floating_text_scene.instantiate() as FloatingText
	_fx_layer.add_child(label)
	label.show_text(message, _fx_position(x_percent, 90.0), color)

func pop_zone(zone: String) -> void:
	match zone:
		"incubator":
			Juice.pop(_incubator, 1.1, 0.35)
		"dispatch":
			Juice.pop(_dispatch, 1.12, 0.35)
		"machine":
			Juice.pop(_machine, 1.06, 0.35)

func flash_dispatch(color: Color) -> void:
	Juice.flash(_dispatch, color, 0.35)
