extends Area3D

@export var speed: float = 30.0
@export var damage: float = 10.0
@export var lifetime: float = 5.0
@export var slow_multiplier: float = 0.2 # 20% скорости остаётся
@export var slow_duration: float = 3.0   # по ТЗ — 3 сек

var shooter: Node = null
var direction: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO

func _ready():
    if has_node("Timer"):
        $Timer.wait_time = lifetime
        $Timer.start()
    body_entered.connect(_on_body_entered)
    area_entered.connect(_on_area_entered)

func launch(launch_direction: Vector3, launch_speed: float = speed, source: Node = null):
    shooter = source
    direction = launch_direction.normalized()
    velocity = direction * launch_speed
    look_at(global_position + direction, Vector3.UP)

func _process(delta):
    if velocity.length() > 0:
        global_position += velocity * delta

func _on_body_entered(body):
    _handle_hit(body)

func _on_area_entered(area):
    _handle_hit(area)

func _handle_hit(target: Node):
    if target == shooter:
        return
    # Урон (опционально)
    var health = target.get_node_or_null("HealthComponent")
    if not health and target.get_parent():
        health = target.get_parent().get_node_or_null("HealthComponent")
    if health and health.has_method("damage") and damage > 0:
        health.damage(damage)

    # Замедление врага — ищем FollowComponent
    var follow: Node = target.get_node_or_null("FollowComponent")
    if not follow and target.get_parent():
        follow = target.get_parent().get_node_or_null("FollowComponent")
    if follow and follow.has_method("apply_slow"):
        follow.apply_slow(slow_multiplier, slow_duration)

    queue_free()

func _on_timer_timeout():
    queue_free()


