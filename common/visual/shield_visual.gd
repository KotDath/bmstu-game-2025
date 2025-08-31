extends Node3D
class_name ShieldVisual

@export var shield_radius: float = 1.5

@onready var shield_mesh: MeshInstance3D = $ShieldMesh
var target_node: Node3D = null  # Объект, за которым следует щит

func _ready():
	# Создаём сферу для щита
	var sphere_mesh = SphereMesh.new()
	sphere_mesh.radius = shield_radius
	sphere_mesh.height = shield_radius * 2
	
	# Создаём простой фиолетовый полупрозрачный материал
	var shield_material = StandardMaterial3D.new()
	shield_material.albedo_color = Color(0.5, 0.2, 0.8, 0.4)  # Фиолетовый полупрозрачный
	shield_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shield_material.flags_transparent = true
	
	# Применяем материал к мешу
	sphere_mesh.surface_set_material(0, shield_material)
	shield_mesh.mesh = sphere_mesh
	
	# Определяем цель для следования
	target_node = get_parent()
	
	# Скрываем щит изначально
	visible = false

func _process(delta):
	# Следуем за целевым объектом
	if target_node and is_instance_valid(target_node):
		global_position = target_node.global_position

func activate():
	print("Активируем визуальный эффект щита")
	visible = true

func deactivate():
	print("Деактивируем визуальный эффект щита")
	visible = false 
