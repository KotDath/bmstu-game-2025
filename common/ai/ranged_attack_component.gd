extends AttackComponent
class_name RangedAttackComponent

@export var projectile_scene: PackedScene  # Сцена снаряда
@export var projectile_speed: float = 15.0  # Скорость снаряда
@export var projectile_damage: float = 20.0  # Урон снаряда

func perform_attack():
	if not target or not projectile_scene:
		return
	
	# Воспроизводим звук атаки врага
	AudioManager.play_enemy_attack_sound(get_enemy_position())
	
	print("Дальняя атака! Снаряд: ", projectile_scene.resource_path)
	
	# Создаём снаряд
	var projectile = projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	
	# Получаем позицию врага
	var start_position = get_enemy_position() + Vector3(0, 1, 0)  # Немного выше врага
	
	# Позиционируем снаряд
	projectile.global_position = start_position
	
	# Вычисляем направление к цели
	var direction = (target.global_position - start_position).normalized()
	
	# Запускаем снаряд
	if projectile.has_method("launch"):
		projectile.launch(direction, projectile_speed, get_parent())
		print("Снаряд запущен методом launch() в направлении: ", direction)
	elif projectile.has_method("set_direction"):
		projectile.set_direction(direction)
		projectile.speed = projectile_speed
		print("Снаряд настроен методом set_direction()")
	else:
		print("ОШИБКА: У снаряда нет методов launch() или set_direction()!")
	
	# Устанавливаем урон снаряда, если возможно
	if projectile.has_method("set_damage"):
		projectile.set_damage(projectile_damage)
		print("Урон снаряда установлен: ", projectile_damage)
	
	print("Враг выстрелил проджектайлом в игрока!") 
