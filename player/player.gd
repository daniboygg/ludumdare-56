extends CharacterBody2D

@export var cauldron: Cauldron
@export var finish: FinishZone
@export var speed := 300.0
@export var jump_velocity: float = -300.0

@onready var camera: Camera2D = $Camera2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var coyote_timer: Timer = $CoyoteTimer
var can_trigger_coyote_time := true
var already_jumped := false
@onready var drop_timeout: Timer = $DropTimeout
var is_cauldron_picked := false
@onready var label: Label = $Label
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

const HEIGHT := 360
const WIDTH := 640

var initial_post: Vector2 = Vector2.ZERO

func _ready() -> void:
	assert(camera != null, "You must set a camera")
	move_camera()
	initial_post = global_position
	assert(finish)
	finish.reached.connect(_on_finish_entered)
	cauldron.picked.connect(_on_cauldron_picked)
	

func _process(delta: float) -> void:
	move_camera()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		if can_trigger_coyote_time:
			coyote_timer.start()
			can_trigger_coyote_time = false
	else:
		can_trigger_coyote_time = true
		already_jumped = false
		coyote_timer.stop()

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_coyote_floor():
		velocity.y = jump_velocity
		already_jumped = true

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		animation_player.play("move")
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		animation_player.stop()
	label.text = "%s" % round(velocity.x)

	move_and_slide()
	move_cauldron_if_needed()
		
	if Input.is_action_just_pressed("ui_drop"):
		drop_cauldron()
		
	if Input.is_action_just_pressed("ui_reset"):
		global_position = initial_post
		
	if Input.is_action_just_pressed("ui_spark"):
		cpu_particles_2d.emitting = true
	
func is_on_coyote_floor():
	return is_on_floor() or (coyote_timer.time_left > 0 and not already_jumped)


func move_camera():
	camera.global_position.x = global_position.x + WIDTH / 5
	camera.global_position.y = global_position.y - HEIGHT / 5


func pick_cauldron():
	if not drop_timeout.is_stopped():
		return
	cauldron.is_picked_up = true
	is_cauldron_picked = true
	
	
func drop_cauldron():
	cauldron.is_picked_up = false
	is_cauldron_picked = false
	drop_timeout.start()


func move_cauldron_if_needed():
	if is_cauldron_picked:
		cauldron.global_position.x = global_position.x
		cauldron.global_position.y = global_position.y - 32


func _on_finish_entered(body: Node2D) -> void:
	if is_cauldron_picked:
		Globals.win.emit()


func _on_cauldron_picked(body: Variant) -> void:
	if body == self:
		pick_cauldron()
