class_name Player
extends CharacterBody2D

## Emitted when this node is clicked with a mouse 
signal clicked(node:Node2D)

const SPEED = 100.0
const JUMP_VELOCITY = -300.0

## Настройки стрельбы
const BULLET_SPEED = 300.0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var _gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

## Сцена пули - назначить в Inspector
@export var bullet_scene: PackedScene


@onready var _sprite: Sprite2D = $Sprite
@onready var _state_chart: StateChart = $StateChart
@onready var _animation_tree: AnimationTree = $AnimationTree
@onready var _animation_state_machine: AnimationNodeStateMachinePlayback = _animation_tree.get("parameters/playback")

## Flag indicating if the character was on the floor in the last frame.
var _was_on_floor:bool = false

## Ссылка на камеру (кешируем для производительности)
var _camera: Camera2D = null

func _ready():
	# Ищем уже существующую камеру в сцене
	_camera = get_tree().get_first_node_in_group("camera")
	
	if _camera:
		# Если камера найдена, настраиваем её
		_camera.target = self
		_camera.global_position = global_position
		_camera.make_current()
	else:
		print("Камера не найдена в сцене!")

func _physics_process(delta: float) -> void:
	var direction = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if signf(velocity.x) != 0:
		_sprite.flip_h = velocity.x < 0
	
	move_and_slide()

	if is_on_floor():
		velocity.y = 0
		if not _was_on_floor:
			_was_on_floor = true
			_state_chart.send_event("grounded")
	else:
		velocity.y += _gravity * delta
		if _was_on_floor:
			_was_on_floor = false
			_state_chart.send_event("airborne")

	if velocity.length_squared() <= 0.005:
		_animation_state_machine.travel("idle")
	else:
		_animation_state_machine.travel("move")
	
	_check_and_push_crates(direction)


func _on_jump_enabled_state_physics_processing(_delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
		_state_chart.send_event("jump")


func _on_double_jump_jump() -> void:
	_animation_state_machine.travel("doubleJump")


func _on_input_event(_viewport:Node, event:InputEvent, _shape_idx:int):
	# if the left mouse button is up emit the clicked signal
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed() == false:
			clicked.emit(self)


func _check_and_push_crates(direction: float):
	if abs(direction) < 0.1:
		return
		
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider and collider.has_method("push"):
			var push_direction = Vector2(sign(direction), 0)
			var collision_normal = collision.get_normal()
			if collision_normal.dot(push_direction) < -0.5:
				collider.push(push_direction)


func _on_can_shoot_state_processing(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		shoot()
		_state_chart.send_event("shoot")


func shoot() -> void:
	# Проверяем, что сцена пули назначена
	if not bullet_scene:
		print("Bullet scene не назначена в Inspector!")
		return
	
	# Создаем экземпляр пули
	var bullet = bullet_scene.instantiate()
	
	# Добавляем пулю в сцену (в тот же родительский узел, что и игрок)
	get_parent().add_child(bullet)
	
	# Определяем направление выстрела (в сторону, куда смотрит персонаж)
	var shoot_direction = Vector2(1, 0)  # По умолчанию вправо
	if _sprite.flip_h:  # Если спрайт повернут влево
		shoot_direction = Vector2(-1, 0)
	
	# Позиционируем пулю в центре игрока
	bullet.global_position = global_position + Vector2(0, 0)
	
	# Настраиваем z-index чтобы пуля была за игроком
	bullet.z_index = z_index - 1
	
	# Передаем ссылку на игрока, чтобы пуля его игнорировала
	if bullet.has_method("set_shooter"):
		bullet.set_shooter(self)
	
	# Устанавливаем скорость пули (зависит от того, какие методы есть у пули)
	if bullet.has_method("set_direction"):
		bullet.set_direction(shoot_direction, BULLET_SPEED)
	elif bullet.has_method("set_velocity"):
		bullet.set_velocity(shoot_direction * BULLET_SPEED)
	else:
		# Если у пули есть velocity (CharacterBody2D/RigidBody2D)
		if "velocity" in bullet:
			bullet.velocity = shoot_direction * BULLET_SPEED
		elif "linear_velocity" in bullet:
			bullet.linear_velocity = shoot_direction * BULLET_SPEED
