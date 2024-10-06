extends CharacterBody2D


@export var camera: Camera2D
@export var speed := 300.0
@export var jump_velocity: float = -300.0

@onready var drop_timeout: Timer = $DropTimeout
@onready var cauldroun: Node2D = $"../Cauldron"
var is_cauldron_picked := false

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
	
	if is_cauldron_picked:
		cauldroun.global_position.x = global_position.x
		cauldroun.global_position.y = global_position.y - 32 - 16
		
	if Input.is_action_just_pressed("ui_drop"):
		drop_cauldron()
	

func move_camera():
	camera.global_position.x = global_position.x + WIDTH / 5
	camera.global_position.y = global_position.y - HEIGHT / 5
	
func pick_cauldron():
	if not drop_timeout.is_stopped():
		return
	cauldroun.is_picked_up = true
	is_cauldron_picked = true
	
	
func drop_cauldron():
	cauldroun.is_picked_up = false
	is_cauldron_picked = false
	drop_timeout.start()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body != self:
		return
	pick_cauldron()


func _on_drop_timeout_timeout() -> void:
	print("timeout")
