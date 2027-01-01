extends Node3D


@onready var yaw: Node3D = $"."
@onready var pitch: Node3D = $pitch

var yaw_val
var pitch_val

@export_range(0.01, 1.0) var mouse_sensitivity: float = 0.05


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw_val= -event.relative.x * mouse_sensitivity
		pitch_val = -event.relative.y * mouse_sensitivity
		yaw.rotate_y(yaw_val)
		pitch.rotate_x(pitch_val)
		pitch.rotation.x = clamp(pitch.rotation.x, -PI/3, PI/4)
		yaw_val = 0
		pitch_val = 0
