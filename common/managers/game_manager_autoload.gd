extends Node

signal kills_updated(current_kills: int, required_kills: int)
signal time_updated(time_left: float)
signal level_completed()

@export var required_kills: int = 10  # Требуемое количество убийств
@export var level_time: float = 120.0  # Время уровня в секундах (2 минуты)
@export var next_level_scene: PackedScene  # Следующий уровень

var current_kills: int = 0
var time_left: float = 0.0
var level_active: bool = false

func start_level():
	level_active = true
	current_kills = 0
	time_left = level_time
	
	# Подключаемся к сигналам врагов
	call_deferred("connect_to_enemies")
	
	# Обновляем UI
	kills_updated.emit(current_kills, required_kills)
	time_updated.emit(time_left)
	
	print("Уровень начат! Убейте ", required_kills, " врагов за ", level_time, " секунд")

func _process(delta):
	if not level_active:
		return
	
	# Обновляем таймер
	time_left -= delta
	time_updated.emit(time_left)
	
	# Проверяем окончание времени
	if time_left <= 0:
		time_left = 0
		complete_level_by_time()

func connect_to_enemies():
	# Подключаемся ко всем существующим врагам
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		var health_component = enemy.get_node_or_null("HealthComponent")
		if health_component and not health_component.died.is_connected(_on_enemy_killed):
			health_component.died.connect(_on_enemy_killed)
	
	print("Подключились к ", enemies.size(), " врагам")

func _on_enemy_killed():
	if not level_active:
		return
	
	current_kills += 1
	print("Враг убит! Убийств: ", current_kills, "/", required_kills)
	
	# Обновляем UI
	kills_updated.emit(current_kills, required_kills)
	
	# Проверяем условие победы
	if current_kills >= required_kills:
		complete_level_by_kills()

func complete_level_by_kills():
	print("Уровень пройден! Убито достаточно врагов!")
	complete_level()

func complete_level_by_time():
	print("Время вышло! Переход на следующий уровень...")
	complete_level()

func complete_level():
	level_active = false
	level_completed.emit()
	
	# Переходим на следующий уровень через небольшую задержку
	await get_tree().create_timer(2.0).timeout
	go_to_next_level()

func go_to_next_level():
	if next_level_scene:
		get_tree().change_scene_to_packed(next_level_scene)
		print("Переход на следующий уровень")
	else:
		print("Следующий уровень не настроен, перезапускаем текущий")
		get_tree().reload_current_scene()

func format_time(seconds: float) -> String:
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs]

# Функции для настройки уровня
func set_level_parameters(kills: int, time: float, next_scene: PackedScene = null):
	required_kills = kills
	level_time = time
	next_level_scene = next_scene 