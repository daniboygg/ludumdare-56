@tool
class_name JumpPoint
extends Area2D

@export var radious := 10.0:
	set(new_radious):
		radious = new_radious
		set_radious()
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	var shape := CircleShape2D.new()
	shape.radius = radious
	collision_shape_2d.shape = shape
	
func _process(delta: float) -> void:
	pass
	

func set_radious():
	if collision_shape_2d:
		var shape = collision_shape_2d.shape as CircleShape2D
		shape.radius = radious
	

func jump_clue_to_enemy(body: Node2D):
	var enemy := get_enemy()
	if body != enemy:
		return
		
	enemy.schedule_jump = true


func get_enemy() -> Enemy:
	var nodes = get_tree().get_nodes_in_group("enemy")
	assert(len(nodes) == 1)
	return nodes[0]


func _on_body_entered(body: Node2D) -> void:
	jump_clue_to_enemy(body)
