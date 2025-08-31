extends Node

# Сигналы
signal scene_transition_started(from_scene: String, to_scene: String)
signal scene_transition_completed(scene_name: String)

# Enum для типов сцен
enum SceneType {
	MAIN_SCENE,
	DIALOG,
	COURSE
}

# Структура для описания сцены
class SceneInfo:
	var scene_path: String
	var scene_type: SceneType
	var scene_name: String
	
	func _init(path: String, type: SceneType, name: String):
		scene_path = path
		scene_type = type
		scene_name = name

# Статический экземпляр для глобального доступа
static var instance: Node

# Последовательность сцен
var scene_sequence: Array[SceneInfo] = []
var current_scene_index: int = 0

# Настройки переходов
@export var transition_duration: float = 1.0
@export var fade_color: Color = Color.BLACK

# Узел для эффектов перехода
var transition_layer: CanvasLayer
var fade_rect: ColorRect
var is_transitioning: bool = false

func update_ui_visibility():
	if not InteractionUi.has_node("PlayerHealthUI"):
		return
	var health_ui = InteractionUi.get_node("PlayerHealthUI")
	var info = get_current_scene_info()
	if info and info.scene_type == SceneType.COURSE:
		health_ui.visible = true
	else:
		health_ui.visible = false

func _ready():
	instance = self
	
	# Создаем слой для переходов
	create_transition_layer()
	
	# Инициализируем последовательность сцен
	initialize_scene_sequence()
	
	print("SceneManager инициализирован")
	update_ui_visibility()

func create_transition_layer():
	transition_layer = CanvasLayer.new()
	transition_layer.layer = 100  # Поверх всего
	add_child(transition_layer)
	
	fade_rect = ColorRect.new()
	fade_rect.color = fade_color
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_rect.modulate.a = 0.0  # Изначально прозрачный
	transition_layer.add_child(fade_rect)

func initialize_scene_sequence():
	# Определяем последовательность сцен
	scene_sequence = [
		# Main Scene
		SceneInfo.new("res://stages/main_scene.tscn", SceneType.MAIN_SCENE, "Main Scene"),
		
		# Dialog 1 -> Course 1
		SceneInfo.new("res://stages/dialogs/dialog_1.tscn", SceneType.DIALOG, "Dialog 1"),
		SceneInfo.new("res://stages/courses/course_1.tscn", SceneType.COURSE, "Course 1"),
		
		# Dialog 2 -> Course 2
		SceneInfo.new("res://stages/dialogs/dialog_2.tscn", SceneType.DIALOG, "Dialog 2"),
		SceneInfo.new("res://stages/courses/course_2.tscn", SceneType.COURSE, "Course 2"),
		
		# Dialog 3 -> Course 3
		SceneInfo.new("res://stages/dialogs/dialog_3.tscn", SceneType.DIALOG, "Dialog 3"),
		SceneInfo.new("res://stages/courses/course_3.tscn", SceneType.COURSE, "Course 3"),
		
		# Dialog 4 -> Main Scene (цикл)
		SceneInfo.new("res://stages/dialogs/dialog_4.tscn", SceneType.DIALOG, "Dialog 4")
	]
	
	print("Загружена последовательность из ", scene_sequence.size(), " сцен")

# Статические методы для глобального доступа
static func go_to_next_scene():
	if instance:
		instance._go_to_next_scene()

static func go_to_main_scene():
	if instance:
		instance._go_to_main_scene()

static func go_to_scene_by_name(scene_name: String):
	if instance:
		instance._go_to_scene_by_name(scene_name)

static func get_current_scene_info() -> SceneInfo:
	if instance and instance.current_scene_index < instance.scene_sequence.size():
		return instance.scene_sequence[instance.current_scene_index]
	return null

# Основные функции перехода
func _go_to_next_scene():
	if is_transitioning:
		print("Переход уже в процессе!")
		return
	
	var current_scene_info = get_current_scene_info()
	if not current_scene_info:
		print("Текущая сцена не найдена!")
		return
	
	# Определяем следующую сцену
	var next_index = current_scene_index + 1
	
	# Если это последний диалог, возвращаемся в главное меню
	if next_index >= scene_sequence.size():
		_go_to_main_scene()
		return
	
	current_scene_index = next_index
	var next_scene_info = scene_sequence[current_scene_index]
	
	print("Переход: ", current_scene_info.scene_name, " -> ", next_scene_info.scene_name)
	transition_to_scene(next_scene_info)

func _go_to_main_scene():
	if is_transitioning:
		return
	
	current_scene_index = 0
	var main_scene_info = scene_sequence[0]
	
	print("Возврат в главное меню")
	transition_to_scene(main_scene_info)

func _go_to_scene_by_name(scene_name: String):
	if is_transitioning:
		return
	
	for i in range(scene_sequence.size()):
		if scene_sequence[i].scene_name == scene_name:
			current_scene_index = i
			transition_to_scene(scene_sequence[i])
			return
	
	print("Сцена с именем '", scene_name, "' не найдена!")

func transition_to_scene(scene_info: SceneInfo):
	if is_transitioning:
		return
	
	is_transitioning = true
	scene_transition_started.emit(get_current_scene_info().scene_name if get_current_scene_info() else "Unknown", scene_info.scene_name)
	
	# Запускаем эффект затемнения
	var tween = create_tween()
	
	# Фаза 1: Затемнение
	tween.tween_property(fade_rect, "modulate:a", 1.0, transition_duration * 0.5)
	
	# Фаза 2: Смена сцены
	tween.tween_callback(func(): _change_scene(scene_info.scene_path))
	
	# Фаза 3: Просветление
	tween.tween_property(fade_rect, "modulate:a", 0.0, transition_duration * 0.5)
	
	# Завершение
	tween.tween_callback(func(): _on_transition_completed(scene_info.scene_name))
	update_ui_visibility()

func _change_scene(scene_path: String):
	var result = get_tree().change_scene_to_file(scene_path)
	if result != OK:
		print("ОШИБКА: Не удалось загрузить сцену: ", scene_path)

func _on_transition_completed(scene_name: String):
	is_transitioning = false
	scene_transition_completed.emit(scene_name)
	print("Переход завершен: ", scene_name)
	update_ui_visibility()

# Функции для диалоговых сцен
static func complete_dialog():
	if instance:
		instance._complete_dialog()

func _complete_dialog():
	var current_scene_info = get_current_scene_info()
	print("DEBUG: Попытка завершить диалог. Текущая сцена: ", current_scene_info.scene_name if current_scene_info else "None", ", тип: ", current_scene_info.scene_type if current_scene_info else "None")
	
	if current_scene_info and current_scene_info.scene_type == SceneType.DIALOG:
		print("Диалог завершен, переход к следующей сцене")
		_go_to_next_scene()
	else:
		print("ПРЕДУПРЕЖДЕНИЕ: Текущая сцена не является диалогом! Индекс: ", current_scene_index, ", ожидаемый тип: DIALOG")

# Функции для сцен курсов
static func complete_course():
	if instance:
		instance._complete_course()

func _complete_course():
	var current_scene_info = get_current_scene_info()
	print("DEBUG: Попытка завершить курс. Текущая сцена: ", current_scene_info.scene_name if current_scene_info else "None", ", тип: ", current_scene_info.scene_type if current_scene_info else "None")
	
	if current_scene_info and current_scene_info.scene_type == SceneType.COURSE:
		print("Курс завершен, переход к следующей сцене")
		_go_to_next_scene()
	else:
		print("ПРЕДУПРЕЖДЕНИЕ: Текущая сцена не является курсом! Индекс: ", current_scene_index, ", ожидаемый тип: COURSE")

# Утилиты
func get_scene_progress() -> Dictionary:
	return {
		"current_index": current_scene_index,
		"total_scenes": scene_sequence.size(),
		"current_scene": get_current_scene_info().scene_name if get_current_scene_info() else "Unknown",
		"progress_percent": float(current_scene_index) / float(scene_sequence.size()) * 100.0
	}

func is_main_scene() -> bool:
	var current = get_current_scene_info()
	return current and current.scene_type == SceneType.MAIN_SCENE

func is_dialog_scene() -> bool:
	var current = get_current_scene_info()
	return current and current.scene_type == SceneType.DIALOG

func is_course_scene() -> bool:
	var current = get_current_scene_info()
	return current and current.scene_type == SceneType.COURSE 
