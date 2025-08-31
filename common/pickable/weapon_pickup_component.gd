extends PickableComponent
class_name WeaponPickupComponent

@export var weapon_scene: PackedScene  # Сцена оружия для спавна в руке
@export var weapon_parameters: WeaponParameters  # Параметры оружия
@export var pickup_sound: AudioStream

signal weapon_picked_up(weapon_scene: PackedScene, weapon_params: WeaponParameters)

func _ready():
	super._ready()
	interaction_text = "Подобрать оружие [F]"
	
	# Автоматически подключаемся к игроку
	call_deferred("connect_to_player")

func connect_to_player():
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("_on_weapon_picked_up"):
		if not weapon_picked_up.is_connected(player._on_weapon_picked_up):
			weapon_picked_up.connect(player._on_weapon_picked_up)
			print("Weapon pickup подключен к игроку: ", get_parent().name)

func interact(picker: Node):
	super.interact(picker)
	
	# Проверяем, что это игрок
	if picker.is_in_group("player"):
		# Воспроизводим звук подбора оружия
		if pickup_sound:
			AudioManager.play_stream_global(pickup_sound)
		else:
			AudioManager.play_pickup_weapon_sound(global_position)
		
		# Отправляем сигнал о подборе оружия
		weapon_picked_up.emit(weapon_scene, weapon_parameters)
		
		# Уничтожаем pickup после подбора
		get_parent().queue_free() 
