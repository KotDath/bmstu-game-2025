extends Node
class_name HealthComponent

signal health_changed(current: float, max: float)
signal died()
signal shield_activated()
signal shield_deactivated()

@export var max_health: float = 100.0
var current_health: float = 100.0

# Переменные для щита
var shield_active: bool = false
var shield_end_time: float = 0.0

# Визуальный эффект щита
var shield_visual: ShieldVisual = null

func _ready():
	reset_to_max()
	print("HealthComponent готов: ", current_health, "/", max_health)
	
	# Создаём визуальный эффект щита
	create_shield_visual()

func create_shield_visual():
	# Загружаем сцену визуального щита
	var shield_scene = preload("res://common/visual/shield_visual.tscn")
	shield_visual = shield_scene.instantiate()
	
	# Добавляем как дочерний узел к родителю этого компонента
	if get_parent():
		get_parent().add_child(shield_visual)
		# Щит теперь автоматически следует за родителем через _process в ShieldVisual
		print("Визуальный эффект щита создан")
	else:
		print("ОШИБКА: Не удалось создать визуальный эффект щита - нет родителя")

func reset_to_max():
	current_health = max_health
	shield_active = false
	shield_end_time = 0.0
	print("Сброс здоровья до максимального: ", current_health, "/", max_health)
	# Ждём один кадр, чтобы UI успел подключиться, затем испускаем сигнал
	call_deferred("emit_health_changed")

func emit_health_changed():
	print("Испускаем сигнал health_changed: ", current_health, "/", max_health)
	health_changed.emit(current_health, max_health)

func _process(delta):
	# Проверяем, не истёк ли щит
	if shield_active and Time.get_unix_time_from_system() >= shield_end_time:
		deactivate_shield()

func heal(amount: float):
	if current_health <= 0:
		return
	var old_health = current_health
	current_health = min(current_health + amount, max_health)
	print("Лечение: ", old_health, " -> ", current_health, " (+", amount, ")")
	health_changed.emit(current_health, max_health)

func damage(amount: float):
	if current_health <= 0:
		return
	
	# Проверяем неуязвимость игрока (если это игрок)
	var parent = get_parent()
	if parent and parent.is_in_group("player") and parent.has_method("is_player_invincible"):
		if parent.is_player_invincible():
			print("Урон заблокирован неуязвимостью игрока!")
			return
	
	# Проверяем щит - блокируем урон если щит активен
	if shield_active:
		print("Урон заблокирован щитом!")
		return
	
	# Проверяем временный щит через метаданные (для fallback системы)
	if parent and parent.has_meta("shield_active") and parent.get_meta("shield_active"):
		print("Урон заблокирован временным щитом!")
		return
	
	var old_health = current_health
	current_health = max(current_health - amount, 0)
	print("Урон: ", old_health, " -> ", current_health, " (-", amount, ")")
	
	# Воспроизводим звук получения урона для игрока
	if parent and parent.is_in_group("player"):
		AudioManager.play_player_damage_sound()
	
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		print("СМЕРТЬ!")
		died.emit()

func activate_shield(duration: float):
	shield_active = true
	shield_end_time = Time.get_unix_time_from_system() + duration
	shield_activated.emit()
	print("Щит активирован на ", duration, " секунд")
	
	# Активируем визуальный эффект
	if shield_visual:
		shield_visual.activate()

func deactivate_shield():
	if shield_active:
		shield_active = false
		shield_end_time = 0.0
		shield_deactivated.emit()
		print("Щит деактивирован")
		
		# Деактивируем визуальный эффект
		if shield_visual:
			shield_visual.deactivate()

func is_shielded() -> bool:
	return shield_active
