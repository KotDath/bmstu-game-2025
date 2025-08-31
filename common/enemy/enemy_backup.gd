extends CharacterBody3D

@export var damage: float = 10.0 # урон, наносимый игроку
@export var attack_cooldown: float = 1.0 # кулдаун между атаками
@export var book_meshes: Array[PackedScene] = []

@onready var health_component = $HealthComponent
@onready var follow_component = $FollowComponent
var health_ui_instance
var last_attack_time: float = 0.0

func _ready():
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

func _on_attack_player():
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
