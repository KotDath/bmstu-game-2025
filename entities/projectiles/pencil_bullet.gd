extends Area3D

@export var speed: float = 20.0
@export var damage: float = 25.0
@export var lifetime: float = 10.0

var shooter: Node  # Кто выстрелил (чтобы не попадать в себя)
var direction: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO

func _ready():
	# Устанавливаем таймер жизни
	$Timer.wait_time = lifetime
	$Timer.start()
	
	# Подключаемся к сигналам коллизии
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func launch(launch_direction: Vector3, launch_speed: float = speed, source: Node = null):
	shooter = source
	direction = launch_direction.normalized()
	velocity = direction * launch_speed
	
	# Поворачиваем снаряд по направлению полёта
	look_at(global_position + direction, Vector3.UP)

func _process(delta):
	# Движение по прямой без физики
	if velocity.length() > 0:
		global_position += velocity * delta

func _on_body_entered(body):
	handle_collision(body)

func _on_area_entered(area):
	handle_collision(area)

func handle_collision(target):
	# Проверяем, что это не тот, кто стрелял
	if target == shooter:
		return
	
	print("Снаряд столкнулся с: ", target.name, " (тип: ", target.get_class(), ")")
	
	# Ищем HealthComponent в объекте или его родителе
	var health_component = target.get_node_or_null("HealthComponent")
	if not health_component and target.get_parent():
		health_component = target.get_parent().get_node_or_null("HealthComponent")
	
	if health_component and health_component.has_method("damage"):
		health_component.damage(damage)
		print("Нанесён урон: ", damage, " здоровье: ", health_component.current_health)
	else:
		print("HealthComponent не найден у ", target.name)
	
	# Уничтожаем снаряд при попадании
	queue_free()

func _on_timer_timeout():
	# Уничтожаем снаряд через время жизни
	queue_free() 
