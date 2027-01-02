extends Control

@onready var joystick_area: Control = $joystick_area
@onready var aim_area: Control = $aim_area


signal analog_input(inpuh)
signal camera_input(yaw, pitch)


func _ready() -> void:
	(
	joystick_area
	.analog_output
	.connect(inp_passer)
	)
	(
	aim_area
	.camera_output
	.connect(cam_passer)
	)

func inp_passer(inp):
	analog_input.emit(inp)

func cam_passer(yaw, pitch):
	camera_input.emit(yaw, pitch)
