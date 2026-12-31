extends Camera2D

const speed: float = 10.0

func _process(_delta):
	position.x += (int(Input.is_action_pressed("right")) - int(Input.is_action_pressed("left"))) * speed
