extends MinigameBase
## MODUL 5 - DOS TERMINAL: masukkan urutan arah (panah / WASD / tombol layar). Salah = ulang dari awal.

## Input Map action -> arah. Ganti tombol lewat Project Settings > Input Map.
const DIRECTIONS := {
	"move_up": Vector2.UP,
	"move_down": Vector2.DOWN,
	"move_left": Vector2.LEFT,
	"move_right": Vector2.RIGHT,
}

var _sequence: Array[String] = []
var _step: int = 0
var _slots: Array[Panel] = []
var _slot_icons: Array[ArrowIcon] = []

func _start() -> void:
	var actions := DIRECTIONS.keys()
	for i in config.terminal_sequence_length:
		_sequence.append(actions[randi() % actions.size()])

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	var prompt := _make_label("C:\\> RUN RESTORE_CHICKEN.EXE --FORCE", 16, Color("#34d399"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(prompt)

	var seq_panel := PanelContainer.new()
	seq_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	seq_panel.add_theme_stylebox_override("panel", UiUtil.flat_box(Color("#020617"), Color(0.06, 0.73, 0.5, 0.6), 1, 10, 10))
	root.add_child(seq_panel)
	var seq_row := HBoxContainer.new()
	seq_row.add_theme_constant_override("separation", 10)
	seq_panel.add_child(seq_row)
	for action in _sequence:
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(50, 50)
		seq_row.add_child(slot)
		var icon := ArrowIcon.new()
		icon.direction = DIRECTIONS[action]
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		slot.add_child(icon)
		_slots.append(slot)
		_slot_icons.append(icon)

	# Tombol layar (untuk mouse / sentuh)
	var pad := GridContainer.new()
	pad.columns = 3
	pad.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pad.add_theme_constant_override("h_separation", 8)
	pad.add_theme_constant_override("v_separation", 8)
	root.add_child(pad)
	for cell in [["", ""], ["move_up", "move_up"], ["", ""], ["move_left", "move_left"], ["move_down", "move_down"], ["move_right", "move_right"]]:
		if cell[0] == "":
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(56, 48)
			pad.add_child(spacer)
			continue
		var button := _make_button("")
		button.custom_minimum_size = Vector2(56, 48)
		var icon := ArrowIcon.new()
		icon.direction = DIRECTIONS[cell[0]]
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.color = Color.WHITE
		button.add_child(icon)
		button.pressed.connect(_handle_direction.bind(cell[0]))
		pad.add_child(button)
	_refresh()

func _input(event: InputEvent) -> void:
	# _input (bukan _unhandled_input) supaya panah tidak "dicuri" oleh navigasi fokus UI.
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			_handle_direction(action)
			return

func _handle_direction(action: String) -> void:
	if action == _sequence[_step]:
		_step += 1
		_sfx("click")
		_refresh()
		if _step >= _sequence.size():
			completed.emit()
	else:
		_sfx("error")
		_step = 0
		_refresh()
		penalty_requested.emit(config.penalty_terminal_sec)

func _refresh() -> void:
	for i in _slots.size():
		var style: StyleBoxFlat
		if i < _step:
			style = UiUtil.flat_box(Color("#10b981"), Color("#a7f3d0"), 2, 8, 0)
		elif i == _step:
			style = UiUtil.flat_box(Color(0.96, 0.62, 0.04, 0.3), Color("#fbbf24"), 2, 8, 0)
		else:
			style = UiUtil.flat_box(Color("#0f172a"), Color("#047857"), 2, 8, 0)
		_slots[i].add_theme_stylebox_override("panel", style)
		_slot_icons[i].modulate = Color(1, 1, 1, 0.5) if i < _step else Color.WHITE

func debug_solve() -> void:
	for action in _sequence.duplicate():
		_handle_direction(action)
