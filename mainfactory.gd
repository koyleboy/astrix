extends Node2D

@export var money: int = 0:
	set(value):
		if money != value:
			money = value
			money_change.emit(value)
@onready var crate = $crate
@onready var crateHolder = $crates
@onready var timer = $Timer

signal money_change

func spawn_crate():
	var clone = crate.duplicate()
	crateHolder.add_child(clone)
	clone.visible = true
	clone.process_mode = Node.PROCESS_MODE_INHERIT 
	clone.apply_central_impulse(Vector2(randf_range(-100, 200), randf_range(-200, -500)))
	clone.sell_event.connect(onsell)

func onsell(amt):
	money += amt

func _ready():
	timer.timeout.connect(spawn_crate)
