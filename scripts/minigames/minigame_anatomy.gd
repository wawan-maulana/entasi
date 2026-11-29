extends MinigameBase
## MODUL 2 - ANATOMY RESTORATION: cabut semua organ mutasi, lalu pasang semua organ ayam.
## Organ = node Button di dalam "MutantButtons" dan "ChickenButtons". Ganti teks / tambah / hapus
## tombol langsung di editor; script menyesuaikan otomatis.

@export_group("Teks Tombol")
@export var suffix_remove: String = "[CABUT]"
@export var suffix_removed: String = "[TERBUANG]"
@export var suffix_locked: String = "[TERKUNCI]"
@export var suffix_install: String = "[PASANG]"
@export var suffix_installed: String = "[TERPASANG]"
@export_group("Teks Status")
@export var text_need_removal: String = "Bersihkan semua organ mutasi terlebih dahulu!"
@export var text_ready_install: String = "Organ mutasi bersih! Sekarang pasang organ ayam!"

@onready var _mutant_box: Control = %MutantButtons
@onready var _chicken_box: Control = %ChickenButtons
@onready var _status_label: Label = %StatusLabel

var _remove_buttons: Array[Button] = []
var _install_buttons: Array[Button] = []
var _remove_names: Array[String] = []
var _install_names: Array[String] = []
var _removed: Array[bool] = []
var _installed: Array[bool] = []

func _start() -> void:
	for child in _mutant_box.get_children():
		if child is Button:
			var i := _remove_buttons.size()
			_remove_buttons.append(child)
			_remove_names.append(child.text)
			_removed.append(false)
			child.pressed.connect(_on_remove.bind(i))
	for child in _chicken_box.get_children():
		if child is Button:
			var i := _install_buttons.size()
			_install_buttons.append(child)
			_install_names.append(child.text)
			_installed.append(false)
			child.pressed.connect(_on_install.bind(i))
	_refresh()

func _all_removed() -> bool:
	return not _removed.has(false)

func _all_installed() -> bool:
	return not _installed.has(false)

func _refresh() -> void:
	var removed_all := _all_removed()
	for i in _remove_buttons.size():
		_remove_buttons[i].disabled = _removed[i]
		_remove_buttons[i].text = "%s   %s" % [_remove_names[i], suffix_removed if _removed[i] else suffix_remove]
	for i in _install_buttons.size():
		_install_buttons[i].disabled = (not removed_all) or _installed[i]
		var suffix := suffix_installed if _installed[i] else (suffix_install if removed_all else suffix_locked)
		_install_buttons[i].text = "%s   %s" % [_install_names[i], suffix]
	_status_label.text = text_ready_install if removed_all else text_need_removal

func _on_remove(i: int) -> void:
	if _removed[i]:
		return
	_removed[i] = true
	_sfx("click")
	_refresh()
	Juice.pop(_remove_buttons[i], 1.15, 0.3)
	Juice.pop(_status_label, 1.1, 0.3)
	_check_done()

func _on_install(i: int) -> void:
	if _installed[i] or not _all_removed():
		return
	_installed[i] = true
	_sfx("zap")
	_refresh()
	Juice.pop(_install_buttons[i], 1.15, 0.3)
	_check_done()

func _check_done() -> void:
	if _all_removed() and _all_installed():
		completed.emit()

func debug_solve() -> void:
	for i in _remove_buttons.size():
		_on_remove(i)
	for i in _install_buttons.size():
		_on_install(i)
