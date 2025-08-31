extends Node

# Статический экземпляр для глобального доступа
static var instance: AudioManager

# Группы звуков
@export_group("Weapon Sounds")
@export var shot_sounds: Array[AudioStream] = []
@export var melee_attack_sounds: Array[AudioStream] = []

@export_group("Enemy Sounds")
@export var enemy_attack_sounds: Array[AudioStream] = []
@export var enemy_death_sounds: Array[AudioStream] = []

@export_group("Pickup Sounds")
@export var pickup_weapon_sounds: Array[AudioStream] = []
@export var pickup_item_sounds: Array[AudioStream] = []

@export_group("Player Sounds")
@export var player_death_sounds: Array[AudioStream] = []
@export var player_damage_sounds: Array[AudioStream] = []

func _ready():
	instance = self

# Статический метод для глобального доступа
static func play_sound_at_position(sound_group: String, position: Vector3, volume: float = 0.0):
	if not instance:
		print("AudioManager не инициализирован!")
		return
	
	instance._play_sound_at_position(sound_group, position, volume)

static func play_sound_global(sound_group: String, volume: float = 0.0):
	if not instance:
		print("AudioManager не инициализирован!")
		return
	
	instance._play_sound_global(sound_group, volume)

func _play_sound_at_position(sound_group: String, position: Vector3, volume: float = 0.0):
	var sounds = get_sound_array(sound_group)
	if sounds.is_empty():
		print("Звуки для группы '", sound_group, "' не найдены!")
		return
	
	# Выбираем случайный звук
	var sound = sounds[randi() % sounds.size()]
	
	# Создаем 3D аудиоплеер
	var audio_player = AudioStreamPlayer3D.new()
	get_tree().current_scene.add_child(audio_player)
	
	audio_player.stream = sound
	audio_player.global_position = position
	audio_player.volume_db = volume
	audio_player.play()
	
	# Удаляем после воспроизведения
	audio_player.finished.connect(audio_player.queue_free)
	
	print("Воспроизводим звук '", sound_group, "' в позиции: ", position)

func _play_sound_global(sound_group: String, volume: float = 0.0):
	var sounds = get_sound_array(sound_group)
	if sounds.is_empty():
		print("Звуки для группы '", sound_group, "' не найдены!")
		return
	
	# Выбираем случайный звук
	var sound = sounds[randi() % sounds.size()]
	
	# Создаем 2D аудиоплеер для глобальных звуков
	var audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	
	audio_player.stream = sound
	audio_player.volume_db = volume
	audio_player.play()
	
	# Удаляем после воспроизведения
	audio_player.finished.connect(audio_player.queue_free)
	
	print("Воспроизводим глобальный звук '", sound_group, "'")

func get_sound_array(sound_group: String) -> Array[AudioStream]:
	match sound_group:
		"shot":
			return shot_sounds
		"melee_attack":
			return melee_attack_sounds
		"enemy_attack":
			return enemy_attack_sounds
		"enemy_death":
			return enemy_death_sounds
		"pickup_weapon":
			return pickup_weapon_sounds
		"pickup_item":
			return pickup_item_sounds
		"player_death":
			return player_death_sounds
		"player_damage":
			return player_damage_sounds
		_:
			print("Неизвестная группа звуков: ", sound_group)
			return []

# Вспомогательные функции для удобства
static func play_shot_sound(position: Vector3):
	play_sound_at_position("shot", position)

static func play_melee_attack_sound(position: Vector3):
	play_sound_at_position("melee_attack", position)

static func play_enemy_attack_sound(position: Vector3):
	play_sound_at_position("enemy_attack", position)

static func play_enemy_death_sound(position: Vector3):
	play_sound_at_position("enemy_death", position)

static func play_pickup_weapon_sound(position: Vector3):
	play_sound_at_position("pickup_weapon", position)

static func play_pickup_item_sound(position: Vector3):
	play_sound_at_position("pickup_item", position)

static func play_player_death_sound():
	play_sound_global("player_death")

static func play_player_damage_sound():
	play_sound_global("player_damage") 

static func play_stream_global(stream: AudioStream, volume: float = 0.0):
	if not instance or not stream:
		return
	var audio_player = AudioStreamPlayer.new()
	instance.add_child(audio_player)
	audio_player.stream = stream
	audio_player.volume_db = volume
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free)

static func play_stream_at_position(stream: AudioStream, position: Vector3, volume: float = 0.0):
	if not instance or not stream:
		return
	var audio_player = AudioStreamPlayer3D.new()
	instance.get_tree().current_scene.add_child(audio_player)
	audio_player.stream = stream
	audio_player.global_position = position
	audio_player.volume_db = volume
	audio_player.play()
	audio_player.finished.connect(audio_player.queue_free) 
