extends RigidBody2D

var selected: bool = false
var force: Vector2 = Vector2(1500.0, 2200.0)
var pivot: Vector2 = Vector2()
@export var level: int = 1
@export var base_value: int = 1

@onready var rope = $"/root/mainfactory/rope"

signal sell_event

const level_colors = [
	Color(0, 0, 0),
	Color(1, 1, 1),
	Color(1.0, 1.0, 0.5)
]

func on_tree_exit():
	if selected:
		rope.visible = false

func hadproduct(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(a.x * b.x, a.y * b.y)

func sell():
	sell_event.emit(base_value * level)
	queue_free()

func upgrade(to):
	if level < to:
		level = to
		$sprite.modulate = level_colors[level]

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int):
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT): return
	selected = event.is_pressed()
	pivot = get_global_mouse_position() - global_position
	
func _input(event: InputEvent):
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

func _ready():
	tree_exiting.connect(on_tree_exit)
