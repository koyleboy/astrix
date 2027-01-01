extends PanelContainer

@onready var mainfactory = $"/root/mainfactory"
@onready var build = mainfactory.get_node("build")
@onready var hud = $".."

@onready var title: Label = $container/title
@onready var description: Label = $container/description
@onready var progress: ProgressBar = $container/progress
@onready var inventory: HBoxContainer = $container/inventory
@onready var contains: VBoxContainer = inventory.get_node("contains")
@onready var asset: Panel = inventory.get_node("contains/asset")
@onready var output: VBoxContainer = inventory.get_node("output")

var params := PhysicsPointQueryParameters2D.new()
var hovered: Variant:
	set(v):
		if typeof(hovered) != typeof(v) or hovered != v:
			if v is String and v == "build conveyor":
				show_build_conveyor()
				hovered = v
				return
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
	title.modulate = Color(1, 1, 1)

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
	elif node.is_in_group("conveyor") and not node.get_parent().is_in_group("machine"):
		visible = true
		title.text = "conveyor"
		description.visible = true
		description.text = "speed: %.1f \npress DEL to delete" % node.constant_linear_velocity.x

func show_build_conveyor():
	setup()
	visible = true
	title.text = "placing conveyor"
	description.visible = true
	description.text = "click to confirm placement"

func _input(event: InputEvent):
	if not (is_instance_valid(hovered) and hovered is Node2D): return
	if hovered.is_in_group("conveyor") and not hovered.get_parent().is_in_group("machine"):
		if event is InputEventKey and event.keycode == KEY_DELETE:
			hovered.queue_free()
	if hovered.is_in_group("item") and hovered.item == "crate":
		if event is InputEventKey and event.keycode == KEY_E:
			mainfactory.unpack_crate(hovered)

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
	
	if Input.is_action_pressed("build conveyor") and build.buildable:
		hovered = "build conveyor"
	
	if hovered is String and hovered == "build conveyor":
		if build.steep:
			title.text = "too steep"
			title.modulate = Color(1.0, 0.6, 0.54)
		elif build.short:
			title.text = "too short"
			title.modulate = Color(1.0, 0.6, 0.54)
		else:
			title.text = "placing conveyor"
			title.modulate = Color(1, 1, 1)
