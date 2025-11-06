extends Camera2D

@export var target: Node2D
@export var follow_speed: float = 5.0  # Скорость следования за целью

func _physics_process(delta):
	if not target:
		return
		
	var target_position = target.global_position
	
	# Простое плавное следование
	global_position = global_position.lerp(target_position, follow_speed * delta)
