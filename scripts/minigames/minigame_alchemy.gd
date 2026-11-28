extends MinigameBase
## MODUL 4 - SERUM MIXER: teteskan cairan sesuai urutan resep. Salah = tabung di-reset.

## Cairan yang tersedia. Tambah/ubah di sini (id harus unik).
const CHEMICALS := [
	{"id": "B", "name": "BIRU", "full": "BIRU (H2O)", "color": Color("#2563eb"), "text": Color("#ffffff")},
	{"id": "K", "name": "KUNING", "full": "KUNING (SULFUR)", "color": Color("#f59e0b"), "text": Color("#020617")},
	{"id": "M", "name": "MERAH", "full": "MERAH (ENZYME)", "color": Color("#e11d48"), "text": Color("#ffffff")},
]

var _recipe: Array[String] = []
var _mix: Array[String] = []
var _badges: Array[Label] = []
var _tube_label: Label

func _start() -> void:
	for i in config.alchemy_recipe_length:
		_recipe.append(CHEMICALS[randi() % CHEMICALS.size()]["id"])

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	var recipe_panel := PanelContainer.new()
	recipe_panel.add_theme_stylebox_override("panel", UiUtil.flat_box(Color(0.01, 0.02, 0.09, 0.8), Color(0.03, 0.71, 0.83, 0.5), 1, 10, 10))
	root.add_child(recipe_panel)
	var recipe_box := VBoxContainer.new()
	recipe_panel.add_child(recipe_box)
	var title := _make_label("RESEP PENAWAR WAJIB (URUTAN):", 14, Color("#67e8f9"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recipe_box.add_child(title)
	var badge_row := HBoxContainer.new()
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.add_theme_constant_override("separation", 8)
	recipe_box.add_child(badge_row)
	for i in _recipe.size():
		var badge := Label.new()
		badge.add_theme_font_size_override("font_size", 14)
		badge_row.add_child(badge)
		_badges.append(badge)

	_tube_label = _make_label("", 20, Color("#6ee7b7"))
	_tube_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_tube_label)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	root.add_child(buttons)
	for chem in CHEMICALS:
		var button := _make_button("TETES\n" + chem["full"], 15)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 70)
		UiUtil.style_button(button, chem["color"], (chem["color"] as Color).lightened(0.4))
		for color_name in ["font_color", "font_hover_color", "font_pressed_color"]:
			button.add_theme_color_override(color_name, chem["text"])
		button.pressed.connect(_on_chemical.bind(chem["id"]))
		buttons.add_child(button)
	_refresh()

func _chem_name(id: String) -> String:
	for chem in CHEMICALS:
		if chem["id"] == id:
			return chem["name"]
	return id

func _refresh() -> void:
	for i in _badges.size():
		var filled := i < _mix.size()
		_badges[i].text = " %d. %s " % [i + 1, _chem_name(_recipe[i])]
		_badges[i].add_theme_color_override("font_color", Color("#020617") if filled else Color("#6ee7b7"))
		_badges[i].add_theme_stylebox_override("normal", UiUtil.flat_box(Color("#10b981") if filled else Color("#0f172a"), Color("#a7f3d0") if filled else Color("#059669"), 1, 6, 4))
	_tube_label.text = "TABUNG REAKSI: %d / %d TETES" % [_mix.size(), _recipe.size()]

func _on_chemical(id: String) -> void:
	if id == _recipe[_mix.size()]:
		_mix.append(id)
		_sfx("click")
		_refresh()
		if _mix.size() == _recipe.size():
			completed.emit()
	else:
		_sfx("error")
		_mix.clear()
		_refresh()
		penalty_requested.emit(config.penalty_alchemy_sec)

func debug_solve() -> void:
	for id in _recipe.duplicate():
		_on_chemical(id)
