class_name FinishZone
extends Node2D

@onready var area_2d: Area2D = $Area2D

signal reached(body)


func _on_area_2d_body_entered(body: Node2D) -> void:
	reached.emit(body)
