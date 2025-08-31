extends Node
class_name LevelInitializer

@export var required_kills: int = 10
@export var level_time: float = 120.0
@export var next_level_scene: PackedScene

func _ready():
	# Настраиваем параметры уровня
	if GameManagerAutoload:
		GameManagerAutoload.set_level_parameters(required_kills, level_time, next_level_scene)
		# Запускаем уровень с небольшой задержкой, чтобы все враги успели загрузиться
		await get_tree().process_frame
		GameManagerAutoload.start_level()
	else:
		print("ОШИБКА: GameManagerAutoload не найден!") 