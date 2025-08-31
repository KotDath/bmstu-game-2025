extends Node3D
class_name Coffee

@export var speed_multiplier: float = 2.0
@export var firerate_multiplier: float = 2.0
@export var duration: float = 10.0
@export var pickup_sound: AudioStream

func _ready():
	$PickableComponent.interacted.connect(_on_interacted)
	$PickableComponent.body_entered.connect(_on_body_entered)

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

	# Применяем бафф
	apply_coffee_buff()

	# Визуальный эффект (по желанию можно добавить)
	# create_coffee_effect()

	# Удаляем кофе
	queue_free()

func apply_coffee_buff():
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		print("Игрок не найден для применения эффекта кофе!")
		return
	if player.has_method("set_is_buffed"):
		player.set_is_buffed(true, duration)
	print("Кофе: скорость и скорострельность увеличены на ", duration, " сек!")
