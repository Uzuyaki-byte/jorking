extends CharacterBody3D


@onready var yaw: Node3D = $yaw
@onready var pitch: Node3D = $yaw/pitch
@onready var player: Node3D = $test_model
@onready var model: AnimationPlayer = $test_model/AnimationPlayer



@export var deadzone = 0.3



var speed = 34.6
var walk_speed = 34.6
var sprint_speed = 99.5
var jump: float = 200.0
var acceleration: float = 2.5
var gravity: float = 9.8
var input_dir: Vector2 = Vector2.ZERO
var direction: Vector3 = Vector3.ZERO


enum player_states {in_motion, in_air, crouching, hold}
enum motion_staes {idle, walking, sprinting, hold}
enum air_states {jumping, falling, sprint_jump, walk_jump, sprint_fall, walk_fall, hold}
enum crouch_states {idle, crouch_walk, crouch_sprint, hold}

var current_player_state = player_states.in_air
var current_motion_state = motion_staes.idle
var current_air_state = air_states.falling
var current_crouch_state = crouch_states.idle

var previous_player_state
var previous_motion_state
var previous_air_state
var previous_crouch_state

var requested_player_state = player_states.in_air
var requested_motion_state = motion_staes.idle
var requested_air_state = air_states.falling
var requested_crouch_state = crouch_states.idle

func state_identifier():
	previous_player_state = current_player_state
	previous_motion_state = current_motion_state
	previous_air_state = current_air_state
	previous_crouch_state = current_crouch_state
	player_state_identifier()
	current_player_state = requested_player_state
	current_motion_state = requested_motion_state
	current_air_state = requested_air_state
	current_crouch_state = requested_crouch_state

func player_state_identifier():
	match current_player_state:
		player_states.in_motion:
			motion_state_identifier()
			if Input.is_action_just_pressed("crouch"):
				requested_player_state = player_states.crouching
			if Input.is_action_just_pressed("jump") or not is_on_floor():
				requested_player_state = player_states.in_air
		player_states.in_air:
			air_state_identifier()
		player_states.crouching:
			crouch_state_identifier()
			if Input.is_action_just_pressed("crouch"):
				requested_player_state = player_states.in_motion
			if not is_on_floor():
				requested_player_state = player_states.in_air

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

func air_state_identifier():
	match current_player_state:
		player_states.in_motion:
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
		player_states.crouching:
			match current_crouch_state:
				crouch_states.idle:
					if velocity.y <= 0:
						requested_air_state = air_states.falling
					else:
						requested_air_state = air_states.jumping
				crouch_states.crouch_walk:
					if velocity.y <= 0:
						requested_air_state = air_states.falling
					else:
						requested_air_state = air_states.jumping
				crouch_states.crouch_sprint:
					if velocity.y <= 0:
						requested_air_state = air_states.falling
					else:
						requested_air_state = air_states.jumping

func movement(delta: float):
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		direction = yaw.basis * Vector3(input_dir.x, 0, input_dir.y).normalized()
		if Input.is_action_pressed("sprint"):
			speed = sprint_speed
		else:
			speed = walk_speed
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

func _process(delta: float) -> void:
	state_identifier()

func _physics_process(delta: float) -> void:
	match current_player_state:
		player_states.in_motion:
			if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y += jump * delta
			movement(delta)
		player_states.crouching:
			movement(delta)
		player_states.in_air:
			if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y += jump * delta
			movement(delta)
