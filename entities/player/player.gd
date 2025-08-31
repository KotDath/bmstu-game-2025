extends CharacterBody3D
class_name Player

# Настройки движения
@export_group("Movement")
@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var acceleration: float = 20.0

# Dash параметры
@export_group("Dash")
@export var dash_force: float = 15.0  # Сила рывка
@export var dash_duration: float = 0.2  # Длительность рывка
@export var dash_cooldown: float = 0.5  # Кулдаун между рывками

# Weapon parameters resource
@export_group("Weapon")
@export var weapon_params: WeaponParameters

# Weapon lag параметры
@export_group("Weapon Lag")
@export var weapon_lag_speed: float = 8.0  # Скорость интерполяции поворота оружия
var weapon_target_rotation: Quaternion = Quaternion.IDENTITY
var weapon_current_rotation: Quaternion = Quaternion.IDENTITY

# Strafe tilt параметры
@export_group("Strafe Tilt")
@export var strafe_tilt_amount: float = 0.12 # Максимальный угол наклона (в радианах)
@export var strafe_tilt_speed: float = 10.0  # Скорость интерполяции наклона
var current_strafe_tilt: float = 0.0

var weapon_sway_amount: float = 0.02
var weapon_sway_speed: float = 8.0
var weapon_sway_x_amplitude: float = 0.02
var weapon_sway_y_amplitude: float = 0.01
var weapon_sway_time_multiplier: float = 2.0
var is_automatic: bool = false
var weapon_cooldown_timer: float = 0.0

var recoil_force: float = 0.1
var recoil_recovery_speed: float = 1.0
var max_recoil: float = 0.5

var current_recoil: float = 0.0
var weapon_sway_timer: float = 0.0
var weapon_default_position: Vector3

# Dash переменные
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var is_dashing: bool = false
var dash_direction: Vector3 = Vector3.ZERO

# Неуязвимость после дэша
var invincibility_duration: float = 1.0  # Длительность неуязвимости
var invincibility_timer: float = 0.0
var is_invincible: bool = false

# Ссылки на узлы
@onready var camera: Camera3D = $Camera3D
@onready var weapon_holder: Node3D = $Camera3D/WeaponHolder
@onready var health_component: HealthComponent = $HealthComponent
@onready var buff_timer: Timer = $BuffTimer

# Переменные для управления камерой
var mouse_captured: bool = false
var current_speed: float = speed
var target_velocity: Vector3 = Vector3.ZERO

var fire_pressed: bool = false

@onready var shot_audio : AudioStreamPlayer3D = $AudioStreamPlayer3D

# Переменная для лазерного оружия
var current_laser_weapon: LazerWeapon = null

# Переменная для оружия ближнего боя
var current_melee_weapon: RulerWeapon = null

var is_buffed: bool = false

func _ready():
	# Добавляем игрока в группу для AI компонентов
	add_to_group("player")
	
	# Подключаем сигналы здоровья
	if health_component:
		print("Подключаем сигналы здоровья игрока")
		health_component.died.connect(_on_player_died)
		health_component.health_changed.connect(_on_health_changed)
		print("Начальное здоровье игрока: ", health_component.current_health, "/", health_component.max_health)
	else:
		print("ОШИБКА: HealthComponent не найден у игрока!")
	
	# Захватываем мышь при запуске
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_captured = true
	weapon_default_position = weapon_holder.position
	weapon_current_rotation = Quaternion.from_euler(weapon_holder.global_rotation)
	weapon_target_rotation = Quaternion.from_euler(weapon_holder.global_rotation)
	
	# Применяем параметры оружия из ресурса
	apply_weapon_parameters()
	
	# Подключаемся к сигналам weapon pickup'ов - убираем, теперь pickup'ы сами подключаются
	# connect_weapon_pickups()
	
	# Уведомляем UI о готовности игрока
	call_deferred("notify_ui_ready")

func notify_ui_ready():
	print("Игрок уведомляет UI о готовности")
	if InteractionUi:
		InteractionUi.notify_player_ready(self)

func apply_weapon_parameters():
	if weapon_params:
		weapon_sway_x_amplitude = weapon_params.weapon_sway_x
		weapon_sway_y_amplitude = weapon_params.weapon_sway_y
		weapon_sway_time_multiplier = weapon_params.weapon_sway_time
		weapon_sway_amount = weapon_params.weapon_sway_amount
		weapon_sway_speed = weapon_params.weapon_sway_speed
		is_automatic = weapon_params.is_automatic
		recoil_force = weapon_params.recoil_force
		recoil_recovery_speed = weapon_params.recoil_recovery_speed
		max_recoil = weapon_params.max_recoil

func _input(event):
	# Обработка захвата/освобождения мыши
	if event.is_action_pressed("ui_cancel"):
		if mouse_captured:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			mouse_captured = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			mouse_captured = true

	# Обработка выстрела
	if event.is_action_pressed("fire"):
		fire_pressed = true
		# Активируем лазер если это лазерное оружие
		if current_laser_weapon:
			current_laser_weapon.set_laser_active(true)
	elif event.is_action_released("fire"):
		fire_pressed = false
		# Деактивируем лазер если это лазерное оружие
		if current_laser_weapon:
			current_laser_weapon.set_laser_active(false)

	# Обработка лечения для тестирования (клавиша H)
	if event.is_action_pressed("ui_home") or (event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_H):
		if health_component:
			health_component.heal(25.0)
			print("Игрок восстановил 25 HP")
	
	# Тестовая команда: убить ближайшего врага (клавиша K)
	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_K:
		test_kill_nearest_enemy()
	
	# Тестовая команда: получить урон (клавиша J)
	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_J:
		if health_component:
			health_component.damage(25.0)
			print("Игрок получил 25 урона для тестирования")
	
	# Тестовая команда: управление спавном (клавиша O)
	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_O:
		toggle_spawning()
	
	# Тестовая команда: статистика спавна (клавиша P)
	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_P:
		show_spawn_stats()
	
	# Тестовая команда: переключение зон отладки спавна (клавиша I)
	if event is InputEventKey and event.pressed and !event.echo and event.keycode == KEY_I:
		toggle_debug_zones()

	# Обработка движения мыши для камеры
	if event is InputEventMouseMotion and mouse_captured:
		# Поворот камеры влево-вправо
		rotate_y(-event.relative.x * mouse_sensitivity)
		# Поворот камеры вверх-вниз (от -90 до 90 градусов)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2 + 0.5, PI/2 - 0.5)

func _process(delta):
	# Обновляем таймер кулдауна оружия
	if weapon_cooldown_timer > 0:
		weapon_cooldown_timer -= delta

	# Проверяем, есть ли лазерное оружие
	if current_laser_weapon:
		# Для лазера не нужна логика автоматической стрельбы
		# Лазер управляется напрямую через нажатие/отпускание кнопки
		return
	
	# Проверяем, есть ли оружие ближнего боя
	if current_melee_weapon:
		# Для ближнего боя используем обычную логику с кулдауном
		if fire_pressed and weapon_cooldown_timer <= 0:
			current_melee_weapon.perform_attack()
			weapon_cooldown_timer = weapon_params.weapon_cooldown if weapon_params else 0.8
			fire_pressed = false  # Однократная атака
		return
	
	# Обычная логика стрельбы для не-лазерного оружия
	if is_automatic:
		if fire_pressed and weapon_cooldown_timer <= 0:
			shoot()
	else:
		if fire_pressed and weapon_cooldown_timer <= 0:
			shoot()
			fire_pressed = false

func _physics_process(delta):
	# Получаем направление движения
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Обработка рывка
	if Input.is_action_just_pressed("sprint") and is_on_floor() and dash_cooldown_timer <= 0:
		# Начинаем рывок
		is_dashing = true
		dash_timer = dash_duration
		dash_cooldown_timer = dash_cooldown
		dash_direction = direction.normalized()
		if dash_direction.length() == 0:
			dash_direction = -camera.global_transform.basis.z  # Рывок вперёд если не двигаемся
		
		# Активируем неуязвимость после дэша
		is_invincible = true
		invincibility_timer = invincibility_duration
		print("Дэш! Неуязвимость активирована на ", invincibility_duration, " секунд")
	
	# Обновляем таймеры
	if dash_timer > 0:
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
	
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta
	
	# Обновляем таймер неуязвимости
	if invincibility_timer > 0:
		invincibility_timer -= delta
		
		# Визуальный эффект мерцания
		var blink_speed = 10.0  # Скорость мерцания
		var alpha = (sin(invincibility_timer * blink_speed) + 1.0) * 0.5
		
		if invincibility_timer <= 0:
			is_invincible = false
			print("Неуязвимость закончилась")
	
	# Применяем рывок или обычное движение
	if is_dashing:
		velocity.x = dash_direction.x * dash_force
		velocity.z = dash_direction.z * dash_force
	else:
		# Обычное движение
		if direction:
			target_velocity.x = direction.x * speed
			target_velocity.z = direction.z * speed
		else:
			target_velocity.x = 0
			target_velocity.z = 0
		
		velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	
	# Обработка прыжка
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	# Применяем гравитацию
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	
	# Применяем движение
	move_and_slide()

	# Strafe tilt (наклон камеры при движении влево/вправо)
	var strafe = Input.get_axis("move_left", "move_right")
	var target_tilt = -strafe * strafe_tilt_amount
	current_strafe_tilt = lerp(current_strafe_tilt, target_tilt, strafe_tilt_speed * delta)

	# Применяем наклон к камере и ограничиваем угол обзора по X
	var cam_rot = camera.rotation
	cam_rot.z = current_strafe_tilt
	cam_rot.x = clamp(cam_rot.x, -PI/2, PI/2)
	camera.rotation = cam_rot

	var local_velocity = camera.global_transform.basis.inverse() * Vector3(velocity.x, 0, velocity.z)
	var forward_movement = abs(local_velocity.z)
	if forward_movement > 0.1:
		weapon_sway_timer += delta * weapon_sway_speed
	else:
		weapon_sway_timer = 0.0

	var sway_x = 0.0
	var sway_y = 0.0
	if forward_movement > 0.1:
		var speed_ratio = current_speed / speed # Assuming horizontal_speed is current_speed
		var adjusted_time_multiplier = weapon_sway_time_multiplier * speed_ratio
		sway_x = sin(weapon_sway_timer * adjusted_time_multiplier) * weapon_sway_x_amplitude
		sway_y = abs(cos(weapon_sway_timer * adjusted_time_multiplier) * weapon_sway_y_amplitude)

	var target_offset = Vector3(
		-local_velocity.x * weapon_sway_amount + sway_x, # Влево/вправо + синус
		-local_velocity.z * weapon_sway_amount * 0.5 + sway_y, # Вперёд/назад + косинус
		0
	)

	# Weapon lag (запаздывание оружия при повороте камеры)
	weapon_target_rotation = Quaternion.from_euler(camera.global_rotation)
	weapon_current_rotation = weapon_current_rotation.slerp(weapon_target_rotation, weapon_lag_speed * delta)

	# Применяем отдачу
	var recoil_rotation = Vector3(current_recoil, 0, 0)  # Отдача вниз
	var recoil_position = Vector3(0, 0, current_recoil * 0.5)  # Отодвигание назад
	var final_rotation = weapon_current_rotation.get_euler() + recoil_rotation
	weapon_holder.global_rotation = final_rotation

	# Итоговая позиция: sway + recoil
	var final_position = weapon_default_position + target_offset + recoil_position
	weapon_holder.position = weapon_holder.position.lerp(final_position, 8 * delta)

	# Восстанавливаем отдачу
	current_recoil = max(current_recoil - recoil_recovery_speed * delta, 0.0)
# Функция выстрела
func shoot():
	# Проверяем кулдаун оружия
	if weapon_cooldown_timer > 0:
		return
	
	# Устанавливаем кулдаун
	if weapon_params:
		weapon_cooldown_timer = weapon_params.weapon_cooldown
	else:
		weapon_cooldown_timer = 0.1  # Значение по умолчанию
	
	# Добавляем отдачу
	current_recoil = min(current_recoil + recoil_force, max_recoil)

	# Проигрываем звук выстрела
	if weapon_params and weapon_params.fire_sound:
		shot_audio = AudioStreamPlayer3D.new()
		shot_audio.stream = weapon_params.fire_sound
		shot_audio.transform.origin = weapon_holder.global_transform.origin
		shot_audio.volume_db = 6.0 # Увеличенная громкость
		get_tree().current_scene.add_child(shot_audio)
		shot_audio.play()
		# Удаляем плеер после окончания
		shot_audio.connect("finished", _on_sound_finished)
	else:
		# Используем общий звук выстрела из AudioManager
		AudioManager.play_shot_sound(weapon_holder.global_position)
	
	# Создаём и запускаем снаряд
	spawn_projectile()

func _on_sound_finished():
	pass

func spawn_projectile():
	if not weapon_params or not weapon_params.projectile_scene:
		print("Нет снаряда для стрельбы")
		return
	
	# Создаём снаряд
	var projectile = weapon_params.projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	
	# Позиционируем снаряд в позиции оружия
	projectile.global_position = weapon_holder.global_position
	
	# Вычисляем направление с разбросом
	var base_direction = -camera.global_transform.basis.z  # Направление камеры
	var spread_direction = apply_spread(base_direction, weapon_params.spread_angle)
	
	# Запускаем снаряд
	if projectile.has_method("launch"):
		projectile.launch(spread_direction, weapon_params.projectile_speed, self)
	
	print("Выстрел! Снаряд: ", weapon_params.projectile_scene.resource_path)

func apply_spread(direction: Vector3, spread_degrees: float) -> Vector3:
	if spread_degrees <= 0:
		return direction
	
	# Конвертируем градусы в радианы
	var spread_radians = deg_to_rad(spread_degrees)
	
	# Генерируем случайные углы для разброса по кругу
	var random_angle = randf() * TAU  # Случайный угол от 0 до 2π
	var random_distance = randf() * spread_radians  # Случайное расстояние от центра
	
	# Создаём вектор разброса в локальной системе координат
	var spread_x = sin(random_angle) * sin(random_distance)
	var spread_y = cos(random_angle) * sin(random_distance)
	var spread_z = cos(random_distance)
	
	# Преобразуем направление в систему координат камеры
	var camera_basis = camera.global_transform.basis
	var spread_direction = camera_basis * Vector3(spread_x, spread_y, -spread_z)
	
	return spread_direction.normalized()

# Геттеры для других систем
func get_camera() -> Camera3D:
	return camera

func get_weapon_holder() -> Node3D:
	return weapon_holder

# Смена оружия
func equip_weapon(weapon_scene: PackedScene, weapon_params: WeaponParameters):
	# Деактивируем текущий лазер если он есть
	if current_laser_weapon:
		current_laser_weapon.set_laser_active(false)
		current_laser_weapon = null
	
	# Сбрасываем оружие ближнего боя
	if current_melee_weapon:
		current_melee_weapon = null
	
	for child in weapon_holder.get_children():
		weapon_holder.remove_child(child)
		child.call_deferred("queue_free")
	
	# Спавним новое оружие
	if weapon_scene:
		var new_weapon = weapon_scene.instantiate()
		weapon_holder.add_child(new_weapon)
		
		# Проверяем, является ли это лазерным оружием
		if new_weapon is LazerWeapon:
			current_laser_weapon = new_weapon as LazerWeapon
			print("Лазерное оружие экипировано!")
		elif new_weapon is RulerWeapon:
			current_melee_weapon = new_weapon as RulerWeapon
			print("Оружие ближнего боя экипировано!")
		else:
			current_laser_weapon = null
			current_melee_weapon = null
	
	# Обновляем параметры оружия
	if weapon_params:
		self.weapon_params = weapon_params
		# Обновляем переменные из ресурса
		weapon_sway_amount = weapon_params.weapon_sway_amount
		weapon_sway_speed = weapon_params.weapon_sway_speed
		weapon_sway_x_amplitude = weapon_params.weapon_sway_x
		weapon_sway_y_amplitude = weapon_params.weapon_sway_y
		weapon_sway_time_multiplier = weapon_params.weapon_sway_time
		is_automatic = weapon_params.is_automatic
		recoil_force = weapon_params.recoil_force
		recoil_recovery_speed = weapon_params.recoil_recovery_speed
		max_recoil = weapon_params.max_recoil
	
	print("Оружие заменено: ", weapon_scene.resource_path if weapon_scene else "None")

func _on_weapon_picked_up(weapon_scene: PackedScene, weapon_params: WeaponParameters):
	equip_weapon(weapon_scene, weapon_params)

func _on_player_died():
	print("Игрок погиб!")
	# Воспроизводим звук смерти
	AudioManager.play_player_death_sound()
	
	# Можно добавить экран смерти, перезапуск уровня и т.д.
	# Пока просто перезапускаем сцену
	get_tree().reload_current_scene()

func _on_health_changed(current_health: float, max_health: float):
	print("Игрок: Здоровье изменилось: ", current_health, "/", max_health)
	# Здесь можно обновить UI здоровья

# Геттер для получения здоровья игрока
func get_health_component() -> HealthComponent:
	return health_component

# Геттер для проверки неуязвимости
func is_player_invincible() -> bool:
	return is_invincible

# Тестовая функция для проверки дропа
func test_kill_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		print("Нет врагов для тестирования дропа")
		return
	
	# Находим ближайшего врага
	var nearest_enemy = null
	var nearest_distance = INF
	
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy
	
	if nearest_enemy:
		# Убиваем врага
		var enemy_health = nearest_enemy.get_node_or_null("HealthComponent")
		if enemy_health and enemy_health.has_method("damage"):
			print("Тестовое убийство врага: ", nearest_enemy.name, " (дистанция: ", nearest_distance, ")")
			enemy_health.damage(enemy_health.max_health)  # Мгновенная смерть
		else:
			print("У врага ", nearest_enemy.name, " нет HealthComponent")
	else:
		print("Не удалось найти ближайшего врага")

# Рекурсивный поиск всех узлов с классом 'Spawner' (по class_name)
func find_spawners_recursive(node: Node) -> Array:
	var result = []
	if node.get_class() == "Spawner":
		result.append(node)
	for child in node.get_children():
		result.append_array(find_spawners_recursive(child))
	return result

# Функции управления спавном
func toggle_spawning():
	var spawners = get_tree().get_nodes_in_group("spawner")
	if spawners.is_empty():
		# Рекурсивно ищем спавнеры по имени класса
		spawners = find_spawners_recursive(get_tree().current_scene)
	
	if spawners.is_empty():
		print("Спавнеры не найдены!")
		return
	
	for spawner in spawners:
		if spawner.has_method("set_spawning_enabled"):
			# Переключаем состояние спавна
			var stats = spawner.get_spawn_stats()
			var new_state = not stats.spawning_enabled
			spawner.set_spawning_enabled(new_state)
			print("Спавнер ", spawner.name, ": ", "включен" if new_state else "выключен")

func show_spawn_stats():
	var spawners = get_tree().get_nodes_in_group("spawner")
	if spawners.is_empty():
		spawners = find_spawners_recursive(get_tree().current_scene)
	
	if spawners.is_empty():
		print("Спавнеры не найдены!")
		return
	
	print("=== СТАТИСТИКА СПАВНА ===")
	for i in range(spawners.size()):
		var spawner = spawners[i]
		if spawner.has_method("get_spawn_stats"):
			var stats = spawner.get_spawn_stats()
			print("Спавнер #", i + 1, ":")
			print("  Врагов: ", stats.current_enemies, "/", stats.max_enemies)
			print("  Спавн: ", "включен" if stats.spawning_enabled else "выключен")
			print("  Дистанция: ", stats.min_distance, "-", stats.max_distance)
	print("========================")

func toggle_debug_zones():
	var spawners = get_tree().get_nodes_in_group("spawner")
	if spawners.is_empty():
		spawners = find_spawners_recursive(get_tree().current_scene)
	
	if spawners.is_empty():
		print("Спавнеры не найдены!")
		return
	
	for spawner in spawners:
		if spawner.has_method("toggle_debug_zones"):
			spawner.toggle_debug_zones()

func set_is_buffed(value: bool, duration: float = 10.0):
	if is_buffed == value and value:
		buff_timer.start(duration)
		return
	is_buffed = value
	if is_buffed:
		speed *= 2.0
		if weapon_params:
			weapon_params.weapon_cooldown /= 2.0
			apply_weapon_parameters()
		print("Бафф кофе активирован!")
		buff_timer.start(duration)
	else:
		speed /= 2.0
		if weapon_params:
			weapon_params.weapon_cooldown *= 2.0
			apply_weapon_parameters()
		print("Бафф кофе снят!")

func _on_buff_timer_timeout() -> void:
	set_is_buffed(false)
