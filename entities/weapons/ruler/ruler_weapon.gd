extends Node3D
class_name RulerWeapon

@export var melee_damage: float = 40.0  # Урон от удара
@export var melee_range: float = 2.5    # Дальность атаки
@export var attack_angle: float = 45.0  # Угол атаки в градусах
@export var knockback_strength: float = 60.0 # Сила отбрасывания (скорость)
@export var knockback_time: float = 0.25     # Длительность отбрасывания
@export var use_projectile_sweep: bool = true # Режим: невидимый проджектайл вместо трассировки
@export var sweep_scene: PackedScene = preload("res://entities/projectiles/melee_sweep.tscn")

@onready var ruler_mesh: Node3D = $Ruler
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var original_position: Vector3
var original_rotation: Vector3
var is_attacking: bool = false

func _ready():
	# Сохраняем исходные позицию и поворот
	original_position = ruler_mesh.position
	original_rotation = ruler_mesh.rotation_degrees
	
	# Создаем анимацию атаки
	create_attack_animation()

func create_attack_animation():
	# Создаем AnimationPlayer если его нет
	if not animation_player:
		animation_player = AnimationPlayer.new()
		add_child(animation_player)
	
	# Создаем библиотеку анимаций
	var animation_library = AnimationLibrary.new()
	
	# Создаем анимацию атаки
	var attack_animation = Animation.new()
	attack_animation.length = 0.6  # Длительность анимации
	
	# Трек для позиции
	var position_track = attack_animation.add_track(Animation.TYPE_POSITION_3D)
	attack_animation.track_set_path(position_track, "Ruler")
	
	# Ключевые кадры позиции
	attack_animation.track_insert_key(position_track, 0.0, original_position)
	attack_animation.track_insert_key(position_track, 0.2, original_position + Vector3(0.3, 0.2, -0.5))
	attack_animation.track_insert_key(position_track, 0.6, original_position)
	
	# Трек для поворота
	var rotation_track = attack_animation.add_track(Animation.TYPE_ROTATION_3D)
	attack_animation.track_set_path(rotation_track, "Ruler")
	
	# Ключевые кадры поворота (в радианах)
	attack_animation.track_insert_key(rotation_track, 0.0, Vector3(deg_to_rad(original_rotation.x), deg_to_rad(original_rotation.y), deg_to_rad(original_rotation.z)))
	attack_animation.track_insert_key(rotation_track, 0.2, Vector3(deg_to_rad(original_rotation.x - 30), deg_to_rad(original_rotation.y + 45), deg_to_rad(original_rotation.z + 90)))
	attack_animation.track_insert_key(rotation_track, 0.6, Vector3(deg_to_rad(original_rotation.x), deg_to_rad(original_rotation.y), deg_to_rad(original_rotation.z)))
	
	# Добавляем анимацию в библиотеку
	animation_library.add_animation("attack", attack_animation)
	animation_player.add_animation_library("default", animation_library)
	
	# Подключаем сигнал окончания анимации
	animation_player.animation_finished.connect(_on_attack_animation_finished)

func perform_attack():
	if is_attacking:
		return
	
	is_attacking = true
	print("Атака линейкой!")
	
	# Воспроизводим звук атаки ближнего боя
	AudioManager.play_melee_attack_sound(global_position)
	
	# Запускаем анимацию
	animation_player.play("default/attack")
	
	# Проверяем попадание в середине анимации
	await get_tree().create_timer(0.2).timeout
	if use_projectile_sweep and sweep_scene:
		spawn_sweep_projectile()
	else:
		check_melee_hit()

func check_melee_hit():
	# Получаем камеру игрока
	var player = get_player()
	if not player:
		return
	
	var camera = player.get_camera()
	if not camera:
		return
	
	# Направление взгляда
	var start_pos = global_position
	var direction = -camera.global_transform.basis.z
	var end_pos = start_pos + direction * melee_range
	
	# Делаем raycast для поиска целей
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(start_pos, end_pos)
	query.exclude = [player]
	
	var result = space_state.intersect_ray(query)
	
	if result and result.collider:
		var target = result.collider
		
		# Проверяем угол атаки
		var to_target = (result.position - start_pos).normalized()
		var angle_to_target = rad_to_deg(direction.angle_to(to_target))
		
		if angle_to_target <= attack_angle * 0.5:
			# Проверяем, есть ли у цели HealthComponent
			var health_component = target.get_node_or_null("HealthComponent")
			if not health_component and target.get_parent():
				health_component = target.get_parent().get_node_or_null("HealthComponent")
			
			if health_component and health_component.has_method("damage"):
				health_component.damage(melee_damage)
				print("Линейка нанесла урон: ", melee_damage, " цели: ", target.name)

				# Нокбэк: пытаемся применить к FollowComponent цели
				var enemy_root: Node = target
				if enemy_root.get_parent():
					# чаще HealthComponent на корне врага, поднимаемся
					enemy_root = enemy_root.get_parent()
				var follow = enemy_root.get_node_or_null("FollowComponent")
				if follow and follow.has_method("apply_knockback"):
					if player:
						var dir = (enemy_root.global_position - player.global_position)
						dir.y = 0
						follow.apply_knockback(dir, knockback_strength, knockback_time)

				# Создаем эффект удара
				create_hit_effect(result.position)
			else:
				print("Промах - нет HealthComponent у цели: ", target.name)
		else:
			print("Промах - цель вне угла атаки")
	else:
		print("Промах - нет цели в радиусе атаки")

func create_hit_effect(hit_position: Vector3):
	# Создаем простой визуальный эффект попадания
	var effect = Node3D.new()
	get_tree().current_scene.add_child(effect)
	effect.global_position = hit_position
	
	# Создаем желтую вспышку
	var flash = MeshInstance3D.new()
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = 0.3
	
	var flash_material = StandardMaterial3D.new()
	flash_material.albedo_color = Color.YELLOW
	flash_material.emission_enabled = true
	flash_material.emission = Color(1.0, 1.0, 0.2, 1.0)
	flash_material.emission_energy_multiplier = 2.0
	flash_material.flags_unshaded = true
	
	sphere_mesh.surface_set_material(0, flash_material)
	flash.mesh = sphere_mesh
	effect.add_child(flash)
	
	# Анимация исчезновения
	var tween = effect.create_tween()
	tween.tween_property(flash_material, "albedo_color:a", 0.0, 0.3)
	tween.tween_property(flash_material, "emission:a", 0.0, 0.3)
	tween.tween_callback(effect.queue_free).set_delay(0.3)

func spawn_sweep_projectile():
	var player = get_player()
	if not player:
		return
	var projectile = sweep_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position
	var dir = -player.get_camera().global_transform.basis.z
	# Чуть приподнимем sweep на уровень груди врага
	projectile.global_position.y = player.global_position.y + 1.2
	# Смещаем немного вперёд от игрока, чтобы увеличить эффективную дальность
	projectile.global_position += dir * 0.2
	if projectile.has_method("launch"):
		projectile.damage = melee_damage
		projectile.knockback_strength = knockback_strength
		projectile.knockback_time = knockback_time
		projectile.launch(dir, 80.0, player)

func _on_attack_animation_finished(animation_name: String):
	if animation_name == "default/attack":
		is_attacking = false
		print("Атака завершена")

func get_player():
	# Ищем игрока в группе
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0]
	return null 
