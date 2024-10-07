@tool
class_name Cauldron
extends CharacterBody2D

signal picked(body)

@export var initial_money := 100:
	set(new_money):
		initial_money = new_money
		money = new_money
		if money_label:
			set_money_label(initial_money)


@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var money_label: Label = $Sprite2D/MoneyLabel

var is_picked_up := false
var money := initial_money


func _ready() -> void:
	set_money_label(money)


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
	velocity = -get_gravity() * 0.5
	animation_player.play("stolen")
	
	if money > 0:
		cpu_particles_2d.amount = randi_range(10, 15)
		cpu_particles_2d.emitting = true
		var old_money = money
		money -= 10
		var tween = create_tween()
		tween.tween_method(set_money_label, old_money, money, 0.3)
		audio_stream_player.pitch_scale = randf_range(0.8, 1)
		audio_stream_player.play()
		
	if money <= initial_money/2:
		sprite_2d.frame = 1
	
	if money <= 0:
		sprite_2d.frame = 2


func set_money_label(amount: int):
	money_label.text = str(amount)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not is_picked_up:
		picked.emit(body)
	
