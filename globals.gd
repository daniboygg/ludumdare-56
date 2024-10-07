extends Node

signal win
signal lose
signal money_changed


var money := 0:
	set(new_money):
		money = new_money
		money_changed.emit()
