extends Node

@export var levels: Array[PackedScene]

@onready var message_timeout: Timer = $MessageTimeout
@onready var world: Node2D = $World
@onready var money: Label = %Money
@onready var label: Label = %Label
@onready var end_game_message: CenterContainer = %EndGameMessage

var current := -1
var current_instance: Node = null


func _ready() -> void:
	next_scene()
	
	Globals.win.connect(_on_win)
	Globals.lose.connect(_on_lose)
	Globals.money_changed.connect(_on_money_changed)
	
	set_money()
	end_game_message.visible = false


func next_scene():
	current += 1
	if current >= len(levels):
		get_tree().quit()
		return
	
	var level = levels[current]
	var new_instance = level.instantiate()
	
	if current_instance:
		world.call_deferred("remove_child", current_instance)
		current_instance.call_deferred("queue_free")
		
	world.call_deferred("add_child", new_instance)
	
	current_instance = new_instance
	end_game_message.visible = false
	

func _on_win():
	label.text = "YOU WIN"
	end_game_message.visible = true
	message_timeout.start()
	
func _on_lose():
	label.text = "YOU LOSE"
	end_game_message.visible = true
	message_timeout.start()
	
func set_money():
	money.text = "COINS: %s" % Globals.money


func _on_message_timeout_timeout() -> void:
	next_scene()

func _on_money_changed():
	set_money()
