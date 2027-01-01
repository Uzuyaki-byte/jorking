extends Control


signal camera_output(yaw, pitch)


var yawing = 0
var pitching = 0
var prev_event_pos = Vector2.ZERO

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		prev_event_pos = event.position
		yawing = -event.relative.x
		pitching = -event.relative.y
		camera_output.emit(yawing, pitching)
	if event is InputEventScreenTouch:
		if not event.pressed:
			yawing = 0
			pitching = 0
			prev_event_pos = Vector2.ZERO
		camera_output.emit(yawing, pitching)
