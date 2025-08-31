extends Node3D
class_name AttackComponent

@export var attack_cooldown: float = 2.0
@export var attack_range: float = 3.0

var last_attack_time: float = 0.0
var target: Node3D = null

signal attack_triggered(target: Node)

func _ready():
	# Ищем игрока как цель по умолчанию
	target = get_tree().get_first_node_in_group("player")

func can_attack() -> bool:
	if not target:
		print('target not set')
		return false
	
	var current_time = Time.get_unix_time_from_system()
	if current_time - last_attack_time < attack_cooldown:
		return false
	
	# Используем позицию родителя (врага), а не свою позицию
	var enemy_position = get_parent().global_position
	var distance = enemy_position.distance_to(target.global_position)
	return distance <= attack_range

func try_attack() -> bool:
	if can_attack():
		perform_attack()
		last_attack_time = Time.get_unix_time_from_system()
		attack_triggered.emit(target)
		return true
	return false

# Виртуальная функция для переопределения в наследниках
func perform_attack():
	pass

func set_target(new_target: Node):
	target = new_target

# Вспомогательный метод для получения позиции врага
func get_enemy_position() -> Vector3:
	return get_parent().global_position 
