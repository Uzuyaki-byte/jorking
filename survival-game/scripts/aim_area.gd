extends Control


@export var touch_aim_sensitivity = 0.01

signal camera_output(yaw, pitch)


var yawing = 0
var pitching = 0

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		yawing = (
			-event.relative.x
			*
			touch_aim_sensitivity
			)
		pitching = (
			-event.relative.y
			*
			touch_aim_sensitivity
			)
		camera_output.emit(yawing, pitching)
		yawing = 0
		pitching = 0
