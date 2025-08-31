extends Node3D
class_name JacketPickupComponent

@export var pickup_sound: AudioStream
@export var mesh_variants: Array[PackedScene] = []

@onready var pivot_point: Node3D = $PivotPoint
@onready var pickable_component: PickableComponent = $PickableComponent

func _ready():
	# Случайный выбор варианта меша/модели
	if mesh_variants.size() > 0 and pivot_point:
		var idx = randi() % mesh_variants.size()
		var mesh_instance = mesh_variants[idx].instantiate()
		pivot_point.add_child(mesh_instance)
	pickable_component.interacted.connect(_on_interacted)
	pickable_component.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		_on_interacted(body)

func _on_interacted(picker: Node):
	if not picker.is_in_group("player"):
		return
	# Воспроизводим звук подбора
	if pickup_sound:
		AudioManager.play_stream_global(pickup_sound)
	else:
		AudioManager.play_pickup_item_sound(global_position)
	# Увеличиваем счётчик курток
	var managers = get_tree().get_nodes_in_group("game_manager")
	if managers.size() > 0 and managers[0].has_method("add_jacket"):
		managers[0].add_jacket()
	# Удаляем pickup
	queue_free() 
