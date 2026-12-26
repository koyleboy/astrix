extends Node2D

@export var money: int = 0
@onready var crate = $crate
@onready var crateHolder = $crates
@onready var timer = $Timer

signal money_change

func spawn_crate():
	var clone = crate.duplicate()
	crateHolder.add_child(clone)
	clone.visible = true
	clone.process_mode = Node.PROCESS_MODE_INHERIT 
	clone.apply_central_impulse(Vector2(randf_range(-100, 300), randf_range(-200, -500)))
	clone.sell_event.connect(onsell)

func onsell():
	money += 1
	money_change.emit(money)

func _ready():
	timer.timeout.connect(spawn_crate)
