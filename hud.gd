extends Control

@onready var mainfactory = $".."
@onready var money_text = $money

func on_money_change(money):
	money_text.text = "Money: %d" % money

func _ready():
	mainfactory.money_change.connect(on_money_change)
