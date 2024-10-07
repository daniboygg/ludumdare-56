class_name Cauldron
extends CharacterBody2D

signal picked(body)

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

var is_picked_up := false


func _process(delta: float) -> void:
	if is_picked_up:
		animation_player.play("move")


func _physics_process(delta: float) -> void:
	if is_picked_up:
		return
		
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	move_and_slide()


func lose_money():
	cpu_particles_2d.amount = randi_range(10, 15)
	cpu_particles_2d.emitting = true
	velocity = -get_gravity() * 0.5
	animation_player.play("stolen")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not is_picked_up:
		picked.emit(body)
	
