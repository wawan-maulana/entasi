extends MinigameBase
## MODUL 3 - FREQUENCY ZAPPING: tekan TEMBAK (atau SPASI/ENTER) saat jarum berada di zona hijau.

const NEEDLE_WIDTH_PERCENT := 2.0

var _hits: int = 0
var _pos: float = 0.0
var _dir: float = 1.0
var _bar: Control
var _zone: ColorRect
var _needle: ColorRect
var _counter_label: Label

func _start() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 22)
	add_child(root)

	_counter_label = _make_label("", 26, Color("#fcd34d"))
	_counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_counter_label)

	_bar = Control.new()
	_bar.custom_minimum_size = Vector2(0, 48)
	_bar.clip_contents = true
	root.add_child(_bar)
	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", UiUtil.flat_box(Color("#020617"), Color("#10b981"), 2, 10, 0))
	_bar.add_child(frame)
	_zone = ColorRect.new()
	_zone.color = Color(0.06, 0.73, 0.5, 0.4)
	_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(_zone)
	_needle = ColorRect.new()
	_needle.color = Color("#fbbf24")
	_needle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_child(_needle)

	var fire := _make_button("TEMBAK FREKUENSI RESET!  [SPASI]", 24)
	fire.custom_minimum_size = Vector2(0, 56)
	UiUtil.style_button(fire, Color("#f59e0b"), Color("#fde68a"))
	fire.add_theme_color_override("font_color", Color("#020617"))
	fire.add_theme_color_override("font_hover_color", Color("#020617"))
	fire.add_theme_color_override("font_pressed_color", Color("#020617"))
	fire.pressed.connect(_fire)
	root.add_child(fire)
	_update_counter()

func _process(delta: float) -> void:
	if _bar == null:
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
		if _hits >= config.rhythm_required_hits:
			completed.emit()
	else:
		_sfx("error")
		penalty_requested.emit(config.penalty_rhythm_sec)

func _update_counter() -> void:
	_counter_label.text = "STABILISASI GELOMBANG: %d / %d" % [_hits, config.rhythm_required_hits]

func debug_solve() -> void:
	for i in config.rhythm_required_hits:
		_pos = (config.rhythm_zone_start + config.rhythm_zone_end) * 0.5
		_fire()
