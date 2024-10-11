extends CharacterBody2D

@export var cauldron: Cauldron
@export var finish: FinishZone
@export var speed := 250.0
@export var jump_velocity: float = -350.0

@onready var camera: Camera2D = $Camera2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var coyote_timer: Timer = $CoyoteTimer
var can_trigger_coyote_time := true
var already_jumped := false
@onready var drop_timeout: Timer = $DropTimeout
var is_cauldron_picked := false
@onready var knockback_timeout: Timer = $KnockbackTimeout
@onready var label: Label = $Label
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

const HEIGHT := 360
const WIDTH := 640

var initial_posisiton: Vector2 = Vector2.ZERO

func _ready() -> void:
	assert(camera != null, "You must set a camera")
	move_camera()
	initial_posisiton = global_position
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

	move()
	label.text = "%s" % round(velocity.x)

	move_and_slide()
	move_cauldron_if_needed()
		
	if Input.is_action_just_pressed("ui_drop"):
		drop_cauldron()
		
	if Input.is_action_just_pressed("ui_reset"):
		global_position = initial_posisiton
		
	if Input.is_action_just_pressed("ui_spark"):
		cpu_particles_2d.emitting = true
		
	if global_position.y > 500:
		global_position = initial_posisiton


func is_on_coyote_floor():
	return is_on_floor() or (coyote_timer.time_left > 0 and not already_jumped)


var last_position := Vector2.ZERO
func move_camera():
	if global_position.y > 450:
		if last_position != Vector2.ZERO:
			camera.global_position = last_position
			return
		else:
			last_position.x = global_position.x + WIDTH / 5
			last_position.y = global_position.y - HEIGHT / 5
	else:
		last_position = Vector2.ZERO
		
	camera.global_position.x = global_position.x + WIDTH / 5
	camera.global_position.y = global_position.y - HEIGHT / 5


func move():
	if knockback_timeout.time_left > 0:
		return
		
	var handicap := 1.0
	if is_cauldron_picked:
		handicap = 0.7
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		animation_player.play("move")
		velocity.x = direction * speed * handicap
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		animation_player.stop()


func knockback(direction: Vector2):
	knockback_timeout.start()
	velocity = Vector2(
		direction.x * 200,
		-get_gravity().y * 0.4,
	)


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
	

func steal_cauldron():
	var enemy := get_enemy()
	if enemy.is_cauldron_picked:
		enemy.drop_cauldron()
		enemy.cauldron.lose_money()
		var direction := global_position.direction_to(enemy.global_position)
		enemy.knockback(direction)


func get_enemy() -> Enemy:
	var nodes = get_tree().get_nodes_in_group("enemy")
	assert(len(nodes) == 1)
	return nodes[0]


func _on_finish_entered(body: Node2D) -> void:
	if is_cauldron_picked:
		Globals.money = cauldron.money
		Globals.win.emit()


func _on_cauldron_picked(body: Variant) -> void:
	if body == self:
		pick_cauldron()


func _on_steal_area_body_entered(body: Node2D) -> void:
	if body == get_enemy():
		steal_cauldron()
		
