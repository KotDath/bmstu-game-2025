extends Area3D

@export var speed: float = 120.0
@export var lifetime: float = 0.08
@export var damage: float = 40.0
@export var knockback_strength: float = 18.0
@export var knockback_time: float = 0.18
@export var max_targets: int = 8

var shooter: Node = null
var direction: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
var hit_set := {}

func _ready():
	if has_node("Timer"):
		$Timer.wait_time = lifetime
		$Timer.one_shot = true
		$Timer.start()
		$Timer.timeout.connect(_on_timer_timeout)
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func launch(launch_direction: Vector3, launch_speed: float = speed, source: Node = null):
	shooter = source
	direction = launch_direction.normalized()
	velocity = direction * launch_speed
	look_at(global_position + direction, Vector3.UP)

func _process(delta: float) -> void:
	if velocity.length() > 0:
		global_position += velocity * delta

func _on_body_entered(body: Node) -> void:
	_handle_hit(body)

func _on_area_entered(area: Node) -> void:
	_handle_hit(area)

func _handle_hit(target: Node) -> void:
	if target == shooter:
		return
	if is_instance_valid(target) and target.get_instance_id() in hit_set:
		return
	# Помечаем цель, чтобы не бить несколько раз
	if is_instance_valid(target):
		hit_set[target.get_instance_id()] = true
	# Наносим урон
	var health = target.get_node_or_null("HealthComponent")
	if not health and target.get_parent():
		health = target.get_parent().get_node_or_null("HealthComponent")
	if health and health.has_method("damage") and damage > 0.0:
		health.damage(damage)
	# Нокбэк
	var enemy_root: Node = _find_enemy_root_with_follow(target)
	var follow = enemy_root.get_node_or_null("FollowComponent") if enemy_root else null
	if follow and follow.has_method("apply_knockback") and shooter:
		var dir = (enemy_root.global_position - shooter.global_position)
		dir.y = 0
		follow.apply_knockback(dir, knockback_strength, knockback_time)

	# Ограничиваем количество целей
	if hit_set.size() >= max_targets:
		queue_free()

func _on_timer_timeout() -> void:
	queue_free()

func _find_enemy_root_with_follow(start_node: Node) -> Node:
	var cur: Node = start_node
	while cur:
		if cur.get_node_or_null("FollowComponent"):
			return cur
		cur = cur.get_parent()
	return null
