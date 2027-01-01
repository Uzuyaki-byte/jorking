extends Control

@onready var joystick_area: Control = $joystick_area
@onready var aim_area: Control = $aim_area


@export var touch_aim_sensitivity = 0.05

signal analog_input(x, y)
signal camera_input(yaw, pitch)


func _ready() -> void:
	pass



func _gui_input(event: InputEvent) -> void:
	analog_input.emit(joystick_area.analog_output.connect())
