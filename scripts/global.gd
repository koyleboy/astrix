extends Node

const prices = {
	wood = 1,
	coal = 2,
	iron = 5,
	"iron ingot" = 7,
}

var money: int = 0:
	set(value):
		if money != value:
			money = value
			money_change.emit(value)

signal money_change
