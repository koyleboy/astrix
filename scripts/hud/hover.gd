extends PanelContainer

@onready var mainfactory = $"/root/mainfactory"
@onready var hud = $".."

@onready var title: Label = $container/title
@onready var description: Label = $container/description
@onready var progress: ProgressBar = $container/progress
@onready var inventory: HBoxContainer = $container/inventory
@onready var contains: VBoxContainer = inventory.get_node("contains")
@onready var asset: Panel = inventory.get_node("contains/asset")
@onready var output: VBoxContainer = inventory.get_node("output")

var params := PhysicsPointQueryParameters2D.new()
var hovered:
	set(v):
		if hovered != v:
			if is_instance_valid(hovered):
				on_leave_hover(hovered)
			hovered = v
			on_hover(v)

var connections = []

func setup():
	description.visible = false
	progress.visible = false
	inventory.visible = false
	output.visible = false
	visible = false

func load_inventory(items: Dictionary, inv: VBoxContainer):
	for node in inv.get_children():
		if node == asset or node.name == "label": continue
		node.queue_free()
	for item in items:
		var clone = asset.duplicate()
		clone.visible = true
		clone.get_node("label").text = "%s %dx" % [item, items[item]]
		if ResourceLoader.exists("res://images/items/%s.webp" % item):
			clone.get_node("icon").texture = load("res://images/items/%s.webp" % item)
		inv.add_child(clone)

func on_leave_hover(node: Node2D):
	if node == null: return
	if node.is_in_group("machine"):
		for c in node.inventory_changed.get_connections():
			c.signal.disconnect(c.callable)
		for c in node.wattage_changed.get_connections():
			c.signal.disconnect(c.callable)
		for c in node.recipe_changed.get_connections():
			c.signal.disconnect(c.callable)
		for c in node.percent_changed.get_connections():
			c.signal.disconnect(c.callable)

func on_hover(node: Node2D):
	setup()
	if node == null: return
	if node.is_in_group("item"):
		visible = true
		title.text = node.item
		if node.item == "crate":
			description.text = "press E to open"
			description.visible = true
			inventory.visible = true
			load_inventory(node.items, contains)
	elif node.is_in_group("machine"):
		visible = true
		title.text = node.machine
		description.text = ("%d/%d watts" % [node.wattage, node.current_recipe.wattage]) if node.current_recipe else ("%d watts" % node.wattage)
		description.visible = true
		inventory.visible = true
		output.visible = true
		progress.visible = true
		progress.max_value = node.speed
		progress.value = node.percent
		load_inventory(node.inventory.input, contains)
		load_inventory(node.inventory.output, output)
		node.inventory_changed.connect(func():
				load_inventory(node.inventory.input, contains)
				load_inventory(node.inventory.output, output)
		)
		node.wattage_changed.connect(func(_v):
			description.text = ("%d/%d watts" % [node.wattage, node.current_recipe.wattage]) if node.current_recipe else ("%d watts" % node.wattage)
		)
		node.recipe_changed.connect(func(_v):
			description.text = ("%d/%d watts" % [node.wattage, node.current_recipe.wattage]) if node.current_recipe else ("%d watts" % node.wattage)
		)
		node.percent_changed.connect(func(_v):
			progress.value = node.percent
		)

func _ready():
	setup()

func _process(_delta):
	reset_size()
	position = get_global_mouse_position() + Vector2(10, 10)
	if position.x + size.x > hud.get_viewport_rect().size.x:
		position -= Vector2(size.x, 0)
	if position.y + size.y > hud.get_viewport_rect().size.y:
		position -= Vector2(0, size.y)
	params.position = mainfactory.get_global_mouse_position()
	var results = get_world_2d().direct_space_state.intersect_point(params)
	if results.size() == 0:
		hovered = null
	for result in results:
		hovered = result.collider
