extends Node2D

@onready var itemNode = $item
@onready var itemsNode = $items

func spawn_item(item: String = "crate", at: Vector2 = Vector2(238, 156)) -> RigidBody2D:
	var clone = itemNode.duplicate()
	clone.visible = true
	clone.apply_central_impulse(Vector2(randf_range(-100, 200), randf_range(-200, -500)))
	clone.global_position = at
	
	clone.process_mode = Node.PROCESS_MODE_INHERIT
	itemsNode.add_child(clone)
	
	clone.item = item
	return clone

func unpack_crate(crate: RigidBody2D):
	var items = crate.items
	for item in items:
		for i in items[item]:
			spawn_item(item, crate.global_position)
	crate.queue_free()

func spawn_crate(items: Dictionary) -> RigidBody2D:
	var c = spawn_item("crate")
	c.items = items
	c.input_event.connect(func(_viewport: Viewport, event: InputEvent, _shape_idx: int):
		if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT): return
		unpack_crate(c)
)
	return c
