extends Node
class_name GameManager

signal kills_updated(current_kills: int, required_kills: int)
signal time_updated(time_left: float)
signal level_completed()

@export var required_kills: int = 10  # Требуемое количество убийств
@export var level_time: float = 120.0  # Время уровня в секундах (2 минуты)
@export var next_level_scene: PackedScene  # Следующий уровень
@export var level_music: AudioStream
var music_player: AudioStreamPlayer = null

@export var ambient_sound: AudioStream
var ambient_player: AudioStreamPlayer = null

var current_kills: int = 0
var time_left: float = 0.0
var level_active: bool = true

enum LevelMode { TIMER, KILLS, JACKETS }
@export var level_mode: LevelMode = LevelMode.TIMER
@export var required_jackets: int = 5
var jacket_count: int = 0
signal jackets_updated(current_jackets: int, required_jackets: int)

const LevelUI_SCENE = preload("res://common/ui/level_ui.tscn")

func _ready():
	add_to_group("game_manager")
	# Удаляем старый LevelUI если он есть
	if InteractionUi.has_node("LevelUI"):
		InteractionUi.get_node("LevelUI").call_deferred("free")
		await get_tree().process_frame
	# Создаём новый LevelUI и добавляем к InteractionUi
	if not InteractionUi.has_node("LevelUI"):
		var level_ui = LevelUI_SCENE.instantiate()
		InteractionUi.add_child(level_ui)
		level_ui.name = "LevelUI"
	# Воспроизводим музыку уровня
	if level_music:
		music_player = AudioStreamPlayer.new()
		music_player.stream = level_music
		music_player.autoplay = false
		var bus_name = "Master"
		for i in range(AudioServer.get_bus_count()):
			if AudioServer.get_bus_name(i) == "Music":
				bus_name = "Music"
				break
		music_player.bus = bus_name
		music_player.name = "LevelMusicPlayer"
		music_player.volume_db = 0.0
		music_player.loop = true
		InteractionUi.add_child(music_player)
		music_player.play()
	# Воспроизводим ambient звук
	# Принудительно обновляем UI при старте уровня
	kills_updated.emit(current_kills, required_kills)
	time_updated.emit(time_left)
	jackets_updated.emit(jacket_count, required_jackets)
	# Инициализируем таймер
	time_left = level_time
	# Подключаемся к сигналам врагов с задержкой
	call_deferred("connect_to_enemies")
	# Запускаем таймер с задержкой для UI
	call_deferred("start_level")
	print("Уровень начат! Убейте ", required_kills, " врагов за ", level_time, " секунд")

func _process(delta):
	if not level_active:
		return
	
	if level_mode == LevelMode.TIMER:
		time_left -= delta
		time_updated.emit(time_left)
		if time_left <= 0:
			time_left = 0
			complete_level_by_time()
	elif level_mode == LevelMode.KILLS:
		pass # таймер не работает
	elif level_mode == LevelMode.JACKETS:
		time_left -= delta
		time_updated.emit(time_left)
		if time_left <= 0:
			restart_level()

func start_level():
	level_active = true
	current_kills = 0
	time_left = level_time
	
	# Обновляем UI
	kills_updated.emit(current_kills, required_kills)
	time_updated.emit(time_left)
	jackets_updated.emit(jacket_count, required_jackets)

func connect_to_enemies():
	# Подключаемся ко всем существующим врагам
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		var health_component = enemy.get_node_or_null("HealthComponent")
		if health_component and not health_component.died.is_connected(_on_enemy_killed):
			health_component.died.connect(_on_enemy_killed)

func _on_enemy_killed():
	if not level_active:
		return
	
	if level_mode == LevelMode.KILLS:
		current_kills += 1
		print("Враг убит! Убийств: ", current_kills, "/", required_kills)
		kills_updated.emit(current_kills, required_kills)
		if current_kills >= required_kills:
			complete_level_by_kills()

func complete_level_by_kills():
	print("Уровень пройден! Убито достаточно врагов!")
	complete_level()

func complete_level_by_time():
	print("Время вышло! Переход на следующий уровень...")
	complete_level()

func complete_level_by_jackets():
	print("Уровень пройден! Собрано достаточно курток!")
	complete_level()

func restart_level():
	print("Время вышло! Не успели собрать куртки. Перезапуск уровня...")
	get_tree().reload_current_scene()

func complete_level():
	level_active = false
	level_completed.emit()
	
	print("Уровень завершен! Переход к следующей сцене через SceneManager...")
	
	# Используем SceneManager для перехода к следующей сцене
	await get_tree().create_timer(2.0).timeout
	SceneManager.complete_course()

func go_to_next_level():
	# Устаревшая функция, теперь используем SceneManager
	print("Используйте SceneManager.complete_course() вместо go_to_next_level()")
	SceneManager.complete_course()

func format_time(seconds: float) -> String:
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs] 

func add_jacket():
	if not level_active:
		return
	if level_mode == LevelMode.JACKETS:
		jacket_count += 1
		jackets_updated.emit(jacket_count, required_jackets)
		if jacket_count >= required_jackets:
			complete_level_by_jackets() 
