extends Node3D
class_name Healkit

@export var heal_amount: float = 50.0  # Количество восстанавливаемого здоровья
@export var pickup_sound: AudioStream

func _ready():
	$PickableComponent.interacted.connect(_on_interacted)
	# Автоматически активируем при входе игрока
	$PickableComponent.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		_on_interacted(body)

func _on_interacted(picker: Node):
	# Проверяем, что это игрок
	if not picker.is_in_group("player"):
		return

	# Получаем HealthComponent игрока
	var player_health = picker.get_node_or_null("HealthComponent")
	if not player_health or not player_health.has_method("heal"):
		print("ОШИБКА: У игрока нет HealthComponent!")
		return

	# Проверяем, нужно ли лечение
	if player_health.current_health >= player_health.max_health:
		print("Здоровье игрока уже максимальное! Аптечка не нужна.")
		return

	# Лечим игрока
	var actual_heal = min(heal_amount, player_health.max_health - player_health.current_health)
	player_health.heal(heal_amount)
	print("Игрок подобрал аптечку! Восстановлено ", actual_heal, " HP (", player_health.current_health, "/", player_health.max_health, ")")

	# Воспроизводим звук подбора предмета
	if pickup_sound:
		AudioManager.play_stream_global(pickup_sound)
	else:
		AudioManager.play_pickup_item_sound(global_position)

	# Создаём эффект лечения
	create_heal_effect()

	# Удаляем аптечку
	queue_free()

func create_heal_effect():
	# Создаем визуальный эффект лечения
	var effect = Node3D.new()
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position
	
	# Создаем зеленую светящуюся сферу
	var heal_visual = MeshInstance3D.new()
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = 0.5
	
	var heal_material = StandardMaterial3D.new()
	heal_material.albedo_color = Color.GREEN
	heal_material.emission_enabled = true
	heal_material.emission = Color(0.2, 1.0, 0.2, 1.0)
	heal_material.emission_energy_multiplier = 2.0
	heal_material.flags_unshaded = true
	heal_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	
	sphere_mesh.surface_set_material(0, heal_material)
	heal_visual.mesh = sphere_mesh
	effect.add_child(heal_visual)
	
	# Анимация исчезновения с подъемом вверх
	var tween = effect.create_tween()
	tween.parallel().tween_property(effect, "global_position:y", effect.global_position.y + 2.0, 1.0)
	tween.parallel().tween_property(heal_material, "albedo_color:a", 0.0, 1.0)
	tween.parallel().tween_property(heal_material, "emission:a", 0.0, 1.0)
	tween.tween_callback(effect.queue_free) 
