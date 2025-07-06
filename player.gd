extends CharacterBody3D
@onready var head: Node3D = $camera
@export var sensitivity = 0.03
@onready var camera:Camera3D=  $camera/Camera3D
#var camera_angle_x: Vector3 =  camera.rotation_degrees
#var camera_angle_y: Vector3 = head.rotation_degrees

const SPRINT_SPEED = 10
var speed = 0
const WALK_SPEED = 5.0
const JUMP_VELOCITY = 4.5
var jump_counter
#bob_variables
var BOB_freq = 2.0
var BOB_amp = 0.07
var t_bob = 0.0
var initial_pos = position
#fov_variables
const BASE_FOV = 75
const FOV_CHANGE = 1.5


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	jump_counter = 0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(deg_to_rad(-event.relative.x)* sensitivity)
		camera.rotate_x(deg_to_rad(-event.relative.y) * sensitivity)
		head.rotation.y = clamp(head.rotation.y, deg_to_rad(-180), deg_to_rad(180))
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-90), deg_to_rad(90))


func _physics_process(delta: float) -> void:
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump (and double jump)
	if is_on_floor():
		jump_counter = 1
	if Input.is_action_just_pressed("jump") and jump_counter<=3 :
		velocity.y = JUMP_VELOCITY
		jump_counter += 1 
	#Handle sprint
	if Input.is_action_pressed("sprint"):
		speed = SPRINT_SPEED
	else:
		speed = WALK_SPEED
	
	
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	print(input_dir)
	var direction := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#if is_on_floor():
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0
		velocity.z = 0
	#else:
		#velocity.x = lerp(velocity.x, direction.x * speed,delta * 2.0 )
		#velocity.z = lerp(velocity.z, direction.z * speed,delta * 2.0 )

		
	#head_bob
	#here is on floor returns 1 or 0 depending on if player is on floor or not 
	t_bob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = _headbob(t_bob)
	#dash
	if Input.is_action_just_pressed("dash"):
		if direction:
			velocity.x = direction.x * 1000
			velocity.y = direction.z * 1000

	
	move_and_slide()
	
	#fov_change
	var velocity_clamped = clamp(velocity.length(), 0.5, SPRINT_SPEED* 2)
	var target_fov = BASE_FOV + FOV_CHANGE * velocity_clamped
	camera.fov = lerp(camera.fov, target_fov, delta * 8)


func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_freq) * BOB_amp
	pos.x = cos(time * BOB_freq) * BOB_amp
	return pos
	
