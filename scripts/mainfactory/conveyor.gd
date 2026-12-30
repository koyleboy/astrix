extends StaticBody2D

@onready var sprite = $sprite

func _process(delta: float) -> void:
	sprite.region_rect.position -= constant_linear_velocity * delta / sprite.global_scale
	if sprite.region_rect.position.x > sprite.region_rect.size.x:
		sprite.region_rect.position.x = 0
