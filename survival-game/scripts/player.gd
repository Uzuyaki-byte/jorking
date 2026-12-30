extends CharacterBody3D


@onready var yaw: Node3D = $yaw
@onready var pitch: Node3D = $yaw/pitch
@onready var player: Node3D = $test_model
@onready var model: AnimationPlayer = $test_model/AnimationPlayer



@export var deadzone = 0.3



var speed = 34.6
var jump: float = 200.0
var acceleration: float = 2.5
var gravity: float = 9.8
var input_dir: Vector2 = Vector2.ZERO
var direction: Vector3 = Vector3.ZERO


enum player_states {idle, walking, sprinting, jumping, falling}
enum motion_staes {idle, walking, sprinting}
enum air_states {jumping, falling, sprint_jump, walk_jump, sprint_fall, walk_fall}
enum crouch_states {idle, crouch_walk, crouch_sprint}

var current_player_state
var current_motion_state
var current_air_state
var current_crouch_state

var previous_player_state
var previous_motion_state
var previous_air_state
var previous_crouch_state

var requested_player_state
var requested_motion_state
var requested_air_state
var requested_crouch_state

func player_state_identifier():
	pass

func motion_state_identifier():
	if input_dir:
		if Input.is_action_pressed("sprint"):
			requested_motion_state = motion_staes.sprinting
		else:
			requested_motion_state = motion_staes.walking
	else:
		requested_motion_state = motion_staes.idle

func crouch_state_identifier():
	if input_dir:
		if Input.is_action_pressed("sprint"):
			requested_crouch_state = crouch_states.crouch_sprint
		else:
			requested_crouch_state = crouch_states.crouch_walk
	else:
		requested_crouch_state = crouch_states.idle

func jump_state_identifier():
	match current_motion_state:
		motion_staes.idle:
			if velocity.y <= 0:
				requested_air_state = air_states.falling
			else:
				requested_air_state = air_states.jumping
		motion_staes.walking:
			if velocity.y <= 0:
				requested_air_state = air_states.walk_fall
			else:
				requested_air_state = air_states.walk_jump
		motion_staes.sprinting:
			if velocity.y <= 0:
				requested_air_state = air_states.sprint_fall
			else:
				requested_air_state = air_states.sprint_jump

func movement(delta: float):
	if not is_on_floor():
		velocity.y -= gravity * delta
	direction = yaw.basis * Vector3(input_dir.x, 0, input_dir.y).normalized()
	if direction:
		player.rotation.y = atan2(direction.x, direction.z)
		velocity.x = lerp(velocity.x, direction.x * speed, acceleration) * delta
		velocity.z = lerp(velocity.z, direction.z * speed, acceleration) * delta
	else:
		velocity.x = lerp(velocity.x, 0.0, acceleration) * delta
		velocity.z = lerp(velocity.z, 0.0, acceleration) * delta
	move_and_slide()

func _input(event: InputEvent) -> void:
	input_dir = Input.get_vector("strafe_left", "strafe_right", "forward", "backward", deadzone)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y += jump * delta
	movement(delta)
