extends Area2D

@export var level: int = 2

func on_body_enter(body):
	if body.is_in_group("crate") and body.level < level:
		body.upgrade(level)

func _ready():
	body_entered.connect(on_body_enter)
