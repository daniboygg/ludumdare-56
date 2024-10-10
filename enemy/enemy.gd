class_name Enemy
extends CharacterBody2D

@export var speed := 250.0
@export var jump_velocity: float = -350.0
@export var cauldron: Cauldron
@export var finish: FinishZone

@onready var coyote_timer: Timer = $CoyoteTimer
var can_trigger_coyote_time := true
var already_jumped := false
@onready var drop_timeout: Timer = $DropTimeout
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D
@onready var debug: Node2D = $Debug

@onready var label: Label = $Debug/Label

@onready var knockback_timeout: Timer = $knockbackTimeout

var is_cauldron_picked := false
var last_global_position := Vector2.ZERO
var physics_stucked := 0

enum EnemyState {CHASING_CAULDRON, CHASING_FINISH}
var state: EnemyState = EnemyState.CHASING_CAULDRON

func _ready() -> void:
	assert(finish)
	finish.reached.connect(_on_finish_entered)
	cauldron.picked.connect(_on_cauldron_picked)
	Globals.debug_changed.connect(_on_debug_changed)
	set_debug(false)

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

	match state:
		EnemyState.CHASING_CAULDRON:
			chase_cauldron()
		EnemyState.CHASING_FINISH:
			chase_finish()
		var value:
			assert(false, "Incorrect state %s" % value )

	move_and_slide()
	move_cauldron_if_needed()
	
	if global_position == last_global_position and last_global_position != null:
		physics_stucked += 1
		if physics_stucked > 10:
			jump_if_possible()
			physics_stucked = 0
	else:
		last_global_position = global_position


func jump_if_possible():
	# if we are stucked we try to jump
	if not already_jumped and is_on_coyote_floor():
		velocity.y = jump_velocity
		already_jumped = true
		physics_stucked = 0

	
func force_jump():
	velocity.y = jump_velocity
	already_jumped = true
	physics_stucked = 0


func is_on_coyote_floor() -> bool:
	return is_on_floor() or (coyote_timer.time_left > 0 and not already_jumped)


func chase_cauldron():
	var direction := global_position.direction_to(cauldron.global_position)
	move(direction)
	

func chase_finish():
	var direction := global_position.direction_to(finish.global_position)
	move(direction)


func knockback(direction: Vector2):
	knockback_timeout.start()
	velocity = Vector2(
		direction.x * 200,
		-get_gravity().y * 0.4,
	)


func move(direction: Vector2):
	var handicap := 1.0
	if is_cauldron_picked:
		handicap = 0.7

	if knockback_timeout.time_left == 0:
		if direction.x:
			velocity.x = direction.x * speed * handicap
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			
	label.text = "%s %s" % [round(velocity.x), physics_stucked]


func pick_cauldron():
	if not drop_timeout.is_stopped():
		return
	cauldron.is_picked_up = true
	is_cauldron_picked = true
	state = EnemyState.CHASING_FINISH
	
	
func drop_cauldron():
	cauldron.is_picked_up = false
	is_cauldron_picked = false
	drop_timeout.start()
	state = EnemyState.CHASING_CAULDRON


func move_cauldron_if_needed():
	if is_cauldron_picked:
		cauldron.global_position.x = global_position.x
		cauldron.global_position.y = global_position.y - 32
		
func steal_cauldron():
	var player := get_player()
	if player.is_cauldron_picked:
		player.drop_cauldron()
		player.cauldron.lose_money()
		var direction := global_position.direction_to(player.global_position)
		player.knockback(direction)


func get_player() -> CharacterBody2D:
	var nodes = get_tree().get_nodes_in_group("player")
	assert(len(nodes) == 1)
	return nodes[0]
	

func set_debug(value: bool):
	debug.visible = value


func _on_finish_entered(body: Node2D) -> void:
	if is_cauldron_picked:
		Globals.lose.emit()


func _on_cauldron_picked(body: Variant) -> void:
	if body == self:
		pick_cauldron()


func _on_steal_area_body_entered(body: Node2D) -> void:
	if body == get_player():
		steal_cauldron()


func _on_debug_changed():
	set_debug(Globals.debug)
