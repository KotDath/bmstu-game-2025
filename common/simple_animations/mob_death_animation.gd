extends Node3D

@export_group("Death Animation")
@export var death_duration: float = 1.0  # Длительность анимации смерти
@export var fade_out_speed: float = 2.0  # Скорость исчезновения
@export var rotation_speed: float = 720.0  # Скорость вращения (градусов в секунду)
@export var float_up_speed: float = 2.0  # Скорость подъема вверх

var parent: Node3D
var floatable_component: Node3D
var mesh_instance: Node3D
var start_position: Vector3
var start_rotation: Vector3
var death_timer: float = 0.0
var is_dying: bool = false
var death_callback: Callable  # Callback для вызова перед уничтожением


func _ready() -> void:
	parent = get_parent()
	
	# Отключаем компонент FloatableObject если он есть
	floatable_component = parent.get_node_or_null("FloatableObject")
	if floatable_component:
		floatable_component.set_process(false)
		print("FloatableObject disabled")
	
	# Ищем MeshInstance3D для анимации
	mesh_instance = parent.get_node_or_null("PivotPoint")
	if not mesh_instance:
		mesh_instance = parent.get_node_or_null("MeshInstance3D")
		if not mesh_instance:
			mesh_instance = parent
	
	# Сохраняем начальные параметры
	start_position = mesh_instance.global_position
	start_rotation = mesh_instance.global_rotation
	
	# Начинаем анимацию смерти
	start_death_animation()

func start_death_animation() -> void:
	is_dying = true
	death_timer = 0.0
	print("Death animation started")

func set_death_callback(callback: Callable) -> void:
	death_callback = callback

func _process(delta: float) -> void:
	if not is_dying:
		return
	
	death_timer += delta
	var progress = death_timer / death_duration
	
	if progress >= 1.0:
		# Анимация завершена, уничтожаем родителя
		finish_death()
		return
	
	# Анимация вращения и подъема
	var rotation_amount = deg_to_rad(rotation_speed * delta)
	mesh_instance.rotate_y(rotation_amount)
	
	# Подъем вверх
	var new_y = start_position.y + (float_up_speed * progress)
	mesh_instance.global_position.y = new_y
	
	# Анимация исчезновения (уменьшение размера)
	var scale_factor = 1.0 - progress
	mesh_instance.scale = Vector3(scale_factor, scale_factor, scale_factor)

func finish_death() -> void:
	print("Death animation finished")
	
	# Вызываем callback если он установлен (например, для вывода фразы)
	if death_callback.is_valid():
		death_callback.call()
	
	print("Destroying parent")
	parent.queue_free()
