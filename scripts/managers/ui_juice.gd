extends Node
## UiJuice (Autoload). Memberi SEMUA tombol di game efek hover/klik secara otomatis:
## membesar saat disorot, menciut saat ditekan, plus suara "UiHover" dan "UiClick".
## Ubah angka di bawah untuk mengatur rasanya. Tombol bisa dikecualikan dengan
## `button.set_meta("no_juice", true)`; suara klik dimatikan dengan meta "silent".

const HOVER_SCALE := 1.06
const PRESS_SCALE := 0.94
const TIME := 0.12

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_setup(node)

func _setup(button: BaseButton) -> void:
	if button.has_meta("_juice_ready") or button.has_meta("no_juice"):
		return
	button.set_meta("_juice_ready", true)
	button.resized.connect(func() -> void: button.pivot_offset = button.size * 0.5)
	button.mouse_entered.connect(_on_hover.bind(button))
	button.mouse_exited.connect(_scale_to.bind(button, 1.0))
	button.button_down.connect(_scale_to.bind(button, PRESS_SCALE))
	button.button_up.connect(_on_release.bind(button))
	button.pressed.connect(_on_pressed.bind(button))

func _on_hover(button: BaseButton) -> void:
	if button.disabled:
		return
	_scale_to(button, HOVER_SCALE)
	AudioManager.play_sfx("uihover")

func _on_release(button: BaseButton) -> void:
	_scale_to(button, HOVER_SCALE if button.is_hovered() else 1.0)

func _on_pressed(button: BaseButton) -> void:
	if button.has_meta("silent") or _inside_minigame(button):
		return
	AudioManager.play_sfx("uiclick")

func _scale_to(button: BaseButton, target: float) -> void:
	if not is_instance_valid(button) or not button.is_inside_tree():
		return
	button.pivot_offset = button.size * 0.5
	var tw := button.create_tween()
	tw.tween_property(button, "scale", Vector2.ONE * target, TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _inside_minigame(node: Node) -> bool:
	var parent := node.get_parent()
	while parent != null:
		if parent is MinigameBase:
			return true
		parent = parent.get_parent()
	return false
