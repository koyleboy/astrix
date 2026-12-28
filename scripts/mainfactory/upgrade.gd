extends Area2D

@export var level: int = 2

func on_body_enter(body):
	if body.is_in_group("item") and body.item == "iron":
		body.item = "iron ingot"

func _ready():
	body_entered.connect(on_body_enter)
