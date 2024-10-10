extends Node

signal win
signal lose
signal money_changed
signal debug_changed

var debug := false:
	set(new_debug):
		debug = new_debug
		debug_changed.emit()

var money := 0:
	set(new_money):
		money = new_money
		money_changed.emit()
