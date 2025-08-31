extends Control
class_name LevelUI

var game_manager: Node = null
@onready var kills_label: Label = $KillsLabel
@onready var time_label: Label = $TimeLabel
@onready var jackets_label: Label = $JacketsLabel
var player_ref: Player = null

func _ready():
	# Скрываем UI изначально
	visible = false
	
	# Подписываемся на сигнал смены сцены
	if SceneManager.has_signal("scene_transition_completed"):
		SceneManager.scene_transition_completed.connect(_on_scene_changed)
	
	# Ищем GameManager в сцене с задержкой
	await get_tree().process_frame
	find_and_connect_game_manager()
 	# Находим игрока для UI
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_ref = players[0]

func _on_scene_changed(_scene_name):
	# После смены сцены пробуем найти GameManager заново
	await get_tree().process_frame
	find_and_connect_game_manager()
 	# Переподключаем игрока
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	player_ref = players[0] if players.size() > 0 else null

func find_and_connect_game_manager():
	var managers = get_tree().get_nodes_in_group("game_manager")
	if managers.size() > 0:
		game_manager = managers[0]
		game_manager.kills_updated.connect(_on_kills_updated)
		game_manager.time_updated.connect(_on_time_updated)
		if game_manager.has_signal("jackets_updated"):
			game_manager.jackets_updated.connect(_on_jackets_updated)
		update_mode()
		visible = true

func update_mode():
	if not game_manager:
		return
	var mode = game_manager.level_mode
	if mode == game_manager.LevelMode.TIMER:
		kills_label.visible = false
		jackets_label.visible = false
		time_label.visible = true
	elif mode == game_manager.LevelMode.KILLS:
		kills_label.visible = true
		jackets_label.visible = false
		time_label.visible = false
	elif mode == game_manager.LevelMode.JACKETS:
		kills_label.visible = false
		jackets_label.visible = true
		time_label.visible = true
	# Принудительно обновляем значения UI
	_on_kills_updated(game_manager.current_kills, game_manager.required_kills)
	_on_time_updated(game_manager.time_left)
	_on_jackets_updated(game_manager.jacket_count, game_manager.required_jackets)

func _on_kills_updated(current, required):
	kills_label.text = "Заботано: %d/%d" % [current, required]

func _on_time_updated(time_left):
	var minutes = int(time_left) / 60
	var secs = int(time_left) % 60
	time_label.text = "Время: %02d:%02d" % [minutes, secs]

func _on_jackets_updated(current, required):
	jackets_label.text = "Куртки: %d/%d" % [current, required]

func _on_level_completed():
	print("UI: Уровень завершен!")
	# Можно добавить анимацию завершения уровня

func format_time(seconds: float) -> String:
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs]

# Функция для принудительного показа/скрытия UI
func set_level_ui_visible(is_visible: bool):
	visible = is_visible 

func _process(_delta: float) -> void:
	pass
