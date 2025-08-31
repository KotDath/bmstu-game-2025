extends CharacterBody3D
class_name EnemyProjectile

@export var speed: float = 15.0
@export var damage: float = 20.0
@export var lifetime: float = 5.0  # Время жизни снаряда

var direction: Vector3 = Vector3.FORWARD
var shooter: Node = null
var time_alive: float = 0.0

func _ready():
	# Добавляем в группу для идентификации
	add_to_group("enemy_projectiles")

func _physics_process(delta):
	# Двигаемся в заданном направлении
	velocity = direction * speed
	move_and_slide()
	
	# Увеличиваем время жизни
	time_alive += delta
	
	# Уничтожаем снаряд, если время жизни истекло
	if time_alive >= lifetime:
		queue_free()
	
	# Проверяем столкновения
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider and collider != shooter:
			hit_target(collider)
			break

func launch(new_direction: Vector3, new_speed: float, new_shooter: Node):
	direction = new_direction.normalized()
	speed = new_speed
	shooter = new_shooter

func set_damage(new_damage: float):
	damage = new_damage

func hit_target(target: Node):
	print("Снаряд врага попал в: ", target.name)
	
	# Проверяем, это игрок
	if target.is_in_group("player"):
		var target_health = target.get_node_or_null("HealthComponent")
		if target_health and target_health.has_method("damage"):
			target_health.damage(damage)
			print("Снаряд врага нанёс ", damage, " урона игроку!")
	
	# Уничтожаем снаряд после попадания
	queue_free() 