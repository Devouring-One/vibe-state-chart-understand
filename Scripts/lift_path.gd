extends Path2D

@export_group("Основные настройки")
@export var lift_speed: float = 50.0  # Скорость движения лифта
@export var wait_time: float = 2.0    # Время ожидания на концах (обычный режим)
@export var auto_start: bool = true   # Автозапуск при загрузке

@export_group("Циклический режим")
@export var loop_mode: bool = false   # Непрерывное движение по кругу
@export var loop_speed_multiplier: float = 1.0  # Множитель скорости в цикле
@export_enum("Прямое:1", "Обратное:-1") var loop_direction: int = 1  # Направление цикла

@onready var path_follow: PathFollow2D = $PathFollow2D
@onready var lift: Node2D = $PathFollow2D/Lift

var is_moving: bool = false
var direction: int = 1  # 1 = вверх/вперед, -1 = вниз/назад
var wait_timer: float = 0.0
var is_waiting: bool = false

func _ready():
	# Проверяем корректность настроек
	if loop_direction == 0:
		loop_direction = 1
	
	if loop_speed_multiplier <= 0:
		loop_speed_multiplier = 1.0
	
	_update_direction()
	if auto_start:
		start_lift()

func _physics_process(delta):
	if not is_moving or not path_follow:
		return
		
	# В циклическом режиме не ждем
	if is_waiting and not loop_mode:
		wait_timer -= delta
		if wait_timer <= 0:
			is_waiting = false
			direction *= -1
		return
	
	# Вычисляем новую позицию
	var path_length = curve.get_baked_length()
	if path_length <= 0:
		return
		
	var current_speed = lift_speed * (loop_speed_multiplier if loop_mode else 1.0)
	var move_distance = current_speed * delta * direction
	var old_progress = path_follow.progress
	var new_progress = old_progress + move_distance
	

	
	# Обрабатываем границы пути
	_handle_path_boundaries(new_progress, path_length)
	
	# Обновляем позицию лифта
	_update_lift_position()

func _handle_path_boundaries(new_progress: float, path_length: float):
	"""Обрабатывает достижение границ пути"""
	if loop_mode:
		# Циклический режим - просто зацикливаем без изменения направления
		if new_progress >= path_length:
			path_follow.progress = 0.0
		elif new_progress < 0:
			path_follow.progress = path_length
		else:
			path_follow.progress = new_progress
	else:
		# Обычный режим - останавливаемся на концах
		if new_progress >= path_length:
			path_follow.progress = path_length
			start_waiting()
		elif new_progress <= 0:
			path_follow.progress = 0
			start_waiting()
		else:
			path_follow.progress = new_progress

func _update_lift_position():
	"""Обновляет физическую позицию лифта"""
	if lift and lift is AnimatableBody2D:
		var new_transform = Transform2D()
		new_transform.origin = path_follow.global_position
		lift.set_global_transform(new_transform)

func start_lift():
	is_moving = true

func stop_lift():
	is_moving = false
	is_waiting = false

func start_waiting():
	if loop_mode:
		return  # В циклическом режиме не ждем	
	is_waiting = true
	wait_timer = wait_time

func _on_lift_clicked():
	if is_moving:
		stop_lift()
	else:
		start_lift()

func _update_direction():
	"""Обновляет направление движения в зависимости от режима"""
	if loop_mode:
		direction = loop_direction

func toggle_loop_mode():
	"""Переключает режим движения лифта"""
	loop_mode = !loop_mode
	is_waiting = false
	_update_direction()

func set_loop_mode(enabled: bool):
	"""Устанавливает циклический режим"""
	loop_mode = enabled
	is_waiting = false
	_update_direction()

func set_loop_direction(dir: int):
	"""Устанавливает направление движения в циклическом режиме"""
	loop_direction = 1 if dir > 0 else -1
	_update_direction()

func toggle_loop_direction():
	"""Переключает направление движения в циклическом режиме"""
	loop_direction *= -1
	_update_direction()
