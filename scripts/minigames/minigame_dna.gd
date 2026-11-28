extends MinigameBase
## MODUL 1 - DNA TUNING: geser tiap slider ke zona target (kotak kuning), lalu tekan eksekusi.

## Nama tiap slider (jumlah slider = jumlah nama).
@export var traits: PackedStringArray = ["STRUKTUR BULU", "FREKUENSI KOKOK", "BENTUK PARUH"]

var _targets: Array[int] = []
var _sliders: Array[HSlider] = []
var _value_labels: Array[Label] = []
var _markers: Array[ColorRect] = []
var _holders: Array[Control] = []

func _start() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	for i in traits.size():
		var target := randi_range(20, 80)
		var initial := target - 35 if target > 50 else target + 35
		_targets.append(target)

		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UiUtil.flat_box(Color(0.02, 0.18, 0.13, 0.6), Color(0.02, 0.59, 0.41, 0.4), 1, 10, 8))
		root.add_child(row)
		var box := VBoxContainer.new()
		row.add_child(box)

		var top := HBoxContainer.new()
		box.add_child(top)
		var name_label := _make_label(traits[i], 15, Color("#a7f3d0"))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(name_label)
		var value_label := _make_label("", 15, Color("#a7f3d0"))
		top.add_child(value_label)
		_value_labels.append(value_label)

		var holder := Control.new()
		holder.custom_minimum_size = Vector2(0, 30)
		box.add_child(holder)
		_holders.append(holder)

		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.value = initial
		slider.focus_mode = Control.FOCUS_NONE
		slider.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.add_child(slider)
		_sliders.append(slider)

		# Penanda zona target (di atas slider, tidak menangkap klik)
		var marker := ColorRect.new()
		marker.color = Color(0.98, 0.75, 0.14, 0.45)
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marker.size = Vector2(28, 18)
		holder.add_child(marker)
		_markers.append(marker)
		holder.resized.connect(_update_marker.bind(i))
		slider.value_changed.connect(_update_value_label.bind(i))
		_update_value_label(initial, i)
		_update_marker.call_deferred(i)

	var submit := _make_button("[ EKSEKUSI SINKRONISASI DNA ]", 20)
	submit.custom_minimum_size = Vector2(0, 44)
	submit.pressed.connect(_on_submit)
	root.add_child(submit)

func _update_marker(i: int) -> void:
	var holder := _holders[i]
	_markers[i].position = Vector2(
		holder.size.x * _targets[i] / 100.0 - 14.0,
		(holder.size.y - _markers[i].size.y) * 0.5)

func _update_value_label(value: float, i: int) -> void:
	_value_labels[i].text = "TARGET: %d%% | SAAT INI: %d%%" % [_targets[i], int(value)]

func _on_submit() -> void:
	var all_match := true
	for i in _sliders.size():
		if absi(int(_sliders[i].value) - _targets[i]) > config.dna_tolerance:
			all_match = false
	if all_match:
		completed.emit()
	else:
		_sfx("error")
		penalty_requested.emit(config.penalty_dna_sec)

func debug_solve() -> void:
	for i in _sliders.size():
		_sliders[i].value = _targets[i]
	_on_submit()
