extends Resource
class_name WeaponParameters

@export_group("Weapon Sway")
@export var weapon_sway_x: float = 0.1
@export var weapon_sway_y: float = 0.05
@export var weapon_sway_time: float = 1.0
@export var weapon_sway_amount: float = 0.02
@export var weapon_sway_speed: float = 8.0

@export_group("Weapon Fire Settings")
@export var is_automatic: bool = false
@export var weapon_cooldown: float = 0.1

@export_group("Weapon Recoil")
@export var recoil_force: float = 0.1
@export var recoil_recovery_speed: float = 1.0
@export var max_recoil: float = 0.5

@export_group("Weapon Projectile")
@export var projectile_scene: PackedScene  # Сцена снаряда
@export var projectile_speed: float = 20.0  # Скорость снаряда
@export var projectile_damage: float = 25.0  # Урон снаряда
@export var spread_angle: float = 2.0  # Разброс в градусах

@export_group("Weapon Sound")
@export var fire_sound: AudioStream # Звук выстрела
