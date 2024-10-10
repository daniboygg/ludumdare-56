extends Node

@export var levels: Array[PackedScene]

@onready var message_timeout: Timer = $MessageTimeout
@onready var start_timeout: Timer = $StartTimeout
@onready var world: Node2D = $World
@onready var money: Label = %Money
@onready var label: Label = %Label
@onready var end_game_message: CenterContainer = %EndGameMessage
@onready var start_game_message: CenterContainer = %StartGameMessage
@onready var start_game_label: Label = %StartGameLabel

var current := -1
var current_instance: Node = null
const initial_timeout := 3
var timeout := initial_timeout


func _ready() -> void:
	Globals.win.connect(_on_win)
	Globals.lose.connect(_on_lose)
	Globals.money_changed.connect(_on_money_changed)
	
	set_money()
	end_game_message.visible = false
	stop_game()
	
	next_scene()
	

func stop_game():
	world.process_mode = Node.PROCESS_MODE_DISABLED
	

func start_game():
	start_game_message.visible = false
	world.process_mode = Node.PROCESS_MODE_ALWAYS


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
	
	timeout = initial_timeout
	start_game_label.text = str(timeout)
	start_timeout.start()
	start_game_message.visible = true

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


func _on_check_button_toggled(toggled_on: bool) -> void:
	Globals.debug = toggled_on

	
func _on_start_timeout_timeout() -> void:
	timeout -= 1
	start_game_label.text = str(timeout)
	if timeout <= 0:
		start_game()
		start_timeout.stop()
	else:
		start_timeout.start()
