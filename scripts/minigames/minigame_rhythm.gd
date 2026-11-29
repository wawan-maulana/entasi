extends MinigameBase
## MODUL 3 - FREQUENCY ZAPPING: tekan TEMBAK (atau SPASI/ENTER) saat jarum berada di zona hijau.
## Tampilan (Bar, Zone, Needle, tombol, teks) diedit langsung pada node-nya.
## Posisi/ukuran zona dan jarum dihitung script dari GameConfig.

const NEEDLE_WIDTH_PERCENT := 2.0

@export var counter_format: String = "STABILISASI GELOMBANG: %d / %d"

@onready var _bar: Control = %Bar
@onready var _zone: Control = %Zone
@onready var _needle: Control = %Needle
@onready var _fire_button: Button = %FireButton
@onready var _counter_label: Label = %CounterLabel

var _hits: int = 0
var _pos: float = 0.0
var _dir: float = 1.0

func _start() -> void:
	_fire_button.pressed.connect(_fire)
	_update_counter()

func _process(delta: float) -> void:
	if config == null:
		return
	var speed := config.rhythm_needle_speed_base + _hits * config.rhythm_needle_speed_per_hit
	_pos += _dir * speed * delta
	var max_pos := 100.0 - NEEDLE_WIDTH_PERCENT
	if _pos >= max_pos:
		_pos = max_pos
		_dir = -1.0
	elif _pos <= 0.0:
		_pos = 0.0
		_dir = 1.0
	var w := _bar.size.x
	_needle.size = Vector2(w * NEEDLE_WIDTH_PERCENT / 100.0, _bar.size.y)
	_needle.position = Vector2(w * _pos / 100.0, 0)
	_zone.position = Vector2(w * config.rhythm_zone_start / 100.0, 0)
	_zone.size = Vector2(w * (config.rhythm_zone_end - config.rhythm_zone_start) / 100.0, _bar.size.y)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_fire()

func _fire() -> void:
	# Kena jika jarum menyentuh zona hijau.
	var touching := _pos + NEEDLE_WIDTH_PERCENT >= config.rhythm_zone_start and _pos <= config.rhythm_zone_end
	if touching:
		_hits += 1
		_sfx("zap")
		_update_counter()
		Juice.pop(_counter_label, 1.3, 0.35)
		Juice.flash(_zone, Color(2.5, 2.5, 2.5), 0.3)
		if _hits >= config.rhythm_required_hits:
			completed.emit()
	else:
		_sfx("error")
		Juice.wobble(_bar, 1.5, 0.3)
		Juice.flash(_needle, Color(3.0, 0.4, 0.4), 0.3)
		penalty_requested.emit(config.penalty_rhythm_sec)

func _update_counter() -> void:
	_counter_label.text = counter_format % [_hits, config.rhythm_required_hits]

func debug_solve() -> void:
	for i in config.rhythm_required_hits:
		_pos = (config.rhythm_zone_start + config.rhythm_zone_end) * 0.5
		_fire()
