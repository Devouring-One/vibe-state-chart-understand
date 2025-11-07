extends AnimatableBody2D

## Лифт - движущаяся платформа
## AnimatableBody2D автоматически переносит персонажей, стоящих на нем

var previous_position: Vector2
var velocity: Vector2 = Vector2.ZERO

func _ready():
	previous_position = global_position

func _physics_process(delta):
	# Вычисляем скорость движения
	velocity = (global_position - previous_position) / delta if delta > 0 else Vector2.ZERO
	previous_position = global_position

## Получить скорость движения лифта
func get_velocity() -> Vector2:
	return velocity