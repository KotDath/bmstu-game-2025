extends Node3D


@export var drop_items: Array[DropItemResource] = []
@export var pickup_sound: AudioStream

# Импортируем DropItemResource для корректной работы экспорта
const DropItemResource = preload("res://entities/pickup/backpack/drop_item_resource.gd")

func get_random_scene():
	var total = 0.0
	for item in drop_items:
		total += item.chance
	var r = randf() * total
	var acc = 0.0
	for item in drop_items:
		acc += item.chance
		if r <= acc:
			return item.scene
	return drop_items[0].scene if drop_items.size() > 0 else null

func _ready():
	$PickableComponent.interacted.connect(_on_interacted)

func _on_interacted(picker: Node):
	# Воспроизводим звук подбора предмета
	if pickup_sound:
		AudioManager.play_stream_global(pickup_sound)
	else:
		AudioManager.play_pickup_item_sound(global_position)
	
	# Проверяем, что анимация смерти ещё не запущена
	if not has_node("MobDeathAnimation"):
		# Создаём компонент анимации смерти
		var death_animation = preload("res://common/simple_animations/mob_death_animation.tscn").instantiate()
		add_child(death_animation)
		
		# Устанавливаем callback для вывода фразы в конце анимации
		death_animation.set_death_callback(Callable(self, "_on_death_finished"))

func _on_death_finished():
	# Эта функция вызывается в конце анимации смерти
	var scene = get_random_scene()
	if scene:
		var instance = scene.instantiate()
		get_tree().current_scene.add_child(instance)
		instance.global_transform.origin = self.global_transform.origin
