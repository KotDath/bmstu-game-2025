extends AttackComponent
class_name MeleeAttackComponent

@export var damage: float = 25.0

func perform_attack():
	if not target:
		return
	
	# Воспроизводим звук атаки врага
	AudioManager.play_enemy_attack_sound(get_enemy_position())
	
	# Проверяем дистанцию до цели
	var distance = get_enemy_position().distance_to(target.global_position)
	if distance <= attack_range:
		# Наносим урон
		var target_health = target.get_node_or_null("HealthComponent")
		if target_health and target_health.has_method("damage"):
			target_health.damage(damage)
			print("Враг нанёс ", damage, " урона ближней атакой!")
	else:
		print("Цель слишком далеко для ближней атаки")
	
	# Можно добавить анимацию атаки здесь
	create_attack_effect()

func create_attack_effect():
	# Простой визуальный эффект - можно заменить на анимацию
	print("Анимация ближней атаки!") 
