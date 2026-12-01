extends CanvasLayer
## SceneTransition (Autoload). Pindah scene dengan fade.
##   SceneTransition.change_scene("res://scenes/main/main_menu.tscn")
## Tampilan = node "Fade" di scene_transition.tscn (ganti tekstur / warna / buat animasi sendiri).

@export var fade_time: float = 0.3

@onready var _fade: Control = %Fade

var _busy: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE

func change_scene(path: String) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = false
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, fade_time)
	await tw.finished
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_fade, "modulate:a", 0.0, fade_time)
	await tw2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
