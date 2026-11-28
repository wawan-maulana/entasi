extends SceneTree
## Alat bantu pengembang (BUKAN bagian game). Membuat ulang semua scene .tscn, tema UI,
## dan resource .tres dari nol. Jalankan dari folder project:
##   godot --headless --path . --import          (sekali, agar aset ter-import)
##   godot --headless --path . --script tools/build_project.gd
## Anda tidak perlu menjalankan ini untuk memakai / mengedit project secara normal.

const TEX_BG := "res://assets/backgrounds/factory_bg.png"
const TEX_CHICKEN := "res://assets/sprites/chicken.png"
const TEX_INCUBATOR := "res://assets/sprites/factory/incubator.png"
const TEX_DISPATCH := "res://assets/sprites/factory/dispatch.png"
const TEX_HEART_FULL := "res://assets/sprites/ui/heart_full.png"
const TEX_HEART_EMPTY := "res://assets/sprites/ui/heart_empty.png"
const TEX_LOGO := "res://assets/sprites/ui/logo.png"

const EMERALD := Color("#34d399")
const SLATE_TEXT := Color("#94a3b8")

var _owner: Node

func _initialize() -> void:
	_build_theme()
	_build_minigame_scenes()
	_build_mutant_scene()
	_build_resources()
	_build_settings_scene()
	_build_hud_scene()
	_build_factory_scene()
	_build_monitor_scene()
	_build_pause_scene()
	_build_game_over_scene()
	_build_game_scene()
	_build_main_menu_scene()
	print("BUILD SELESAI")
	quit()

# ================================================================= Helper
func _begin(root: Node, node_name: String) -> Node:
	root.name = node_name
	_owner = root
	return root

func _add(parent: Node, child: Node, node_name: String, unique: bool = false) -> Node:
	child.name = node_name
	parent.add_child(child)
	child.owner = _owner
	if unique:
		child.unique_name_in_owner = true
	return child

func _save_scene(root: Node, path: String) -> void:
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		push_error("Gagal pack %s (err %d)" % [path, err])
	err = ResourceSaver.save(packed, path)
	if err != OK:
		push_error("Gagal menyimpan %s (err %d)" % [path, err])
	print("scene: ", path)
	root.free()

func _load_scene(path: String) -> PackedScene:
	return ResourceLoader.load(path, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE) as PackedScene

func _save_res(res: Resource, path: String) -> void:
	res.take_over_path(path)
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("Gagal menyimpan %s (err %d)" % [path, err])
	print("resource: ", path)

func _full(c: Control) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)

func _rect(c: Control, al: float, at: float, ar: float, ab: float, ol: float = 0.0, ot: float = 0.0, or_: float = 0.0, ob: float = 0.0) -> void:
	c.anchor_left = al
	c.anchor_top = at
	c.anchor_right = ar
	c.anchor_bottom = ab
	c.offset_left = ol
	c.offset_top = ot
	c.offset_right = or_
	c.offset_bottom = ob

func _label(text: String, size_px: int = 16, color: Color = Color("#f8fafc"), align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align as HorizontalAlignment
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	return label

func _button(text: String, size_px: int = 18, min_size: Vector2 = Vector2.ZERO) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", size_px)
	return button

func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D

func _tex_rect(path: String, min_size: Vector2, keep_aspect: bool = true) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = _tex(path)
	rect.custom_minimum_size = min_size
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

func _box(bg: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, radius: int = 8, margin: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb

func _dim_overlay() -> ColorRect:
	var dim := ColorRect.new()
	dim.color = Color(0.008, 0.02, 0.09, 0.88)
	_full(dim)
	return dim

# ================================================================== Tema
func _build_theme() -> void:
	var theme := Theme.new()
	theme.default_font_size = 16
	# Label
	theme.set_color("font_color", "Label", Color("#f8fafc"))
	# Button
	theme.set_stylebox("normal", "Button", _box(Color("#334155"), Color("#475569"), 2, 10, 10))
	theme.set_stylebox("hover", "Button", _box(Color("#475569"), Color("#64748b"), 2, 10, 10))
	theme.set_stylebox("pressed", "Button", _box(Color("#1e293b"), Color("#475569"), 2, 10, 10))
	theme.set_stylebox("disabled", "Button", _box(Color("#1e293b"), Color("#334155"), 2, 10, 10))
	theme.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), EMERALD, 2, 10, 10))
	theme.set_color("font_color", "Button", Color("#f8fafc"))
	theme.set_color("font_hover_color", "Button", Color("#ffffff"))
	theme.set_color("font_pressed_color", "Button", Color("#e2e8f0"))
	theme.set_color("font_disabled_color", "Button", Color("#64748b"))
	# Panel
	theme.set_stylebox("panel", "PanelContainer", _box(Color(0.12, 0.16, 0.23, 0.92), Color("#334155"), 2, 14, 12))
	theme.set_stylebox("panel", "Panel", _box(Color(0.008, 0.02, 0.09, 0.8), Color("#334155"), 2, 18, 0))
	# ProgressBar
	theme.set_stylebox("background", "ProgressBar", _box(Color("#0f172a"), Color("#334155"), 1, 8, 0))
	theme.set_stylebox("fill", "ProgressBar", _box(EMERALD, Color(0, 0, 0, 0), 0, 8, 0))
	# HSlider
	var track := _box(Color("#065f46"), Color("#34d399"), 1, 6, 0)
	track.content_margin_top = 5
	track.content_margin_bottom = 5
	theme.set_stylebox("slider", "HSlider", track)
	var area := _box(Color("#10b981"), Color(0, 0, 0, 0), 0, 6, 0)
	area.content_margin_top = 5
	area.content_margin_bottom = 5
	theme.set_stylebox("grabber_area", "HSlider", area)
	theme.set_stylebox("grabber_area_highlight", "HSlider", area)
	_save_res(theme, "res://data/resources/ui_theme.tres")

# ============================================================== Minigame
func _build_minigame_scenes() -> void:
	for id in ["dna", "anatomy", "rhythm", "alchemy", "terminal"]:
		var root := Control.new()
		root.set_script(load("res://scripts/minigames/minigame_%s.gd" % id))
		_begin(root, "Minigame" + id.capitalize())
		_full(root)
		_save_scene(root, "res://scenes/minigames/minigame_%s.tscn" % id)

# ================================================================= Mutan
func _build_mutant_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/objects/mutant_entity.gd"))
	_begin(root, "Mutant")
	root.custom_minimum_size = Vector2(96, 96)
	root.size = Vector2(96, 96)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tag := _label("TAG", 11, Color("#e9d5ff"), HORIZONTAL_ALIGNMENT_CENTER)
	_add(root, tag, "TagLabel", true)
	_rect(tag, 0, 0, 1, 0, 0, 0, 0, 20)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sprite := _tex_rect(TEX_CHICKEN, Vector2(64, 64))
	_add(root, sprite, "Sprite", true)
	_rect(sprite, 0, 0, 0, 0, 16, 24, 80, 88)
	_save_scene(root, "res://scenes/objects/mutant.tscn")

# ============================================================== Resource
func _build_resources() -> void:
	var defs := [
		{"file": "mutant_dna", "id": "dna", "display": "Ayam Gelombang Ganda", "module": "1. DNA TUNING",
		 "hint": "Sejajarkan slider frekuensi ke wujud ayam.", "title": "MODUL 01: DNA FREQUENCY TUNING",
		 "desc": "Sejajarkan seluruh tuas genetik ke zona hijau!", "color": "#34d399"},
		{"file": "mutant_anatomy", "id": "anatomy", "display": "Ayam Tanduk Gurita", "module": "2. CABUT MUTASI",
		 "hint": "Buang organ aneh & pasang part ayam.", "title": "MODUL 02: ANATOMY RESTORATION",
		 "desc": "Buang organ mutasi merah, lalu pasang organ ayam!", "color": "#fb7185"},
		{"file": "mutant_rhythm", "id": "rhythm", "display": "Ayam Kristal Stabil", "module": "3. PULSE ZAP",
		 "hint": "Tembak gelombang tepat di zona hijau.", "title": "MODUL 03: FREQUENCY ZAPPING",
		 "desc": "Tekan TEMBAK saat jarum berada di zona target hijau!", "color": "#fbbf24"},
		{"file": "mutant_alchemy", "id": "alchemy", "display": "Ayam Beracun Ungu", "module": "4. SERUM MIX",
		 "hint": "Campur tetesan kimia sesuai resep penawar.", "title": "MODUL 04: ANTIDOTE SERUM MIXER",
		 "desc": "Teteskan cairan kimia sesuai urutan resep penawar!", "color": "#22d3ee"},
		{"file": "mutant_terminal", "id": "terminal", "display": "Ayam Glitch Cyber", "module": "5. DOS TERMINAL",
		 "hint": "Input urutan tombol arah reset sistem.", "title": "MODUL 05: DOS RESET SEQUENCE",
		 "desc": "Masukkan urutan kode arah untuk mereset sistem!", "color": "#c084fc"},
	]
	var config: Resource = load("res://scripts/data/game_config.gd").new()
	config.chicken_sprite = _tex(TEX_CHICKEN)
	for d in defs:
		var t: Resource = load("res://scripts/data/mutant_type.gd").new()
		t.id = d["id"]
		t.display_name = d["display"]
		t.module_name = d["module"]
		t.module_hint = d["hint"]
		t.minigame_title = d["title"]
		t.minigame_description = d["desc"]
		t.minigame_scene = _load_scene("res://scenes/minigames/minigame_%s.tscn" % d["id"])
		t.sprite = _tex("res://assets/sprites/mutants/%s.png" % d["file"])
		t.accent_color = Color(d["color"])
		_save_res(t, "res://data/resources/mutants/%s.tres" % d["file"])
		config.mutant_types.append(t)
	_save_res(config, "res://data/resources/game_config.tres")

# =============================================================== Settings
func _build_settings_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/ui/settings_panel.gd"))
	_begin(root, "SettingsPanel")
	_full(root)
	_add(root, _dim_overlay(), "Dim")
	var center := CenterContainer.new()
	_full(center)
	_add(root, center, "Center")
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 0)
	_add(center, panel, "Panel")
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	_add(panel, box, "Box")
	_add(box, _label("PENGATURAN AUDIO", 26, EMERALD, HORIZONTAL_ALIGNMENT_CENTER), "Title")
	for row_def in [["Master", "MasterSlider"], ["Musik", "MusicSlider"], ["SFX", "SfxSlider"]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_add(box, row, "Row" + row_def[0])
		var name_label := _label(row_def[0], 18)
		name_label.custom_minimum_size = Vector2(90, 0)
		_add(row, name_label, "Label" + row_def[0])
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = 1.0
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.custom_minimum_size = Vector2(240, 24)
		_add(row, slider, row_def[1], true)
	var back := _button("KEMBALI", 20, Vector2(0, 46))
	_add(box, back, "BackButton", true)
	root.visible = false
	_save_scene(root, "res://scenes/ui/settings_panel.tscn")

# ===================================================================== HUD
func _build_hud_scene() -> void:
	var root := VBoxContainer.new()
	root.set_script(load("res://scripts/ui/hud.gd"))
	_begin(root, "Hud")
	root.add_theme_constant_override("separation", 8)
	root.set("heart_full", _tex(TEX_HEART_FULL))
	root.set("heart_empty", _tex(TEX_HEART_EMPTY))

	var header := PanelContainer.new()
	_add(root, header, "HeaderPanel")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_add(header, row, "HeaderRow")
	_add(row, _tex_rect(TEX_LOGO, Vector2(46, 46)), "Logo")

	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_add(row, title_box, "TitleBox")
	_add(title_box, _label("BACK TO BASIC", 22, EMERALD), "TitleLabel")
	_add(title_box, _label("Protokol Restorasi Ayam Murni v1.0", 12, SLATE_TEXT), "SubtitleLabel")

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add(row, spacer, "Spacer")

	var score_box := VBoxContainer.new()
	_add(row, score_box, "ScoreBox")
	_add(score_box, _label("AYAM DIKIRIM", 12, SLATE_TEXT, HORIZONTAL_ALIGNMENT_CENTER), "ScoreCaption")
	_add(score_box, _label("0", 32, EMERALD, HORIZONTAL_ALIGNMENT_CENTER), "ScoreLabel", true)

	var lives_wrap := VBoxContainer.new()
	_add(row, lives_wrap, "LivesWrap")
	_add(lives_wrap, _label("INTEGRITAS LAB", 12, SLATE_TEXT, HORIZONTAL_ALIGNMENT_CENTER), "LivesCaption")
	var lives := HBoxContainer.new()
	lives.alignment = BoxContainer.ALIGNMENT_CENTER
	lives.add_theme_constant_override("separation", 4)
	_add(lives_wrap, lives, "LivesBox", true)

	var sfx := _button("SFX: ON", 14, Vector2(100, 0))
	sfx.focus_mode = Control.FOCUS_NONE
	_add(row, sfx, "SfxButton", true)
	var pause := _button("PAUSE [P]", 14, Vector2(100, 0))
	pause.focus_mode = Control.FOCUS_NONE
	_add(row, pause, "PauseButton", true)

	var toast := PanelContainer.new()
	_add(root, toast, "ToastPanel", true)
	var toast_label := _label("Siap memulai shift...", 16, Color("#fcd34d"), HORIZONTAL_ALIGNMENT_CENTER)
	_add(toast, toast_label, "ToastLabel", true)
	_save_scene(root, "res://scenes/ui/hud.tscn")

# ================================================================= Factory
func _zone_panel(parent: Node, node_name: String, icon_path: String, caption: String, border: Color, grad: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(grad, border, 2, 16, 8))
	_add(parent, panel, node_name)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	_add(panel, box, "Box")
	var icon := _tex_rect(icon_path, Vector2(64, 64))
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_add(box, icon, "Icon")
	_add(box, _label(caption, 14, border.lightened(0.4), HORIZONTAL_ALIGNMENT_CENTER), "Caption")
	return panel

func _build_factory_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/gameplay/factory_view.gd"))
	_begin(root, "FactoryView")
	root.custom_minimum_size = Vector2(0, 340)

	var layout := VBoxContainer.new()
	_full(layout)
	layout.add_theme_constant_override("separation", 6)
	_add(root, layout, "Layout")

	var zones := HBoxContainer.new()
	_add(layout, zones, "ZoneLabels")
	for z in [["INKUBATOR MUTAN", Color("#c084fc"), HORIZONTAL_ALIGNMENT_LEFT],
			["MESIN DE-MUTASI", Color("#fbbf24"), HORIZONTAL_ALIGNMENT_CENTER],
			["PINTU KIRIM", EMERALD, HORIZONTAL_ALIGNMENT_RIGHT]]:
		var label := _label(z[0], 14, z[1], z[2])
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_add(zones, label, "Zone" + z[0].substr(0, 4))

	var stage := Panel.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size = Vector2(0, 300)
	stage.clip_contents = true
	_add(layout, stage, "Stage")

	var belt := ConveyorBelt.new()
	belt.set_script(load("res://scripts/objects/conveyor_belt.gd"))
	_add(stage, belt, "Belt", true)
	_rect(belt, 0, 1, 1, 1, 0, -42, 0, -14)

	# Inkubator
	var incubator := _zone_panel(stage, "Incubator", TEX_INCUBATOR, "INCUBATOR\nUNIT-01", Color("#a855f7"), Color(0.23, 0.03, 0.46, 0.8))
	_rect(incubator, 0, 0.5, 0, 0.5, 16, -105, 136, 95)
	var progress := ProgressBar.new()
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(0, 10)
	progress.add_theme_stylebox_override("fill", _box(Color("#a855f7"), Color(0, 0, 0, 0), 0, 6, 0))
	_add(incubator.get_node("Box"), progress, "SpawnProgress", true)

	# Mesin tengah
	var machine := PanelContainer.new()
	_add(stage, machine, "Machine", true)
	_rect(machine, 0.5, 0.5, 0.5, 0.5, -95, -120, 95, 100)
	var mbox := VBoxContainer.new()
	mbox.add_theme_constant_override("separation", 8)
	_add(machine, mbox, "Box")
	var top := HBoxContainer.new()
	_add(mbox, top, "Top")
	var scan := _label("SCANNER", 12, SLATE_TEXT)
	scan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add(top, scan, "ScannerLabel")
	var dot := ColorRect.new()
	dot.color = Color("#64748b")
	dot.custom_minimum_size = Vector2(10, 10)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_add(top, dot, "StatusDot", true)
	var screen := PanelContainer.new()
	screen.custom_minimum_size = Vector2(0, 70)
	screen.add_theme_stylebox_override("panel", _box(Color("#022c22"), Color(0.03, 0.47, 0.34, 0.7), 1, 8, 6))
	_add(mbox, screen, "Screen")
	var status := _label("MENUNGGU SUBJEK", 13, EMERALD, HORIZONTAL_ALIGNMENT_CENTER)
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_add(screen, status, "MachineStatusLabel", true)
	var open_btn := _button("AKSES MONITOR", 14, Vector2(0, 44))
	open_btn.disabled = true
	open_btn.focus_mode = Control.FOCUS_NONE
	_add(mbox, open_btn, "OpenMonitorButton", true)

	# Pintu kirim
	var dispatch := _zone_panel(stage, "Dispatch", TEX_DISPATCH, "DISPATCH\nGATE", EMERALD, Color(0.02, 0.18, 0.13, 0.8))
	_rect(dispatch, 1, 0.5, 1, 0.5, -136, -105, -16, 95)
	_add(dispatch.get_node("Box"), _label("HANYA AYAM!", 11, Color("#34d399"), HORIZONTAL_ALIGNMENT_CENTER), "Hint")

	var layer := Control.new()
	_full(layer)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(stage, layer, "EntitiesLayer", true)
	_save_scene(root, "res://scenes/gameplay/factory_view.tscn")

# ================================================================= Monitor
func _build_monitor_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/ui/monitor_screen.gd"))
	_begin(root, "Monitor")
	_full(root)
	_add(root, _dim_overlay(), "Dim")
	var center := CenterContainer.new()
	_full(center)
	_add(root, center, "Center")
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(780, 0)
	frame.add_theme_stylebox_override("panel", _box(Color("#1e293b"), Color("#475569"), 4, 24, 16))
	_add(center, frame, "Frame")
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	_add(frame, content, "Content")

	var bezel := HBoxContainer.new()
	bezel.add_theme_constant_override("separation", 10)
	_add(content, bezel, "Bezel")
	var red := ColorRect.new()
	red.color = Color("#ef4444")
	red.custom_minimum_size = Vector2(12, 12)
	red.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_add(bezel, red, "RedDot")
	var bezel_title := _label("BIO-RESTORE TERMINAL // CLAMP ACTIVE", 20, EMERALD)
	bezel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add(bezel, bezel_title, "BezelTitle")
	var close_btn := _button("KELUAR [ESC]", 14, Vector2(120, 0))
	close_btn.focus_mode = Control.FOCUS_NONE
	_add(bezel, close_btn, "CloseButton", true)

	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.value = 100.0
	bar.custom_minimum_size = Vector2(0, 14)
	bar.add_theme_stylebox_override("fill", _box(Color("#fbbf24"), Color(0, 0, 0, 0), 0, 8, 0))
	_add(content, bar, "ClampBar", true)

	var info := HBoxContainer.new()
	_add(content, info, "InfoRow")
	var info_label := _label("DAYA PENJEPIT MESIN (OTOMATIS LEPAS JIKA HABIS)", 12, SLATE_TEXT)
	info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add(info, info_label, "InfoLabel")
	_add(info, _label("SUBJEK: ???", 12, Color("#fcd34d")), "SubjectLabel", true)

	var crt := PanelContainer.new()
	crt.custom_minimum_size = Vector2(0, 360)
	_add(content, crt, "CrtPanel", true)
	var crt_box := VBoxContainer.new()
	crt_box.add_theme_constant_override("separation", 8)
	_add(crt, crt_box, "CrtBox")
	var crt_header := HBoxContainer.new()
	_add(crt_box, crt_header, "CrtHeader")
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add(crt_header, title_box, "TitleBox")
	_add(title_box, _label("MODUL", 22, Color("#6ee7b7")), "TitleLabel", true)
	_add(title_box, _label("Deskripsi", 13, Color("#34d399")), "DescLabel", true)
	var icon := _tex_rect(TEX_CHICKEN, Vector2(48, 48))
	_add(crt_header, icon, "MutantIcon", true)
	_add(crt_box, HSeparator.new(), "Separator")
	var holder := Control.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.custom_minimum_size = Vector2(0, 320)
	_add(crt_box, holder, "MinigameHolder", true)
	root.visible = false
	_save_scene(root, "res://scenes/ui/monitor.tscn")

# ============================================================ Pause & Over
func _build_pause_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/ui/pause_menu.gd"))
	_begin(root, "PauseMenu")
	_full(root)
	_add(root, _dim_overlay(), "Dim")
	var center := CenterContainer.new()
	_full(center)
	_add(root, center, "Center")
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(380, 0)
	_add(center, panel, "Panel")
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_add(panel, box, "Box")
	_add(box, _label("PAUSE", 30, EMERALD, HORIZONTAL_ALIGNMENT_CENTER), "Title")
	_add(box, _button("LANJUTKAN", 20, Vector2(0, 48)), "ResumeButton", true)
	_add(box, _button("ULANGI SHIFT", 20, Vector2(0, 48)), "RestartButton", true)
	_add(box, _button("PENGATURAN", 20, Vector2(0, 48)), "SettingsButton", true)
	_add(box, _button("MENU UTAMA", 20, Vector2(0, 48)), "QuitButton", true)
	var settings := _load_scene("res://scenes/ui/settings_panel.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	_add(root, settings, "Settings", true)
	root.visible = false
	_save_scene(root, "res://scenes/ui/pause_menu.tscn")

func _build_game_over_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/ui/game_over_screen.gd"))
	_begin(root, "GameOver")
	_full(root)
	_add(root, _dim_overlay(), "Dim")
	var center := CenterContainer.new()
	_full(center)
	_add(root, center, "Center")
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(480, 0)
	panel.add_theme_stylebox_override("panel", _box(Color("#1e293b"), Color("#f43f5e"), 3, 22, 24))
	_add(center, panel, "Panel")
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	_add(panel, box, "Box")
	_add(box, _label("KONTAMINASI TERDETEKSI!", 28, Color("#fb7185"), HORIZONTAL_ALIGNMENT_CENTER), "Title")
	var msg := _label("Terlalu banyak hewan mutan lolos ke pintu kirim atau meledak di pabrik.", 15, Color("#cbd5e1"), HORIZONTAL_ALIGNMENT_CENTER)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(420, 0)
	_add(box, msg, "Message")
	var score_panel := PanelContainer.new()
	score_panel.add_theme_stylebox_override("panel", _box(Color("#0f172a"), Color("#334155"), 1, 16, 14))
	_add(box, score_panel, "ScorePanel")
	var score_box := VBoxContainer.new()
	_add(score_panel, score_box, "ScoreBox")
	_add(score_box, _label("TOTAL AYAM BERHASIL DIRESTORASI", 12, SLATE_TEXT, HORIZONTAL_ALIGNMENT_CENTER), "ScoreCaption")
	_add(score_box, _label("0", 56, EMERALD, HORIZONTAL_ALIGNMENT_CENTER), "FinalScoreLabel", true)
	_add(box, _button("ULANGI SHIFT BARU", 20, Vector2(0, 50)), "RestartButton", true)
	_add(box, _button("MENU UTAMA", 18, Vector2(0, 44)), "MenuButton", true)
	root.visible = false
	_save_scene(root, "res://scenes/ui/game_over.tscn")

# ===================================================================== Game
func _build_game_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/gameplay/game_controller.gd"))
	_begin(root, "Game")
	_full(root)
	root.set("config", ResourceLoader.load("res://data/resources/game_config.tres", "", ResourceLoader.CACHE_MODE_REPLACE))
	root.set("mutant_scene", _load_scene("res://scenes/objects/mutant.tscn"))

	var bg := TextureRect.new()
	bg.texture = _tex(TEX_BG)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(bg)
	_add(root, bg, "Background")

	var margin := MarginContainer.new()
	_full(margin)
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 16)
	_add(root, margin, "Margin")
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	_add(margin, content, "Content")

	_add(content, _load_scene("res://scenes/ui/hud.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE), "Hud", true)
	var factory := _load_scene("res://scenes/gameplay/factory_view.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	factory.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_add(content, factory, "FactoryView", true)
	var tip := _label("Tips: klik AKSES MONITOR (atau tekan SPASI / ENTER) saat mutan berada di zona mesin tengah!", 13, SLATE_TEXT)
	_add(content, tip, "TipLabel", true)
	var legend := HBoxContainer.new()
	legend.add_theme_constant_override("separation", 8)
	_add(content, legend, "Legend", true)

	_add(root, _load_scene("res://scenes/ui/monitor.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE), "Monitor", true)
	_add(root, _load_scene("res://scenes/ui/pause_menu.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE), "PauseMenu", true)
	_add(root, _load_scene("res://scenes/ui/game_over.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE), "GameOver", true)
	_save_scene(root, "res://scenes/gameplay/game.tscn")

# ================================================================ Main menu
func _build_main_menu_scene() -> void:
	var root := Control.new()
	root.set_script(load("res://scripts/ui/main_menu.gd"))
	_begin(root, "MainMenu")
	_full(root)
	root.set("game_scene", "res://scenes/gameplay/game.tscn")

	var bg := TextureRect.new()
	bg.texture = _tex(TEX_BG)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full(bg)
	_add(root, bg, "Background")

	var center := CenterContainer.new()
	_full(center)
	_add(root, center, "Center")
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_add(center, box, "Box")
	var logo := _tex_rect(TEX_LOGO, Vector2(128, 128))
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_add(box, logo, "Logo")
	_add(box, _label("BACK TO BASIC", 56, EMERALD, HORIZONTAL_ALIGNMENT_CENTER), "TitleLabel")
	_add(box, _label("Protokol Restorasi Ayam Murni v1.0", 18, SLATE_TEXT, HORIZONTAL_ALIGNMENT_CENTER), "SubtitleLabel")
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 16)
	_add(box, gap, "Gap")
	_add(box, _button("MULAI SHIFT", 22, Vector2(340, 54)), "StartButton", true)
	_add(box, _button("PENGATURAN", 20, Vector2(340, 48)), "SettingsButton", true)
	_add(box, _button("KELUAR", 20, Vector2(340, 48)), "QuitButton", true)
	var gap2 := Control.new()
	gap2.custom_minimum_size = Vector2(0, 16)
	_add(box, gap2, "Gap2")
	var how := _label("Mutan yang lolos ke Pintu Kirim mengurangi nyawa. Restorasi mutan lewat monitor di zona mesin tengah.\nSPASI / ENTER: buka monitor   |   ESC: tutup monitor / pause   |   Panah atau WASD: minigame terminal", 13, SLATE_TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.custom_minimum_size = Vector2(640, 0)
	_add(box, how, "HowToLabel")

	_add(root, _load_scene("res://scenes/ui/settings_panel.tscn").instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE), "Settings", true)
	_save_scene(root, "res://scenes/main/main_menu.tscn")
