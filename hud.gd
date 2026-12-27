extends Control

@onready var mainfactory = $".."
@onready var money_text = $money
@onready var open_button = $"open tablet"
@onready var tablet = $tablet
@onready var blur = $blur

func on_money_change(money):
	money_text.text = "Money: %d" % money

func open_tablet():
	tablet.visible = true
	blur.visible = true

func close_tablet():
	tablet.visible = false
	blur.visible = false

func _ready():
	mainfactory.money_change.connect(on_money_change)
	open_button.button_down.connect(open_tablet)

func _process(_float):
	if Input.is_action_just_pressed("close tablet"):
		close_tablet()
