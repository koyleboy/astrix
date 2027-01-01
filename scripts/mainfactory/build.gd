extends Line2D

var start: Vector2 = Vector2()
var midstart: Vector2 = Vector2()
var midend: Vector2 = Vector2()
var end: Vector2 = Vector2()

@onready var conveyor_asset: StaticBody2D = $"../conveyor"
@onready var conveyor_holder: Node2D = $"../conveyors"

var short = false
var steep = false
var buildable = true

func calculate_intersection(a: Vector2, b: Vector2, c: Vector2, r: float = 40) -> Vector2:
	var theta = b.angle_to_point(c)
	var a2 = a - sign(theta) * Vector2(0, r)
	var b2 = b - sign(theta) * r * Vector2(cos(theta + PI/2), sin(theta + PI/2))
	var c2 = c - sign(theta) * r * Vector2(cos(theta + PI/2), sin(theta + PI/2))
	var m = (c2.y - b2.y)/(c2.x - b2.x)
	var i = Vector2((a2.y - b2.y)/m + b2.x, a2.y)
	return i

func build_single(s: Vector2, e: Vector2, sc: float = 1.0) -> StaticBody2D:
	var clone = conveyor_asset.duplicate()
	var length = s.distance_to(e) * sc
	clone.apply_scale(Vector2(length/100, 1))
	s = Vector2(s.x, -s.y + 648)
	e = Vector2(e.x, -e.y + 648)
	clone.rotate(s.angle_to_point(e))
	clone.global_position = s + (e-s)/2
	
	clone.visible = true
	conveyor_holder.add_child(clone)
	clone.process_mode = Node.PROCESS_MODE_INHERIT
	return clone

func build():
	var p = []
	for point in points:
		p.append(Vector2(point.x, abs(point.y - 648)))
	points = p
	
	if points.size() == 2:
		build_single(points[0], points[1])
		buildable = false
		visible = false
		return
	
	var i = 0
	var intersection = calculate_intersection(p[0], p[1], p[2])
	var int_dist = intersection.x - p[1].x
	for point in points:
		if i >= points.size() - 1: continue
		var s: Vector2 = point
		var e: Vector2 = points[i + 1]
		var sc: float = 1
		if i == 0:
			e += Vector2(int_dist, 0)
		if i == 1:
			sc = 1 + int_dist * 2/s.distance_to(e)
		if i == 2:
			s -= Vector2(int_dist, 0)
		build_single(s, e, sc)
		i += 1
	buildable = false
	visible = false

func _input(event: InputEvent):
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed()): return
	if visible and modulate == Color(1, 1, 1):
		build()

func _process(_delta):
	var distance = 50
	if not Input.is_action_pressed("build conveyor"):
		visible = false
		buildable = true
	elif buildable:
		if Input.is_action_just_pressed("build conveyor"):
			start = get_global_mouse_position()
			for point in get_tree().get_nodes_in_group("snap"):
				if get_global_mouse_position().distance_to(point.global_position) < distance:
					distance = get_global_mouse_position().distance_to(point.global_position)
					start = point.global_position
		visible = true
	
	end = get_global_mouse_position()
	distance = 50
	for point in get_tree().get_nodes_in_group("snap"):
		if get_global_mouse_position().distance_to(point.global_position) < distance:
			distance = get_global_mouse_position().distance_to(point.global_position)
			end = point.global_position
	if end.y > $"..".get_viewport_rect().size.y:
		end.y = $"..".get_viewport_rect().size.y
	if end.y < 0:
		end.y = 0
	midstart = Vector2(start.x + 50, start.y)
	midend = Vector2(end.x - 50, end.y)
	short = midstart.x > midend.x
	if Input.is_action_pressed("multi select items"):
		steep = false
		end = Vector2(end.x, start.y)
		points = PackedVector2Array([start, end])
	elif distance < 50:
		points = PackedVector2Array([start, end])
	else:
		steep = abs((midend - midstart).angle()) > PI/4
		points = PackedVector2Array([start, midstart, midend, end])
	
	if short or steep:
		modulate = Color(1, 0, 0)
	else:
		modulate = Color(1, 1 ,1)
