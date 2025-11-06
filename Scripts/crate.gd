class_name Crate
extends CharacterBody2D

## Скорость движения ящика
const MOVE_SPEED = 50.0

## Трение для остановки
const FRICTION = 300.0

## Флаг - толкается ли ящик сейчас
var is_being_pushed = false

## Направление толкания
var push_direction = Vector2.ZERO

func _ready():
	# Устанавливаем floor_stop_on_slope чтобы ящик не скатывался
	floor_stop_on_slope = true
	floor_max_angle = deg_to_rad(45)

func _physics_process(delta):
	# Если ящик толкают, двигаем его
	if is_being_pushed:
		velocity.x = push_direction.x * MOVE_SPEED
		is_being_pushed = false  # Сброс флага
	else:
		# Применяем трение для плавной остановки
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)
	
	# Применяем гравитацию
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	
	move_and_slide()

## Функция для толкания ящика персонажем
func push(direction: Vector2, _force: float = 0):
	# Проверяем, может ли ящик двигаться в этом направлении
	if _can_move_in_direction(direction):
		push_direction = direction
		is_being_pushed = true

## Проверяет, может ли ящик двигаться в заданном направлении
func _can_move_in_direction(direction: Vector2) -> bool:
	# Создаем тестовое движение на небольшое расстояние
	var test_velocity = direction * MOVE_SPEED
	var old_velocity = velocity
	
	# Временно устанавливаем тестовую скорость
	velocity = test_velocity
	
	# Проверяем, произойдет ли столкновение
	var would_collide = test_move(get_transform(), velocity * get_physics_process_delta_time())
	
	# Возвращаем старую скорость
	velocity = old_velocity
	
	# Если столкновения нет - можно двигаться
	return not would_collide

func on_bullet_hit(_bullet: Node) -> void:
	queue_free()
