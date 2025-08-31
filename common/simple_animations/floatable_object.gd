extends Node3D
class_name FloatableObject
@export_group("Floating Object")
@export var rotation_speed: float = 30.0  # Скорость вращения (градусов в секунду)
@export var float_amplitude_x: float = 0.5  # Амплитуда колебания (в метрах)
@export var float_frequency_x: float = 2.0  # Частота колебания (в герцах)
@export var float_amplitude_y: float = 0.5  # Амплитуда колебания (в метрах)
@export var float_frequency_y: float = 2.0  # Частота колебания (в герцах)
@export var is_sym: bool = false
@export var movable_object: Node3D

var rand_offset: float

var start_position: Vector3
var time: float = 0.0

func _ready() -> void:
	start_position = movable_object.position
	rand_offset = randf_range(0, TAU)

func _process(delta: float) -> void:
	time += delta
	
	# Вращение родителя вокруг оси Y
	movable_object.rotate_y(deg_to_rad(rotation_speed * delta))
	
	# Движение родителя вверх-вниз по синусоиде
	var tmp_y = sin(rand_offset + time * float_frequency_y * TAU) * float_amplitude_y
	if (is_sym):
		tmp_y = abs(tmp_y)
	var new_y = start_position.y + tmp_y
	var new_x = start_position.x + sin(rand_offset + TAU / 4 + time * float_frequency_x * TAU) * float_amplitude_x
	movable_object.position.y = new_y
	movable_object.position.x = new_x
