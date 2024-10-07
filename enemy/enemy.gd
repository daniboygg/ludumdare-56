class_name Enemy
extends CharacterBody2D

@export var speed := 200.0
@export var jump_velocity: float = -300.0
@export var cauldron: Cauldron
@export var finish: FinishZone

@onready var random_jump: Timer = $RandomJump
@onready var drop_timeout: Timer = $DropTimeout
@onready var label: Label = $Label

var schedule_jump := false
var is_cauldron_picked := false

enum EnemyState {CHASING_CAULDRON, CHAISING_FINISH}
var state: EnemyState = EnemyState.CHASING_CAULDRON

func _ready() -> void:
	random_jump.wait_time = randf_range(1.0, 3.0)
	random_jump.start()
	assert(finish)
	finish.reached.connect(_on_finish_entered)
	cauldron.picked.connect(_on_cauldron_picked)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if schedule_jump: # and is_on_floor():
		velocity.y = jump_velocity
		schedule_jump = false
		random_jump.wait_time = randf_range(0.0, 5.0)
		random_jump.start()
	
	match state:
		EnemyState.CHASING_CAULDRON:
			chase_cauldron()
		EnemyState.CHAISING_FINISH:
			chase_finish()
		var value:
			assert(false, "Incorrect state %s" % value )

	move_and_slide()
	move_cauldron_if_needed()


func chase_cauldron():
	var direction := global_position.direction_to(cauldron.global_position)
	move(direction)
	

func chase_finish():
	var direction := global_position.direction_to(finish.global_position)
	move(direction)


func move(direction: Vector2):
	var handicap := 1.0
	if is_cauldron_picked:
		handicap = 0.8
	if direction.x:
		velocity.x = direction.x * speed * handicap
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	label.text = "%s" % round(velocity.x)


func pick_cauldron():
	if not drop_timeout.is_stopped():
		return
	cauldron.is_picked_up = true
	is_cauldron_picked = true
	state = EnemyState.CHAISING_FINISH
	
	
func drop_cauldron():
	cauldron.is_picked_up = false
	is_cauldron_picked = false
	drop_timeout.start()
	state = EnemyState.CHASING_CAULDRON


func move_cauldron_if_needed():
	if is_cauldron_picked:
		cauldron.global_position.x = global_position.x
		cauldron.global_position.y = global_position.y - 32


func get_player() -> CharacterBody2D:
	var nodes = get_tree().get_nodes_in_group("player")
	assert(len(nodes) == 1)
	return nodes[0]


func _on_random_jump_timeout() -> void:
	schedule_jump = true


func _on_finish_entered(body: Node2D) -> void:
	if is_cauldron_picked:
		Globals.lose.emit()


func _on_cauldron_picked(body: Variant) -> void:
	if body == self:
		pick_cauldron()
