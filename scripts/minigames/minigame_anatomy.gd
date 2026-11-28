extends MinigameBase
## MODUL 2 - ANATOMY RESTORATION: cabut semua organ mutasi, lalu pasang semua organ ayam.

@export var mutant_parts: PackedStringArray = ["Tentakel Ungu", "Tanduk Iblis", "Ekor Kalajengking"]
@export var chicken_parts: PackedStringArray = ["Jengger Merah", "Sayap Ayam", "Ceker Murni"]

var _removed: Array[bool] = []
var _installed: Array[bool] = []
var _remove_buttons: Array[Button] = []
var _install_buttons: Array[Button] = []
var _status_label: Label

func _start() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 14)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(columns)

	var left := _make_column(columns, "1. KLIK UNTUK CABUT MUTASI:", Color("#fda4af"), Color(0.3, 0.02, 0.1, 0.4), Color("#f43f5e"))
	for i in mutant_parts.size():
		_removed.append(false)
		var button := _make_button("", 15)
		button.custom_minimum_size = Vector2(0, 42)
		button.pressed.connect(_on_remove.bind(i))
		left.add_child(button)
		_remove_buttons.append(button)

	var right := _make_column(columns, "2. KLIK UNTUK PASANG PART AYAM:", Color("#6ee7b7"), Color(0.02, 0.18, 0.13, 0.4), Color("#10b981"))
	for i in chicken_parts.size():
		_installed.append(false)
		var button := _make_button("", 15)
		button.custom_minimum_size = Vector2(0, 42)
		button.pressed.connect(_on_install.bind(i))
		right.add_child(button)
		_install_buttons.append(button)

	_status_label = _make_label("", 15, Color("#fcd34d"))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_status_label)
	_refresh()

func _make_column(parent: Control, title: String, title_color: Color, bg: Color, border: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UiUtil.flat_box(bg, border, 1, 10, 10))
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label(title, 14, title_color))
	return box

func _all_removed() -> bool:
	return not _removed.has(false)

func _all_installed() -> bool:
	return not _installed.has(false)

func _refresh() -> void:
	var removed_all := _all_removed()
	for i in _remove_buttons.size():
		_remove_buttons[i].disabled = _removed[i]
		_remove_buttons[i].text = "%s   [TERBUANG]" % mutant_parts[i] if _removed[i] else "%s   [CABUT]" % mutant_parts[i]
	for i in _install_buttons.size():
		_install_buttons[i].disabled = (not removed_all) or _installed[i]
		if _installed[i]:
			_install_buttons[i].text = "%s   [TERPASANG]" % chicken_parts[i]
		elif not removed_all:
			_install_buttons[i].text = "%s   [TERKUNCI]" % chicken_parts[i]
		else:
			_install_buttons[i].text = "%s   [PASANG]" % chicken_parts[i]
	_status_label.text = "Organ mutasi bersih! Sekarang pasang organ ayam!" if removed_all else "Bersihkan semua organ mutasi terlebih dahulu!"

func _on_remove(i: int) -> void:
	if _removed[i]:
		return
	_removed[i] = true
	_sfx("click")
	_refresh()
	_check_done()

func _on_install(i: int) -> void:
	if _installed[i] or not _all_removed():
		return
	_installed[i] = true
	_sfx("zap")
	_refresh()
	_check_done()

func _check_done() -> void:
	if _all_removed() and _all_installed():
		completed.emit()

func debug_solve() -> void:
	for i in mutant_parts.size():
		_on_remove(i)
	for i in chicken_parts.size():
		_on_install(i)
