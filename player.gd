extends CharacterBody2D


@export var camera: Camera2D
@export var speed := 300.0
@export var jump_velocity: float = -300.0

const HEIGHT := 360
const WIDTH := 640

func _ready() -> void:
	assert(camera != null, "You must set a camera")
	move_camera()

func _process(delta: float) -> void:
	move_camera()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()
	

func move_camera():
	camera.global_position.x = self.global_position.x + WIDTH / 5
	camera.global_position.y = self.global_position.y - HEIGHT / 5
