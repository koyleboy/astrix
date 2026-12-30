extends Control

@onready var mainfactory = $".."
@onready var money_text = $money
@onready var open_button = $"open tablet"
@onready var tablet = $tablet
@onready var blur = $blur
@onready var animation = $"tablet animation"

func on_money_change(money):
	money_text.text = "Money: %d" % money

func open_tablet():
	if tablet.position.y == -600:
		animation.current_animation = &"open_tablet"

func close_tablet():
	if tablet.position.y == 74:
		animation.current_animation = &"close_tablet"

func _input(event: InputEvent):
	if event is InputEventMouseButton and not tablet.get_global_rect().has_point(event.position):
		close_tablet()

func _ready():
	tablet.position = Vector2(176, -600)
	blur.visible = true
	Global.money_change.connect(on_money_change)
	open_button.button_down.connect(open_tablet)

func _process(_float):
	if Input.is_action_just_pressed("close tablet"):
		close_tablet()
