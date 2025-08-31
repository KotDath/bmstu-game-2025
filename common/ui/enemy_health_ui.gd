extends Control

@export var target: Node3D
@export var height_offset: float = 0.5 # Высота над головой врага (уменьшено для более близкого расположения)
@export var view_angle_threshold: float = 30.0 # Угол в градусах, в пределах которого показывается health bar
@onready var bar: ProgressBar = $ProgressBar

func _process(_delta):
	if target and is_instance_valid(target):
		var cam = get_viewport().get_camera_3d()
		if cam:
			# Проверяем, смотрит ли игрок на врага
			var camera_forward = -cam.global_transform.basis.z.normalized()
			var to_enemy = (target.global_transform.origin - cam.global_transform.origin).normalized()
			var angle = rad_to_deg(camera_forward.angle_to(to_enemy))
			
			# Показываем health bar только если игрок смотрит в сторону врага
			if angle <= view_angle_threshold:
			# Позиция чуть выше головы врага
				var world_pos = target.global_transform.origin + Vector3(0, height_offset, 0)
				var screen_pos = cam.unproject_position(world_pos)
				
				# Масштабируем размер healthbar в зависимости от расстояния
				var dist = cam.global_transform.origin.distance_to(target.global_transform.origin)
				var min_size = Vector2(30, 6)
				var max_size = Vector2(180, 24)
				var min_dist = 3.0
				var max_dist = 30.0
				var t = clamp((dist - min_dist) / (max_dist - min_dist), 0, 1)
				bar.size = min_size.lerp(max_size, 1.0 - t)
				# Учитываем размер ProgressBar для точного центрирования
				var bar_size = bar.size
				position = screen_pos - (bar_size * 0.5)
				visible = true
			else:
				visible = false
		else:
			visible = false
	else:
		visible = false

func set_health(current: float, max: float):
	bar.value = current
	bar.max_value = max
