class_name DnaRow
extends PanelContainer
## Satu baris slider DNA. Duplikat node ini di minigame_dna.tscn > Rows untuk menambah slider.
## Teks, warna, panel, dan marker semua diedit langsung pada node-nya.

@export var title: String = "STRUKTUR BULU":
	set(value):
		title = value
		if is_node_ready():
			_name_label.text = value
@export var value_format: String = "TARGET: %d%% | SAAT INI: %d%%"
@export var target_min: int = 20
@export var target_max: int = 80

@onready var _name_label: Label = %NameLabel
@onready var _value_label: Label = %ValueLabel
@onready var _holder: Control = %SliderHolder
@onready var _slider: HSlider = %Slider
@onready var _marker: Control = %Marker

var target: int = 50

func _ready() -> void:
	_name_label.text = title
	_slider.value_changed.connect(func(_v: float) -> void: _refresh_value())
	_holder.resized.connect(_update_marker)
	_refresh_value()
	_update_marker()

func randomize_target() -> void:
	target = randi_range(target_min, target_max)
	_slider.value = target - 35 if target > 50 else target + 35
	_refresh_value()
	_update_marker()

## Goyang baris ini (dipakai saat pemain salah).
func shake() -> void:
	Juice.wobble(self, 1.5, 0.3)

func is_within(tolerance: int) -> bool:
	return absi(int(_slider.value) - target) <= tolerance

func set_to_target() -> void:
	_slider.value = target

func _refresh_value() -> void:
	_value_label.text = value_format % [target, int(_slider.value)]

func _update_marker() -> void:
	_marker.position = Vector2(
		_holder.size.x * target / 100.0 - _marker.size.x * 0.5,
		(_holder.size.y - _marker.size.y) * 0.5)
