extends AnimatableBody2D

@onready var mainfactory: Node2D = $"/root/mainfactory"
@onready var input: Area2D = $input
@onready var output: Area2D = $output
@onready var timer: Timer = $Timer

@export var machine: String = "burner"
var wattage: float = 0:
	set(v):
		if wattage != v:
			wattage = v
			wattage_changed.emit(v)
signal wattage_changed
var percent: float = 0:
	set(v):
		if percent != v:
			percent = v
			percent_changed.emit(v)
signal percent_changed
var inventory = {
	input = {},
	output = {}
}
signal inventory_changed
var current_recipe:
	set(v):
		if current_recipe != v:
			current_recipe = v
			recipe_changed.emit(v)
signal recipe_changed

@onready var recipes = Global.recipes[machine]
@onready var max_input_slots = Global.machines[machine].max_slots
@onready var speed = Global.machines[machine].speed

func on_input(body):
	if not body.is_in_group("item"): return
	if inventory.input.size() > max_input_slots and not inventory.input.has(body.item): return
	if inventory.input.has(body.item): 
		inventory.input[body.item] += 1
		inventory_changed.emit()
		body.queue_free()
		return
	var valid = false
	for recipe in recipes:
		var valid_r = true
		for item in inventory.input:
			if not recipe.recipe.has(item):
				valid_r = false
		if not valid_r: continue
		if recipe.recipe.has(body.item): 
			valid = true
	if valid:
		inventory.input[body.item] = 1
		inventory_changed.emit()
		body.queue_free()

func on_timeout():
	if inventory.output.size() == 0: return
	var item = inventory.output.keys()[randi_range(0, inventory.output.keys().size() - 1)]
	mainfactory.spawn_item(item, output.global_position + Vector2(30, 0), Vector2(0, 0))
	inventory.output[item] -= 1
	if inventory.output[item] <= 0:
		inventory.output.erase(item)
	inventory_changed.emit()

func check_recipe():
	for recipe in recipes:
		for item in recipe.recipe:
			if not inventory.input.has(item):
				break
			elif inventory.input[item] < recipe.recipe[item]:
				break
			elif recipe.recipe.keys().find(item) == recipe.recipe.size() - 1:
				return recipe
	return null

func recipe_complete():
	for item in current_recipe.recipe:
		inventory.input[item] -= current_recipe.recipe[item]
		if inventory.input[item] <= 0:
			inventory.input.erase(item)
	for item in current_recipe.product:
		if inventory.output.has(item):
			inventory.output[item] += current_recipe.product[item]
		else:
			inventory.output[item] = current_recipe.product[item]
	inventory_changed.emit()

func _process(delta: float):
	if not current_recipe:
		percent = 0
		return
	percent += delta * (wattage / current_recipe.wattage)
	if percent >= speed:
		percent = 0
		recipe_complete()

func _physics_process(_delta):
	for body in input.get_overlapping_bodies():
		on_input(body)
	current_recipe = check_recipe()

func _ready():
	timer.timeout.connect(on_timeout)
