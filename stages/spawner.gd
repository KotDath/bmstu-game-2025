extends Node3D
class_name Spawner

@export_group("Spawn Distance")
@export var min_spawn_distance: float = 5.0   # Минимальная дистанция спавна от игрока
@export var max_spawn_distance: float = 15.0  # Максимальная дистанция спавна от игрока

@export_group("Spawn Settings")
@export var spawn_interval: float = 1.0       # Интервал между спавнами
@export var max_enemies: int = 20             # Максимальное количество врагов одновременно

# Структура для хранения сцены и её веса
class SpawnableScene:
	var scene: PackedScene
	var weight: float
	func _init(_scene: PackedScene, _weight: float):
		scene = _scene
		weight = _weight

@export var spawnable_scenes: Array[Dictionary] = [
	{"scene": preload("res://entities/enemies/book/enemy_book.tscn"), "weight": 1.0},
	{"scene": preload("res://entities/enemies/range_book/range_book.tscn"), "weight": 0.5}
]

@export_group("Spawn Validation")
@export var max_spawn_attempts: int = 10      # Максимальное количество попыток найти валидную позицию
@export var ground_check_distance: float = 2.0  # Дистанция проверки земли
@export var collision_check_radius: float = 1.0  # Радиус проверки коллизий

@export_group("Debug")
@export var show_spawn_zones: bool = false    # Показывать зоны спавна
@export var debug_zone_opacity: float = 0.2  # Прозрачность зон отладки

var timer: Timer

var debug_zones: Array[MeshInstance3D] = []

@export_group("Progression")
@export var progression_enabled: bool = true
@export var time_to_max_difficulty: float = 120.0  # Время до максимальной сложности (сек)
@export var min_spawn_interval: float = 0.4        # Минимально возможный интервал спавна
@export var max_max_enemies: int = 35              # Максимальный потолок для max_enemies

var start_spawn_interval: float
var start_max_enemies: int
var elapsed_time: float = 0.0

func _ready():
	# Добавляем спавнер в группу для удобного поиска
	add_to_group("spawner")
	
	# Валидация параметров
	if min_spawn_distance >= max_spawn_distance:
		print("ОШИБКА: min_spawn_distance должна быть меньше max_spawn_distance!")
		min_spawn_distance = max_spawn_distance * 0.5
		print("Автоматически установлено min_spawn_distance = ", min_spawn_distance)
	
	timer = Timer.new()
	timer.wait_time = spawn_interval
	timer.one_shot = false
	timer.autostart = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

	# Инициализация прогрессии
	start_spawn_interval = spawn_interval
	start_max_enemies = max_enemies
	
	# Создаем визуальную отладку если нужно
	if show_spawn_zones:
		create_debug_zones()
	
	print("Spawner готов: мин.дистанция=", min_spawn_distance, ", макс.дистанция=", max_spawn_distance)

func _on_timer_timeout():
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return
	
	# Проверяем лимит врагов
	var current_enemies = get_tree().get_nodes_in_group("enemies")
	if current_enemies.size() >= max_enemies:
		print("Достигнут лимит врагов: ", current_enemies.size(), "/", max_enemies)
		return
	
	# Пытаемся найти валидную позицию для спавна
	var spawn_pos = find_valid_spawn_position(player.global_position)
	if spawn_pos == Vector3.ZERO:
		print("Не удалось найти валидную позицию для спавна")
		return
	
	# Спавним врага
	spawn_enemy_at_position(spawn_pos)

	# Обновляем прогрессию после каждого спавна
	if progression_enabled:
		update_progression()

func _process(delta):
	if progression_enabled:
		elapsed_time += delta

func find_valid_spawn_position(player_pos: Vector3) -> Vector3:
	for attempt in range(max_spawn_attempts):
		# Генерируем случайную позицию в кольце между min и max дистанцией
		var angle = randf() * TAU
		var distance = randf_range(min_spawn_distance, max_spawn_distance)
		var offset = Vector3(cos(angle), 0, sin(angle)) * distance
		var potential_pos = player_pos + offset
		
		# Проверяем, что позиция валидна
		if is_position_valid(potential_pos, player_pos):
			return potential_pos
	
	return Vector3.ZERO  # Не удалось найти позицию

func is_position_valid(pos: Vector3, player_pos: Vector3) -> bool:
	# Проверка 1: Дистанция до игрока в допустимых пределах
	var distance_to_player = pos.distance_to(player_pos)
	if distance_to_player < min_spawn_distance or distance_to_player > max_spawn_distance:
		return false
	
	# Проверка 2: Нет коллизий с другими объектами
	if not is_position_clear(pos):
		return false
	
	# Проверка 3: Есть земля под позицией (опционально)
	if not has_ground_below(pos):
		return false
	
	return true

func is_position_clear(pos: Vector3) -> bool:
	# Создаем запрос для проверки коллизий
	var space_state = get_world_3d().direct_space_state
	var shape = SphereShape3D.new()
	shape.radius = collision_check_radius
	
	var shape_query = PhysicsShapeQueryParameters3D.new()
	shape_query.shape = shape
	shape_query.transform = Transform3D(Basis(), pos)
	shape_query.collision_mask = 1  # Проверяем только основные коллизии
	
	var intersections = space_state.intersect_shape(shape_query)
	
	# Если есть пересечения, позиция не свободна
	return intersections.size() == 0

func has_ground_below(pos: Vector3) -> bool:
	# Делаем raycast вниз для проверки земли
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(
		pos + Vector3.UP * 0.5,  # Начинаем немного выше
		pos + Vector3.DOWN * ground_check_distance  # Проверяем вниз
	)
	query.collision_mask = 1  # Проверяем только основные коллизии
	
	var result = space_state.intersect_ray(query)
	return result.size() > 0  # Если есть пересечение, значит есть земля

# Взвешенный случайный выбор сцены
func pick_weighted_scene() -> PackedScene:
	var total_weight = 0.0
	for entry in spawnable_scenes:
		var weight = float(entry["weight"])
		# Модифицируем вес в зависимости от прогрессии (усиливаем сложных врагов со временем)
		if progression_enabled:
			var t = clamp(elapsed_time / max(time_to_max_difficulty, 0.001), 0.0, 1.0)
			# Предположим, что второй тип врага сложнее — усилим его вес; если типов больше, можно добавить поле "base_weight"/"scale"
			if entry == spawnable_scenes[1]:
				weight = lerp(weight, weight * 2.0, t)
		total_weight += weight
	if total_weight <= 0.0:
		return null
	var r = randf() * total_weight
	var acc = 0.0
	for entry in spawnable_scenes:
		var weight = float(entry["weight"])
		if progression_enabled:
			var t = clamp(elapsed_time / max(time_to_max_difficulty, 0.001), 0.0, 1.0)
			if entry == spawnable_scenes[1]:
				weight = lerp(weight, weight * 2.0, t)
		acc += weight
		if r <= acc:
			return entry["scene"]
	return spawnable_scenes.back()["scene"]

func spawn_enemy_at_position(spawn_pos: Vector3):
	var enemy_scene = pick_weighted_scene()
	if enemy_scene == null:
		print("Нет доступных сцен для спавна!")
		return
	var enemy = enemy_scene.instantiate()
	get_tree().current_scene.add_child(enemy)
	enemy.global_position = spawn_pos
	
	# Подключаем GameManager к сигналу died HealthComponent врага
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager and enemy.has_node("HealthComponent"):
		var health = enemy.get_node("HealthComponent")
		if not health.died.is_connected(game_manager._on_enemy_killed):
			health.died.connect(game_manager._on_enemy_killed)
	
	print("Враг заспавнен в позиции: ", spawn_pos, " (дистанция от игрока: ", spawn_pos.distance_to(get_tree().get_first_node_in_group("player").global_position), ")")

func update_progression():
	# Коэффициент прогрессии 0..1
	var t = clamp(elapsed_time / max(time_to_max_difficulty, 0.001), 0.0, 1.0)
	# Интервал спавна плавно уменьшаем
	var new_interval = lerp(start_spawn_interval, min_spawn_interval, t)
	if abs(new_interval - timer.wait_time) > 0.01:
		timer.wait_time = new_interval
	# Лимит врагов растёт
	max_enemies = int(round(lerp(float(start_max_enemies), float(max_max_enemies), t)))

# Функция для изменения параметров спавна во время игры
func set_spawn_distances(min_dist: float, max_dist: float):
	min_spawn_distance = min_dist
	max_spawn_distance = max_dist
	
	if min_spawn_distance >= max_spawn_distance:
		min_spawn_distance = max_spawn_distance * 0.5
	
	print("Дистанции спавна обновлены: мин=", min_spawn_distance, ", макс=", max_spawn_distance)

# Функция для управления спавном
func set_spawning_enabled(enabled: bool):
	if timer:
		timer.paused = not enabled
		print("Спавн врагов: ", "включен" if enabled else "выключен")

# Функция для получения статистики
func get_spawn_stats() -> Dictionary:
	var enemies = get_tree().get_nodes_in_group("enemies")
	return {
		"current_enemies": enemies.size(),
		"max_enemies": max_enemies,
		"spawning_enabled": not timer.paused if timer else false,
		"min_distance": min_spawn_distance,
		"max_distance": max_spawn_distance
	}

# Функции визуальной отладки
func create_debug_zones():
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Игрок не найден для создания зон отладки")
		return
	
	# Удаляем старые зоны
	clear_debug_zones()
	
	# Создаем внешний круг (максимальная дистанция)
	var outer_zone = create_debug_circle(player.global_position, max_spawn_distance, Color.RED)
	debug_zones.append(outer_zone)
	
	# Создаем внутренний круг (минимальная дистанция)
	var inner_zone = create_debug_circle(player.global_position, min_spawn_distance, Color.GREEN)
	debug_zones.append(inner_zone)
	
	print("Зоны отладки созданы: зеленая (мин) и красная (макс)")

func create_debug_circle(center: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	add_child(mesh_instance)
	
	# Создаем цилиндрический меш для круга
	var cylinder = CylinderMesh.new()
	cylinder.height = 0.1  # Очень тонкий цилиндр
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	
	# Создаем материал
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(color.r, color.g, color.b, debug_zone_opacity)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.flags_unshaded = true
	material.no_depth_test = true
	cylinder.surface_set_material(0, material)
	
	mesh_instance.mesh = cylinder
	mesh_instance.global_position = center
	
	return mesh_instance

func clear_debug_zones():
	for zone in debug_zones:
		if is_instance_valid(zone):
			zone.queue_free()
	debug_zones.clear()

func update_debug_zones():
	if show_spawn_zones:
		create_debug_zones()

func toggle_debug_zones():
	show_spawn_zones = not show_spawn_zones
	if show_spawn_zones:
		create_debug_zones()
	else:
		clear_debug_zones()
	print("Зоны отладки спавна: ", "включены" if show_spawn_zones else "выключены")
