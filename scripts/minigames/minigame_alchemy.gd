extends MinigameBase
## MODUL 4 - SERUM MIXER: teteskan cairan sesuai urutan resep. Salah = tabung di-reset.
## Cairan = node ChemicalButton di dalam "Chemicals". Lencana resep dibuat dari `badge_scene`.

@export var badge_scene: PackedScene
@export var tube_format: String = "TABUNG REAKSI: %d / %d TETES"

@onready var _badge_box: Control = %RecipeBadges
@onready var _tube_label: Label = %TubeLabel
@onready var _chem_box: Control = %Chemicals

var _buttons: Array[ChemicalButton] = []
var _recipe: Array[String] = []
var _mix: Array[String] = []
var _badges: Array[RecipeBadge] = []

func _start() -> void:
	for child in _chem_box.get_children():
		if child is ChemicalButton:
			_buttons.append(child)
			child.pressed.connect(_on_chemical.bind((child as ChemicalButton).chemical_id))
	for i in config.alchemy_recipe_length:
		_recipe.append(_buttons[randi() % _buttons.size()].chemical_id)
		var badge := badge_scene.instantiate() as RecipeBadge
		_badge_box.add_child(badge)
		_badges.append(badge)
	_refresh()

func _chem_name(id: String) -> String:
	for button in _buttons:
		if button.chemical_id == id:
			return button.chemical_name
	return id

func _refresh() -> void:
	for i in _badges.size():
		_badges[i].show_step(i + 1, _chem_name(_recipe[i]), i < _mix.size())
	_tube_label.text = tube_format % [_mix.size(), _recipe.size()]

func _on_chemical(id: String) -> void:
	if id == _recipe[_mix.size()]:
		_mix.append(id)
		_sfx("click")
		_refresh()
		Juice.pop(_badges[_mix.size() - 1], 1.4, 0.35)
		Juice.pop(_tube_label, 1.12, 0.3)
		if _mix.size() == _recipe.size():
			completed.emit()
	else:
		_sfx("error")
		_mix.clear()
		_refresh()
		Juice.wobble(_tube_label, 4.0, 0.35)
		Juice.shake(_badge_box, 6.0, 0.3)
		penalty_requested.emit(config.penalty_alchemy_sec)

func debug_solve() -> void:
	for id in _recipe.duplicate():
		_on_chemical(id)
