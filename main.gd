extends Node2D

@export var levels: Array[PackedScene]

var current := -1
var current_instance: Node = null


func _ready() -> void:
	next_scene()
	
	Globals.win.connect(_on_win)
	Globals.lose.connect(_on_lose)


func _process(delta: float) -> void:
	pass


func next_scene():
	current += 1
	if current >= len(levels):
		get_tree().quit()
		return
		
	var level = levels[current]
	var new_instance = level.instantiate()
	
	if current_instance:
		call_deferred("remove_child", current_instance)
		current_instance.call_deferred("queue_free")
		
	call_deferred("add_child", new_instance)
	
	current_instance = new_instance
	

func _on_win():
	next_scene()
	
func _on_lose():
	_on_win()
