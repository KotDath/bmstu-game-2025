extends Node3D
class_name LazerWeapon

@export var laser_length: float = 50.0
@export var laser_color: Color = Color(1, 0, 0, 1) # Красный
@export var laser_width: float = 0.1

@onready var laser_line: MeshInstance3D = $LaserLine
@onready var raycast: RayCast3D = $RayCast3D

var laser_active: bool = false
var camera: Camera3D = null

func _ready():
	# Настраиваем материал и геометрию луча
	var mat = StandardMaterial3D.new()
	mat.albedo_color = laser_color
	mat.emission_enabled = true
	mat.emission = laser_color
	mat.emission_energy_multiplier = 2.0
	mat.flags_unshaded = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	laser_line.mesh = CylinderMesh.new()
	laser_line.mesh.top_radius = laser_width
	laser_line.mesh.bottom_radius = laser_width
	laser_line.mesh.height = 1.0
	laser_line.mesh.surface_set_material(0, mat)
	laser_line.visible = false
	raycast.target_position = Vector3(0, 0, -laser_length)
	raycast.enabled = false

func set_laser_active(active: bool):
	laser_active = active
	laser_line.visible = active
	raycast.enabled = active

func _process(_delta):
	if not laser_active:
		return

	# Находим камеру, если ещё не нашли
	if camera == null:
		camera = get_viewport().get_camera_3d()
		# Если не нашли, пробуем найти вручную (например, если камера не активна)
		if camera == null:
			var cam_candidates = get_tree().get_nodes_in_group("cameras")
			if cam_candidates.size() > 0:
				camera = cam_candidates[0]

	# Если камера найдена, копируем её basis (ориентацию)
	if camera:
		var t = global_transform
		t.basis = camera.global_transform.basis
		global_transform = t

	raycast.target_position = Vector3(0, 0, -laser_length)
	raycast.force_raycast_update()
	var hit_length = laser_length
	if raycast.is_colliding():
		hit_length = raycast.get_collision_point().distance_to(global_transform.origin)
	# Масштабируем по длине и сдвигаем так, чтобы нижняя грань была у дула
	laser_line.scale = Vector3(1, hit_length * 0.5, 1)
	laser_line.position = Vector3(0, 0, -hit_length) 
