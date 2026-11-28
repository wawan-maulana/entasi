class_name ArrowButton
extends Button
## Tombol arah di minigame terminal. Punya anak node "Icon" (ArrowIcon) yang mengatur arah panah.
## `action` = nama aksi di Input Map (Project Settings > Input Map).

@export var action: String = "move_up"

@onready var _icon: ArrowIcon = $Icon

func get_direction() -> Vector2:
	return _icon.direction
