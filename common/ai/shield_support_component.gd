extends AttackComponent
class_name ShieldSupportComponent

@export var shield_radius: float = 10.0  # Радиус действия щита
@export var shield_duration: float = 5.0  # Длительность щита в секундах
@export var ally_group: String = "enemies"  # Группа союзников

func perform_attack():
	print("Щитовик активирует щиты для союзников!")
	
	# Ищем всех союзников в радиусе
	var allies = get_tree().get_nodes_in_group(ally_group)
	var shielded_count = 0
	var shield_position = get_enemy_position()
	
	for ally in allies:
			
		var distance = shield_position.distance_to(ally.global_position)
		if distance <= shield_radius:
			apply_shield_to_ally(ally)
			shielded_count += 1
	
	print("Щитовик наложил щиты на ", shielded_count, " союзников")
	create_shield_effect()

func apply_shield_to_ally(ally: Node):
	# Проверяем, есть ли у союзника HealthComponent
	var health_component = ally.get_node_or_null("HealthComponent")
	if not health_component:
		return
	
	# Активируем щит
	if health_component.has_method("activate_shield"):
		health_component.activate_shield(shield_duration)
		print("Щит наложен на ", ally.name, " на ", shield_duration, " секунд")
	else:
		# Если метода нет, добавляем временную защиту
		add_temporary_shield(ally, health_component)

func add_temporary_shield(ally: Node, health_component: Node):
	# Создаём временный щит через метаданные
	ally.set_meta("shield_active", true)
	ally.set_meta("shield_end_time", Time.get_unix_time_from_system() + shield_duration)
	
	print("Временный щит активирован для ", ally.name)
	
	# Создаём визуальный эффект щита
	var shield_scene = preload("res://common/visual/shield_visual.tscn")
	var shield_visual = shield_scene.instantiate()
	ally.add_child(shield_visual)
	shield_visual.activate()
	ally.set_meta("shield_visual", shield_visual)
	
	# Создаём таймер для автоматического снятия щита
	var shield_timer = Timer.new()
	shield_timer.wait_time = shield_duration
	shield_timer.one_shot = true
	ally.add_child(shield_timer)
	
	shield_timer.timeout.connect(func(): remove_temporary_shield(ally, shield_timer))
	shield_timer.start()

func remove_temporary_shield(ally: Node, timer: Timer):
	if is_instance_valid(ally):
		ally.remove_meta("shield_active")
		ally.remove_meta("shield_end_time")
		
		# Убираем визуальный эффект
		if ally.has_meta("shield_visual"):
			var shield_visual = ally.get_meta("shield_visual")
			if is_instance_valid(shield_visual):
				shield_visual.deactivate()
				shield_visual.queue_free()
			ally.remove_meta("shield_visual")
		
		print("Щит снят с ", ally.name)
	
	if is_instance_valid(timer):
		timer.queue_free()

func create_shield_effect():
	# Простой визуальный эффект активации щитов
	create_simple_effect()

func create_simple_effect():
	# Создаём простой эффект - светящуюся сферу вокруг щитовика
	var effect = Node3D.new()
	get_tree().current_scene.add_child(effect)
	effect.global_position = get_enemy_position()
	
	# Создаём сферу для эффекта
	var sphere = MeshInstance3D.new()
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = 2.0
	
	var sphere_material = StandardMaterial3D.new()
	sphere_material.albedo_color = Color(0.5, 0.2, 0.8, 0.6)  # Фиолетовый
	sphere_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sphere_material.flags_transparent = true
	
	sphere_mesh.surface_set_material(0, sphere_material)
	sphere.mesh = sphere_mesh
	effect.add_child(sphere)
	
	# Мгновенное исчезновение через shield_duration
	var timer = Timer.new()
	effect.add_child(timer)
	timer.wait_time = shield_duration
	timer.one_shot = true
	timer.timeout.connect(effect.queue_free)
	timer.start()
	
	print("Простой эффект активации щитов создан!") 
