extends MinigameBase
## MODUL 1 - DNA TUNING: geser tiap slider ke zona target (kotak kuning), lalu tekan eksekusi.
## Jumlah slider = jumlah node DnaRow di dalam node "Rows" (duplikat / hapus di editor).

@onready var _rows_box: Control = %Rows
@onready var _submit_button: Button = %SubmitButton

var _rows: Array[DnaRow] = []

func _start() -> void:
	for child in _rows_box.get_children():
		if child is DnaRow:
			_rows.append(child)
			(child as DnaRow).randomize_target()
	_submit_button.pressed.connect(_on_submit)

func _on_submit() -> void:
	var all_match := true
	for row in _rows:
		if not row.is_within(config.dna_tolerance):
			all_match = false
	if all_match:
		completed.emit()
	else:
		_sfx("error")
		for row in _rows:
			row.shake()
		penalty_requested.emit(config.penalty_dna_sec)

func debug_solve() -> void:
	for row in _rows:
		row.set_to_target()
	_on_submit()
