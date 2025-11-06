class_name Bullet
extends Area2D

var _velocity: Vector2 = Vector2.ZERO
var _shooter: Node = null  # Ссылка на того, кто выстрелил

func _physics_process(delta):
	var old_position = position
	var new_position = position + _velocity * delta
	
	# Проверяем столкновения через RayCast ПЕРЕД движением
	if _check_raycast_collision(old_position, new_position):
		return  # Пуля уже удалена, не двигаемся
	
	# Если столкновений нет - двигаемся
	position = new_position

func set_velocity(vel: Vector2):
	_velocity = vel

func set_direction(direction: Vector2, speed: float):
	_velocity = direction * speed

## Устанавливает того, кто выстрелил (чтобы не попадать в него)
func set_shooter(shooter: Node):
	_shooter = shooter

## Универсальная проверка столкновений через RayCast
func _check_raycast_collision(from: Vector2, to: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(from, to)
	query.exclude = [self]  # Исключаем саму пулю
	query.collision_mask = 0xFFFFFFFF  # Проверяем ВСЕ слои
	
	var result = space_state.intersect_ray(query)
	if result:
		var collider = result.collider
		
		# Проверяем, НЕ стрелок ли это (не стреляем в того, кто выстрелил)
		if collider == _shooter:
			return false  # Игнорируем стрелка
				
		# Все остальное - препятствие, удаляем пулю
		var object_type = collider.get_script().get_global_name() if collider.get_script() else collider.get_class()
		print("Пуля попала в: ", collider.name, " (тип: ", object_type, ")")
		if collider.has_method("on_bullet_hit"):
			collider.on_bullet_hit(self)
		queue_free()
		return true
	
	return false
