class_name Cauldron
extends CharacterBody2D

signal picked(body)

var is_picked_up := false


func _physics_process(delta: float) -> void:
	if is_picked_up:
		return
		
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	move_and_slide()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not is_picked_up:
		picked.emit(body)
	
