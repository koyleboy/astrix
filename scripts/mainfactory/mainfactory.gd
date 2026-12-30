extends Node2D

@onready var itemNode = $item
@onready var itemsNode = $items

var params := PhysicsPointQueryParameters2D.new()

func spawn_item(item: String = "crate", at: Vector2 = Vector2(-1789, 363), velocity = false) -> RigidBody2D:
	var clone = itemNode.duplicate()
	clone.visible = true
	clone.apply_central_impulse(velocity if velocity else Vector2(randf_range(-100, 200), randf_range(-200, -500)))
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
	c.items = items.duplicate()
	return c

func _process(_delta):
	params.position = get_global_mouse_position()
	var results = get_world_2d().direct_space_state.intersect_point(params)
	for result in results:
		var collider = result.collider
		if collider.is_in_group("item") and collider.item == "crate" and Input.is_action_just_pressed("open crate"):
			unpack_crate(collider)
			
