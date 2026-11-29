extends MinigameBase
## MODUL 5 - DOS TERMINAL: masukkan urutan arah (tombol Input Map / tombol layar). Salah = ulang.
## Arah yang tersedia = node ArrowButton di dalam "Pad". Kotak urutan dibuat dari `slot_scene`.

@export var slot_scene: PackedScene

@onready var _sequence_box: Control = %Sequence
@onready var _pad: Control = %Pad

var _arrow_buttons: Array[ArrowButton] = []
var _sequence: Array[String] = []
var _slots: Array[TerminalSlot] = []
var _step: int = 0

func _start() -> void:
	for child in _pad.get_children():
		if child is ArrowButton:
			_arrow_buttons.append(child)
			child.pressed.connect(_handle_direction.bind((child as ArrowButton).action))
	for i in config.terminal_sequence_length:
		var button := _arrow_buttons[randi() % _arrow_buttons.size()]
		_sequence.append(button.action)
		var slot := slot_scene.instantiate() as TerminalSlot
		_sequence_box.add_child(slot)
		slot.set_direction(button.get_direction())
		_slots.append(slot)
	_refresh()

func _input(event: InputEvent) -> void:
	# _input (bukan _unhandled_input) supaya panah tidak "dicuri" oleh navigasi fokus UI.
	for button in _arrow_buttons:
		if event.is_action_pressed(button.action):
			get_viewport().set_input_as_handled()
			_handle_direction(button.action)
			return

func _handle_direction(action: String) -> void:
	if action == _sequence[_step]:
		_step += 1
		_sfx("click")
		_refresh()
		Juice.pop(_slots[_step - 1], 1.3, 0.3)
		if _step >= _sequence.size():
			completed.emit()
	else:
		_sfx("error")
		_step = 0
		_refresh()
		Juice.wobble(_sequence_box.get_parent(), 2.5, 0.35)
		penalty_requested.emit(config.penalty_terminal_sec)

func _refresh() -> void:
	for i in _slots.size():
		if i < _step:
			_slots[i].set_state(TerminalSlot.State.DONE)
		elif i == _step:
			_slots[i].set_state(TerminalSlot.State.CURRENT)
		else:
			_slots[i].set_state(TerminalSlot.State.PENDING)

func debug_solve() -> void:
	for action in _sequence.duplicate():
		_handle_direction(action)
