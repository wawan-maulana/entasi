class_name TerminalSlot
extends Panel
## Satu kotak urutan di minigame terminal. Gaya tiap kondisi diatur lewat export di Inspector.

enum State { PENDING, CURRENT, DONE }

@export var style_pending: StyleBox
@export var style_current: StyleBox
@export var style_done: StyleBox
@export var done_icon_alpha: float = 0.5

@onready var _icon: ArrowIcon = $Icon

func set_direction(direction: Vector2) -> void:
	_icon.direction = direction

func set_state(state: int) -> void:
	match state:
		State.DONE:
			add_theme_stylebox_override("panel", style_done)
			_icon.modulate = Color(1, 1, 1, done_icon_alpha)
		State.CURRENT:
			add_theme_stylebox_override("panel", style_current)
			_icon.modulate = Color.WHITE
		_:
			add_theme_stylebox_override("panel", style_pending)
			_icon.modulate = Color.WHITE
