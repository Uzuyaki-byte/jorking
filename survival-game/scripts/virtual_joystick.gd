extends Control

@onready var origin: Marker2D = $Marker2D
@onready var knob: Sprite2D = $knob
@onready var ring: Sprite2D = $ring


signal analog_output(analog_input)


var analog_input


func _ready() -> void:
	ring.position = origin.position
	knob.position = origin.position


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		if (
		event
		.position
		.distance_to(origin.position)
		> 128
		):
			knob.position = (
				origin.position
				+
				((event.position - origin.position)
				.normalized()
				* 128)
			)
		else:
			knob.position = (
				event.position
			)
	elif event is InputEventScreenTouch:
		if (
		event
		.position
		.distance_to(origin.position)
		> 128
		):
			knob.position = (
				origin.position
				+
				((event.position - origin.position)
				.normalized()
				* 128)
			)
		else:
			knob.position = (
				event.position
			)
		if not event.pressed:
			knob.position = (
				origin.position
			)
	analog_input = (
		-knob
		.position
		.direction_to(origin.position)
		.normalized()
	)
	analog_output.emit(analog_input)
