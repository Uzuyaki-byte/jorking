extends CharacterBody3D


@onready var yaw: Node3D = $yaw
@onready var pitch: Node3D = $yaw/pitch
@onready var player: Node3D = $test_model
@onready var model: AnimationPlayer = $test_model/AnimationPlayer
@onready var label: Label = $Label
@onready var touch: Control = $touchscreen_ui


@export var deadzone = 0.3


var speed = 2
var walk_speed = 2
var sprint_speed = 4
var jump: float = 5
var acceleration: float = 0.5
var gravity: float = 9
var input_dir: Vector2 = Vector2.ZERO
var direction: Vector3 = Vector3.ZERO


enum player_states {in_motion, in_air, crouching}
enum motion_states {idle, walking, sprinting}
enum air_states {jumping, falling}
enum jump_states {idle_jump, sprint_jump, walk_jump}
enum fall_states {idle_fall, sprint_fall, walk_fall}
enum crouch_states {idle, crouch_walk, crouch_sprint}

var current_player_state = player_states.in_air
var current_motion_state = motion_states.idle
var current_air_state = air_states.falling
var current_jump_state = jump_states.walk_jump
var current_fall_state = fall_states.walk_fall
var current_crouch_state = crouch_states.idle

var previous_player_state
var previous_motion_state
var previous_air_state
var previous_jump_state
var previous_fall_state
var previous_crouch_state

var requested_player_state = player_states.in_air
var requested_motion_state = motion_states.idle
var requested_air_state = air_states.falling
var requested_jump_state = jump_states.walk_jump
var requested_fall_state = fall_states.walk_fall
var requested_crouch_state = crouch_states.idle

func anim_player():
	match current_player_state:
		player_states.in_motion:
			match current_motion_state:
				motion_states.idle:
					model.play("Idle_A")
				motion_states.walking:
					model.play("Walk")
				motion_states.sprinting:
					model.play("Run_Anime")
		player_states.in_air:
			match current_air_state:
				air_states.jumping:
					match current_jump_state:
						jump_states.idle_jump:
							model.play("Jump_air")
						jump_states.walk_jump:
							model.play("Jump_Start")
						jump_states.sprint_jump:
							model.play("Run_Jump")
				air_states.falling:
					match current_fall_state:
						fall_states.idle_fall:
							model.play("Freefall")
						fall_states.walk_fall:
							model.play("Fall_Tumbling")
						fall_states.sprint_fall:
							model.play("Freefall", -1, 2.0)
		player_states.crouching:
			match current_crouch_state:
				crouch_states.idle:
					model.play("Crouch_Idle")
				crouch_states.crouch_walk:
					model.play("Crouch_Walk")
				crouch_states.crouch_sprint:
					model.play("Run_Stealth")

func state_identifier():
	previous_player_state = current_player_state
	previous_motion_state = current_motion_state
	previous_air_state = current_air_state
	previous_jump_state = current_jump_state
	previous_fall_state = current_fall_state
	previous_crouch_state = current_crouch_state
	player_state_identifier()
	current_player_state = requested_player_state
	current_motion_state = requested_motion_state
	current_air_state = requested_air_state
	current_jump_state = requested_jump_state
	current_fall_state = requested_fall_state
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
			if is_on_floor():
				requested_player_state = player_states.in_motion
		player_states.crouching:
			crouch_state_identifier()
			if Input.is_action_just_pressed("crouch") or Input.is_action_just_pressed("jump"):
				requested_player_state = player_states.in_motion
			if not is_on_floor():
				requested_player_state = player_states.in_air

func motion_state_identifier():
	if input_dir:
		if Input.is_action_pressed("sprint"):
			requested_motion_state = motion_states.sprinting
		else:
			requested_motion_state = motion_states.walking
	else:
		requested_motion_state = motion_states.idle

func crouch_state_identifier():
	if input_dir:
		if Input.is_action_pressed("sprint"):
			requested_crouch_state = crouch_states.crouch_sprint
		else:
			requested_crouch_state = crouch_states.crouch_walk
	else:
		requested_crouch_state = crouch_states.idle

func air_state_identifier():
	if velocity.y >=0:
		jump_state_identifier()
		requested_air_state = air_states.jumping
	else:
		fall_state_identifier()
		requested_air_state = air_states.falling

func jump_state_identifier():
	match current_motion_state:
		motion_states.idle:
			requested_jump_state = jump_states.idle_jump
		motion_states.walking:
			requested_jump_state = jump_states.walk_jump
		motion_states.sprinting:
			requested_jump_state = jump_states.sprint_jump

func fall_state_identifier():
	match current_motion_state:
		motion_states.idle:
			requested_fall_state = fall_states.idle_fall
		motion_states.walking:
			requested_fall_state = fall_states.walk_fall
		motion_states.sprinting:
			requested_fall_state = fall_states.sprint_fall

func movement(delta):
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
			velocity.z = lerp(velocity.z, direction.z * speed, acceleration)
			velocity.x = lerp(velocity.x, direction.x * speed, acceleration)
		else:
			velocity.x = lerp(velocity.x, 0.0, acceleration)
			velocity.z = lerp(velocity.z, 0.0, acceleration)
	move_and_slide()

func _update_label() -> void:
	if label == null:
		return

	var player_name := str(player_states.keys()[current_player_state])
	var motion_name := str(motion_states.keys()[current_motion_state])
	var air_name := str(air_states.keys()[current_air_state])
	var crouch_name := str(crouch_states.keys()[current_crouch_state])

	var detail := motion_name
	match current_player_state:
		player_states.crouching:
			detail = crouch_name
		player_states.in_air:
			var sub := str(jump_states.keys()[current_jump_state]) if current_air_state == air_states.jumping else str(fall_states.keys()[current_fall_state])
			detail = "%s (%s)" % [air_name, sub]

	label.text = "Player: %s [%s]\nMotion: %s | Crouch: %s | Air: %s" % [
		player_name,
		detail,
		motion_name,
		crouch_name,
		air_name,
	]

func virtual_joystick_inp(inpuh):
	input_dir = inpuh

func _ready() -> void:
	(
	touch
	.analog_input
	.connect(virtual_joystick_inp)
	)

func _input(event: InputEvent) -> void:
	input_dir = Input.get_vector("strafe_left", "strafe_right", "forward", "backward", deadzone)

func _physics_process(delta: float) -> void:
	match current_player_state:
		player_states.in_motion:
			if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y += jump
			movement(delta)
		player_states.crouching:
			movement(delta)
		player_states.in_air:
			if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y += jump
			movement(delta)
	state_identifier()
	anim_player()
	_update_label()
