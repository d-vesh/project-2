extends CharacterBody3D

# --- Stats & Settings ---
const SPEED = 10.0
const JUMP_VELOCITY = 10.0
@export var mouse_sensitivity := 0.002

# --- Physics ---
var gravity = 20.0 

func _ready():
	# This locks the mouse so it doesn't fly off the screen
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event):
	if event is InputEventMouseMotion:
		# 1. TURN THE BODY
		# This rotates the Player node itself. 
		# Since the Camera is a child, it turns WITH the body.
		rotate_y(-event.relative.x * mouse_sensitivity)
		
		# 2. TILT THE HEAD
		# This only rotates the camera up and down.
		var camera = $Camera3D 
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		
		# 3. STOP THE FLIP
		# Clamps vertical look so you don't do a 360 loop.
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# WASD Movement
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	
	# 'transform.basis' ensures 'Forward' is always where the BODY is facing
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
