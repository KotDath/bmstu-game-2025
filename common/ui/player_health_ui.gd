extends Control
class_name PlayerHealthUI

@onready var health_bar: ProgressBar = $HealthBar
@onready var health_label: Label = $HealthLabel
@onready var dash_bar: ProgressBar = $DashBar

var max_health: float = 100.0
var current_health: float = 100.0
var player: Player = null

func _ready():
	print("PlayerHealthUI готов")
	# Подключаемся к сигналу готовности игрока
	if InteractionUi:
		InteractionUi.player_ready.connect(_on_player_ready)
		print("Подключились к сигналу player_ready")
	else:
		print("ОШИБКА: InteractionUi не найден!")

func _on_player_ready(new_player: Node):
	print("PlayerHealthUI: Получен сигнал о готовности игрока")
	player = new_player as Player
	connect_to_player()
	set_process(true)

func connect_to_player():
	if not player:
		print("ОШИБКА: Игрок не установлен!")
		return
	
	print("Подключаемся к игроку: ", player.name)
	var health_component = player.get_node_or_null("HealthComponent")
	if health_component:
		print("HealthComponent найден")
		
		# Отключаем старые соединения, если они есть
		if health_component.health_changed.is_connected(_on_health_changed):
			health_component.health_changed.disconnect(_on_health_changed)
		
		# Подключаем сигнал
		health_component.health_changed.connect(_on_health_changed)
		
		# Устанавливаем начальные значения
		max_health = health_component.max_health
		current_health = health_component.current_health
		print("Начальное здоровье: ", current_health, "/", max_health)
		
		# Принудительно обновляем UI
		update_display()
		
		# Добавляем дополнительное обновление через небольшую задержку
		await get_tree().create_timer(0.1).timeout
		force_update_from_component(health_component)
	else:
		print("ОШИБКА: HealthComponent не найден у игрока!")

func force_update_from_component(health_component: HealthComponent):
	print("Принудительное обновление UI из компонента")
	max_health = health_component.max_health
	current_health = health_component.current_health
	print("Принудительное обновление: ", current_health, "/", max_health)
	update_display()

func _on_health_changed(new_current: float, new_max: float):
	print("UI: Здоровье изменилось: ", new_current, "/", new_max)
	current_health = new_current
	max_health = new_max
	update_display()

func update_display():
	print("Обновляем UI: ", current_health, "/", max_health)
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
		print("ProgressBar обновлён: ", health_bar.value, "/", health_bar.max_value)
	else:
		print("ОШИБКА: health_bar не найден!")
	
	if health_label:
		health_label.text = "HP: %d/%d" % [current_health, max_health]
		print("Label обновлён: ", health_label.text)
	else:
		print("ОШИБКА: health_label не найден!") 

func _process(_delta: float) -> void:
	if player:
		var cooldown = player.dash_cooldown
		var timer = player.dash_cooldown_timer
		var ready = 1.0 - clamp(timer / max(cooldown, 0.0001), 0.0, 1.0)
		if dash_bar:
			dash_bar.value = ready
