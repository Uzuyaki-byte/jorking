extends CharacterBody3D

@onready var test_model: Node3D = $test_model
@onready var yaw: Node3D = $yaw
@onready var pitch: Node3D = $yaw/pitch
@onready var ray_cast_3d: RayCast3D = $RayCast3D


@export var speeds = {
	"walk" : 5.0,
	"sprint" : 7.0,
	"crouch_walk" : 2.0,
	"crouch_sprint" : 6.0,
	"jump" : 4.5
}
@export var mouse_sensitivity: float  = 0.5


var SPEED = speeds.walk_speed
var JUMP = speeds.jump_speed
enum motion_states {idle, walking, sprinting}
enum crouch_states {crouch_idle, crouch_walk, crouch_sprint}
enum jump_states {jumping, falling, walk_jump, sprint_jump}
enum player_states {motion, jumping, crouching, fighting, crafting, farming}
var current_motion_state = motion_states.idle
var current_jump_state = jump_states.jumping
var current_crouch_state = crouch_states.crouch_idle
var current_player_state = player_states.motion
var previous_motion_state
var previous_jump_state
var previous_crouch_state
var previous_player_state
var requested_motion_state
var requested_jump_state
var requested_crouch_state
var requested_player_state
var current_state
var previous_state
var input_dir: Vector2 = Vector2.ZERO
var direction: Vector3 = Vector3.ZERO


func anim_player(state):
	pass

func state_machine():
	previous_motion_state = current_motion_state
	previous_crouch_state = current_crouch_state
	previous_jump_state = current_jump_state
	previous_player_state = current_player_state
	player_state_identifier()
	motion_state_identifier()
	crouch_state_identifier()
	jump_state_identifier()


func player_state_identifier():
	match current_player_state:
		player_states.motion:
			if not is_on_floor():
				requested_player_state = player_states.jumping
			if Input.is_action_just_pressed("jump"):
				requested_player_state = player_states.jumping
			if Input.is_action_just_pressed("crouch"):
				requested_player_state = player_states.crouching
		player_states.jumping:
			if is_on_floor():
				requested_player_state = player_states.motion
		player_states.crouching:
			if not is_on_floor():
				requested_player_state = player_states.jumping
			if not ray_cast_3d.is_colliding():
				if Input.is_action_just_pressed("crouch"):
					requested_player_state = player_states.motion

func motion_state_identifier():
	if input_dir:
		if Input.is_action_pressed("sprint"):
			SPEED = speeds.sprint
			requested_motion_state = motion_states.sprinting
		else:
			SPEED = speeds.walk
			requested_motion_state = motion_states.walking
	else:
		requested_motion_state = motion_states.idle

func jump_state_identifier():
	if not velocity.y > 0:
		requested_jump_state = jump_states.falling
	else:
		match current_motion_state:
			motion_states.sprinting:
				requested_jump_state = jump_states.sprint_jump
			motion_states.walking:
				requested_jump_state = jump_states.walk_jump
			motion_states.idle:
				requested_jump_state = jump_states.jumping

func crouch_state_identifier():
	if input_dir:
		if Input.is_action_pressed("sprint"):
			SPEED = speeds.crouch_sprint
			requested_crouch_state = crouch_states.crouch_sprint
		else:
			SPEED = speeds.crouch_walk
			requested_crouch_state = crouch_states.crouch_walk
	else:
		requested_crouch_state = crouch_states.crouch_idle

func movement(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		direction = (yaw.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		test_model.rotate_y(atan2(input_dir.y, input_dir.x))
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()


func _physics_process(delta: float) -> void:
	input_dir = Input.get_vector("strafe_left", "strafe_right", "forward", "backward")
	if InputEventMouseMotion:
		yaw.rotate_y(-InputEventMouseMotion.relative.x * mouse_sensitivity)
		pitch.rotate_x(-InputEventMouseMotion.relative.y * mouse_sensitivity)
	match current_player_state:
		player_states.motion:
			if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y = JUMP
			movement(delta)
		player_states.crouching:
			movement(delta)
