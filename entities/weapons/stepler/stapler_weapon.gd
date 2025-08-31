extends Node3D
class_name StaplerWeapon

@export var burst_count: int = 3
@export var burst_interval: float = 0.06

@onready var muzzle: Node3D = self

var is_firing: bool = false

func perform_shot(player: Player, params: WeaponParameters):
    # Очередь из burst_count скоб
    if is_firing:
        return
    is_firing = true
    _fire_burst(player, params, 0)

func _fire_burst(player: Player, params: WeaponParameters, index: int):
    if index >= burst_count:
        is_firing = false
        return
    if not params or not params.projectile_scene:
        is_firing = false
        return
    var projectile = params.projectile_scene.instantiate()
    get_tree().current_scene.add_child(projectile)
    projectile.global_position = muzzle.global_position
    # Поднимаем чуть вверх, чтобы легче попадать в коллизию врагов
    projectile.global_position.y = player.global_position.y + 1.2
    var base_dir = -player.get_camera().global_transform.basis.z
    var dir = player.apply_spread(base_dir, params.spread_angle) if player.has_method("apply_spread") else base_dir
    if projectile.has_method("launch"):
        projectile.launch(dir, params.projectile_speed, player)
    await get_tree().create_timer(burst_interval).timeout
    _fire_burst(player, params, index + 1)


