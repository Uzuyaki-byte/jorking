extends Node3D


@onready var yaw: Node3D = $"."
@onready var pitch: Node3D = $pitch

@export_range(0.01, 1.0) var mouse_sensitivity: float = 0.05


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch.rotate_x(-event.relative.y * mouse_sensitivity)
		pitch.rotation.x = clamp(pitch.rotation.x, -PI/3, PI/4)
