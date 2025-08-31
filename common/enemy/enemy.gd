extends CharacterBody3D

@export var damage: float = 10.0 # урон, наносимый игроку (deprecated - используйте AttackComponent)
@export var attack_cooldown: float = 1.0 # кулдаун между атаками (deprecated - используйте AttackComponent)
@export var book_meshes: Array[PackedScene] = []

# Система дропа предметов
@export_group("Drop System")
@export var backpack_drop_chance: float = 0.01  # Шанс выпадения рюкзака (1%)
@export var healkit_drop_chance: float = 0.10   # Шанс выпадения аптечки (10%)
@export var coffee_drop_chance: float = 0.05 # 5% шанс выпадения кофе

@onready var health_component = $HealthComponent
@onready var follow_component = $FollowComponent
@onready var attack_component = get_attack_component() # Поддержка разных типов атак
var health_ui_instance
var last_attack_time: float = 0.0

func _ready():
	# Добавляем врага в группу для работы щитовика и GameManager
	add_to_group("enemies")
	
	if book_meshes.size() > 0:
		# Выбираем случайный меш из списка
		var random_index = randi() % book_meshes.size()
		var enemy_mesh = book_meshes[random_index].instantiate()
		$PivotPoint.add_child(enemy_mesh)
		print("Выбрана книга #", random_index + 1, " из ", book_meshes.size())
	else:
		print("Предупреждение: список book_meshes пуст!") 
	var health_ui_scene = preload("res://common/ui/enemy_health_ui.tscn")
	health_ui_instance = health_ui_scene.instantiate()
	InteractionUi.add_child(health_ui_instance) # InteractionUI — singleton CanvasLayer
	health_ui_instance.target = self # если нужно знать позицию врага
	health_component.health_changed.connect(health_ui_instance.set_health)
	# Можно добавить удаление UI при смерти врага:
	health_component.died.connect(_on_enemy_died)
	
	# Подключаем сигнал атаки от FollowComponent
	if follow_component:
		follow_component.attack_player.connect(_on_attack_player)

func get_attack_component() -> AttackComponent:
	# Ищем любой AttackComponent среди дочерних узлов
	for child in get_children():
		if child is AttackComponent:
			return child
	return null

func _on_attack_player():
	# Используем новую систему атак, если доступна
	if attack_component:
		attack_component.try_attack()
		return
	
	# Fallback на старую систему атак
	var current_time = Time.get_unix_time_from_system()
	
	# Проверяем кулдаун
	if current_time - last_attack_time < attack_cooldown:
		return
	
	last_attack_time = current_time
	
	# Ищем игрока и его HealthComponent
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var player_health = player.get_node_or_null("HealthComponent")
		if player_health and player_health.has_method("damage"):
			player_health.damage(damage)
			print("Враг атакует игрока! Урон: ", damage)

func _on_enemy_died():
	print("Враг умер: ", self.name)
	
	# Воспроизводим звук смерти врага
	AudioManager.play_enemy_death_sound(global_position)
	
	# Сообщаем GameManager об убийстве
	
	# Проверяем шанс выпадения предметов
	try_drop_items()
	
	# Удаляем UI здоровья
	if health_ui_instance:
		health_ui_instance.queue_free()
	
	# Создаём и добавляем анимацию смерти
	var death_animation_scene = preload("res://common/simple_animations/mob_death_animation.tscn")
	var death_animation = death_animation_scene.instantiate()
	add_child(death_animation)
	
	# Устанавливаем callback для уничтожения врага после анимации
	death_animation.set_death_callback(Callable(self, "_destroy_enemy"))

func _destroy_enemy():
	print("Уничтожаем врага: ", self.name)
	queue_free()

func try_drop_items():
	# Проверяем выпадение рюкзака (1%)
	var backpack_roll = randf()
	if backpack_roll <= backpack_drop_chance:
		spawn_backpack()
		print("Рюкзак выпал! Шанс: ", backpack_drop_chance, ", выпало: ", backpack_roll)
		return  # Если выпал рюкзак, больше ничего не дропаем
	# Проверяем выпадение кофе (5%)
	var coffee_roll = randf()
	if coffee_roll <= coffee_drop_chance:
		spawn_coffee()
		print("Кофе выпал! Шанс: ", coffee_drop_chance, ", выпало: ", coffee_roll)
		return
	# Проверяем выпадение аптечки (10%)
	var healkit_roll = randf()
	if healkit_roll <= healkit_drop_chance:
		spawn_healkit()
		print("Аптечка выпала! Шанс: ", healkit_drop_chance, ", выпало: ", healkit_roll)
		return
	print("Ничего не выпало. Рюкзак: ", backpack_roll, "/", backpack_drop_chance, ", Кофе: ", coffee_roll, "/", coffee_drop_chance, ", Аптечка: ", healkit_roll, "/", healkit_drop_chance)

func spawn_coffee():
	# Загружаем сцену кофе
	var coffee_scene = preload("res://entities/pickup/coffee/coffee.tscn")
	var coffee = coffee_scene.instantiate()
	# Добавляем кофе в сцену
	get_tree().current_scene.add_child(coffee)
	# Позиционируем кофе в позиции врага
	coffee.global_position = global_position
	print("Кофе создан в позиции: ", coffee.global_position)

# Старые функции для совместимости
func try_drop_backpack():
	# Генерируем случайное число от 0 до 1
	var random_chance = randf()
	
	print("Шанс выпадения рюкзака: ", backpack_drop_chance, ", выпало: ", random_chance)
	
	# Проверяем, выпадает ли рюкзак
	if random_chance <= backpack_drop_chance:
		spawn_backpack()
		print("Рюкзак выпал!")
	else:
		print("Рюкзак не выпал")

func spawn_backpack():
	# Загружаем сцену рюкзака
	var backpack_scene = preload("res://entities/pickup/backpack/backpack.tscn")
	var backpack = backpack_scene.instantiate()
	
	# Добавляем рюкзак в сцену
	get_tree().current_scene.add_child(backpack)
	
	# Позиционируем рюкзак в позиции врага
	backpack.global_position = global_position
	
	print("Рюкзак создан в позиции: ", backpack.global_position)

func spawn_healkit():
	# Загружаем сцену аптечки
	var healkit_scene = preload("res://entities/pickup/healkit/healkit.tscn")
	var healkit = healkit_scene.instantiate()
	# Добавляем аптечку в сцену
	get_tree().current_scene.add_child(healkit)
	# Позиционируем аптечку в позиции врага
	healkit.global_position = global_position
	print("Аптечка создана в позиции: ", healkit.global_position)
