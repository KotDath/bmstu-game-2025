extends Node

@export var speed := 3.0
@export var rotation_speed := 5.0  # Скорость поворота к игроку
@export var repath_interval: float = 1.0 # Интервал обновления пути (сек)
@export var attack_distance: float = 2.0 # расстояние, на котором наносится урон
@export var min_player_distance: float = 1.0 # минимальное расстояние до игрока

@onready var agent := $"../NavigationAgent3D"
@onready var body: CharacterBody3D = get_parent() as CharacterBody3D

var player: Player
var repath_timer: float = 0.0

# Сигнал для атаки игрока
signal attack_player()

# Модификаторы движения (замедление/пин)
var speed_multiplier: float = 1.0
var slow_timer: float = 0.0

# Нокбэк состояние
var knockback_timer: float = 0.0
var knockback_velocity: Vector3 = Vector3.ZERO

func _ready():
	player = get_tree().get_first_node_in_group("player")

func get_horizontal_distance_to_player() -> float:
	var player_pos = player.global_transform.origin
	var enemy_pos = body.global_transform.origin
	return Vector2(player_pos.x, player_pos.z).distance_to(Vector2(enemy_pos.x, enemy_pos.z))

func _physics_process(delta):
	if not player or not body:
		return

	# Обновляем таймеры эффектов
	if slow_timer > 0.0:
		slow_timer -= delta
		if slow_timer <= 0.0:
			speed_multiplier = 1.0

	if knockback_timer > 0.0:
		knockback_timer -= delta
		# Во время нокбэка игнорируем навигацию и просто двигаем тело по заданной скорости
		body.velocity = knockback_velocity
		# Плавно затухаем импульс
		knockback_velocity = knockback_velocity.move_toward(Vector3.ZERO, 20.0 * delta)
		body.move_and_slide()
		return

	var distance_to_player = get_horizontal_distance_to_player()
	
	# Поворачиваем врага к игроку
	var direction_to_player = (player.global_transform.origin - body.global_transform.origin).normalized()
	if direction_to_player.length() > 0:
		var target_rotation = atan2(direction_to_player.x, direction_to_player.z)
		var current_rotation = body.rotation.y
		var new_rotation = lerp_angle(current_rotation, target_rotation, rotation_speed * delta)
		body.rotation.y = new_rotation

	# Логика движения в зависимости от расстояния
	if distance_to_player > attack_distance:
		# Игрок далеко — идём к нему
		move_toward_player(delta)
	elif distance_to_player < min_player_distance:
		# Слишком близко — убегаем от игрока
		move_away_from_player(delta)
	else:
		# В диапазоне атаки — стоим и атакуем
		body.velocity = Vector3.ZERO
		attack_player.emit()
	
	# Применяем гравитацию если враг не на земле
	
	body.move_and_slide()

func move_toward_player(delta):
	repath_timer -= delta
	if repath_timer <= 0.0:
		repath_timer = repath_interval
		agent.target_position = player.global_transform.origin

	# Движение к игроку
	if agent.is_navigation_finished():
		body.velocity = Vector3.ZERO
		return

	var direction = (agent.get_next_path_position() - body.global_transform.origin).normalized()
	var used_speed = speed * speed_multiplier
	body.velocity = direction * used_speed

func move_away_from_player(delta):
	# Убегаем в противоположную от игрока сторону (только по горизонтали)
	var direction_away = (body.global_transform.origin - player.global_transform.origin)
	direction_away.y = 0  # убираем вертикальную компоненту
	direction_away = direction_away.normalized()
	
	# Устанавливаем цель навигации в противоположную сторону
	repath_timer -= delta
	if repath_timer <= 0.0:
		repath_timer = repath_interval
		var escape_target = body.global_transform.origin + direction_away * 5.0 # убегаем на 5 метров
		agent.target_position = escape_target

	# Движение от игрока
	if not agent.is_navigation_finished():
		var direction = (agent.get_next_path_position() - body.global_transform.origin).normalized()
		var used_speed = speed * speed_multiplier
		body.velocity = direction * used_speed
	else:
		# Если навигация не может найти путь, просто двигаемся в противоположную сторону
		var used_speed = speed * speed_multiplier
		body.velocity = direction_away * used_speed

# Публичные эффекты статусов
func apply_slow(multiplier: float, duration: float):
	# multiplier в [0..1], где 0 — полная остановка
	speed_multiplier = clampf(multiplier, 0.0, 1.0)
	slow_timer = max(duration, 0.0)

func apply_knockback(direction: Vector3, strength: float, duration: float):
	var dir = direction.normalized()
	# Добавим небольшой подъём, чтобы избежать залипания в плоскости
	knockback_velocity = Vector3(dir.x, 0.2, dir.z) * strength
	knockback_timer = max(duration, 0.0)
