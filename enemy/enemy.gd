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
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D

var is_cauldron_picked := false
var is_navigation_server_ready := false

enum EnemyState {CHASING_CAULDRON, CHASING_FINISH}
var state: EnemyState = EnemyState.CHASING_CAULDRON

const SKIP_FRAMES = 10
var frames_count = 0

var initial_posisiton: Vector2 = Vector2.ZERO

func _ready() -> void:
	assert(finish)
	finish.reached.connect(_on_finish_entered)
	cauldron.picked.connect(_on_cauldron_picked)
	Globals.debug_changed.connect(_on_debug_changed)
	NavigationServer2D.map_changed.connect(_on_navigation_ready)
	initial_posisiton = global_position
	set_debug(false)
	
	
func _physics_process(delta: float) -> void:
	if not is_navigation_server_ready:
		return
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
	
	if global_position.y > 500:
		global_position = initial_posisiton


func chase_cauldron():
	calculate_next_point(cauldron.global_position)
	move()


func chase_finish():
	calculate_next_point(finish.global_position)
	move()


func calculate_next_point(next_position: Vector2):
	# avoid to make calculation on every tick
	if frames_count > SKIP_FRAMES:
		navigation_agent_2d.target_position = next_position
		frames_count = 0
	else:
		frames_count += 1


func move():
	var next_position: Vector2 = navigation_agent_2d.get_next_path_position()
	var direction := global_position.direction_to(next_position)
	var distance := global_position.distance_to(next_position)
	var is_near_height_obstacle = distance < 100 and next_position.y < global_position.y - 20
	if is_near_height_obstacle or is_on_coyote_time():
		jump()
	else:
		move_to_direction(direction)


func move_to_direction(direction: Vector2):
	var handicap := 1.0
	if is_cauldron_picked:
		handicap = 0.7

	if knockback_timeout.time_left == 0:
		if direction.x:
			velocity.x = direction.x * speed * handicap
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			
	label.text = "%s" % [is_on_coyote_time()]
	

func jump():
	if is_on_coyote_floor():
		velocity.y = jump_velocity
		already_jumped = true


func is_on_coyote_floor() -> bool:
	return is_on_floor() or is_on_coyote_time()


func is_on_coyote_time() -> bool:
	return coyote_timer.time_left > 0 and not already_jumped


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
	navigation_agent_2d.debug_enabled = value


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
	

func _on_navigation_ready(map: RID):
	is_navigation_server_ready = true
