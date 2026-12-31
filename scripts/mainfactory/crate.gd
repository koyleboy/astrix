extends RigidBody2D

var selected: bool = false
var force: Vector2 = Vector2(1500.0, 2200.0)
var pivot: Vector2 = Vector2()

@onready var rope = $"rope"
@onready var item = "crate":
	set(i):
		if item != i:
			item_changed.emit(i)
		item = i
signal item_changed

var items = {}

func on_tree_exit():
	if selected:
		rope.visible = false

func hadproduct(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(a.x * b.x, a.y * b.y)

func sell():
	if items.size() > 0:
		for i in items._data:
			Global.money += (Global.prices[i] if Global.prices.has(i) else 1) * items.read(i)
	else:
		Global.money += Global.prices[item] if Global.prices.has(item) else 1
	queue_free()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int):
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()): return
	selected = true
	pivot = get_global_mouse_position() - global_position
	
func _input(event: InputEvent):
	if Input.is_action_pressed("multi select items"):
		return
	elif not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		selected = false
		rope.visible = false
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.is_pressed()): return
	selected = false
	rope.visible = false

func _physics_process(_delta):
	if selected:
		var dir = get_global_mouse_position() - global_position
		apply_force(hadproduct(dir.normalized(), force), pivot)
		rope.visible = true
		rope.points = PackedVector2Array([get_global_mouse_position(), to_global(pivot)])
	if global_position.y > 1000:
		queue_free()

func on_item_changed(i):
	if ResourceLoader.exists("res://images/items/%s.webp" % i):
		$sprite.texture = load("res://images/items/%s.webp" % i)

func _ready():
	if ResourceLoader.exists("res://images/items/%s.webp" % item):
		$sprite.texture = load("res://images/items/%s.webp" % item)
	tree_exiting.connect(on_tree_exit)
	item_changed.connect(on_item_changed)
