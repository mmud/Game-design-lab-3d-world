extends CharacterBody3D

@export var mouse_sensitivity: float = 0.002

@onready var head: Node3D = $head
@onready var camera: Camera3D = $head/Camera3D # Adjust this path if Camera3D is directly under the root

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	# Mouse look
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Rotate the body horizontally (Y axis)
		rotate_y(-event.relative.x * mouse_sensitivity)
		# Rotate the head vertically (X axis)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))
	
	# Release mouse with ESC
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Capture mouse on click
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if event.is_action_pressed("throw") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		spawn_and_throw()

func _physics_process(delta: float) -> void:
	# Add gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get input direction
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Calculate movement relative to the player's facing direction
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	
@export var ball_scence: PackedScene
@export var throw_force: float = 15.0

@onready var throw_point: Marker3D = $head/Camera3D/Marker3D

func spawn_and_throw() -> void:
	if not ball_scence:
		return
	
	var ball = ball_scence.instantiate()
	get_tree().current_scene.add_child(ball)
	
	# Set position & rotation
	ball.global_position = throw_point.global_position
	
	# Forward direction in Godot is -Z
	var forward_dir: Vector3 = -camera.global_transform.basis.z.normalized()
	ball.apply_central_impulse((forward_dir * throw_force) + (velocity * 0.5))
