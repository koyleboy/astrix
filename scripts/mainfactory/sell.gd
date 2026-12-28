extends Area2D

func on_body_enter(body):
	if body.is_in_group("crate"):
		body.sell()

func _ready():
	body_entered.connect(on_body_enter)
