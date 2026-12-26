extends RigidBody2D

var selected: bool = false
var force: Vector2 = Vector2(1200.0, 2000.0)
var pivot: Vector2 = Vector2()

signal sell_event

func hadproduct(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(a.x * b.x, a.y * b.y)

func sell():
	sell_event.emit()
	queue_free()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int):
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT): return
	selected = event.is_pressed()
	pivot = get_global_mouse_position() - global_position
	
func _input(event: InputEvent):
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.is_pressed()): return
	selected = false

func _physics_process(_delta):
	if selected:
		var dir = get_global_mouse_position() - global_position
		apply_force(hadproduct(dir.normalized(), force), pivot)
	if global_position.y > 1000:
		queue_free()
