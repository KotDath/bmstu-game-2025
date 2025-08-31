extends CanvasLayer

@onready var dialog_text = $DialogBox/VBoxContainer/MarginContainer2/DialogText
@onready var name_label = $DialogBox/VBoxContainer/MarginContainer/NameLabel
@onready var type_sound_player: AudioStreamPlayer = $TypeSoundPlayer

@export_file("*.json") var dialog_json_path: String
@export var next_scene: PackedScene # Устарело - теперь используем SceneManager
@export var type_sound: AudioStream

var dialog = [
	{"name": "Алиса", "text": "Привет! Как у тебя дела?"},
	{"name": "Боб", "text": "Всё отлично. А у тебя?"},
	{"name": "Алиса", "text": "Я только что вернулась домой."}
]

var current_line = 0
var is_typing = false
var char_index = 0
var dialog_completed_flag = false  # Флаг для предотвращения повторных вызовов

const TEXT_SPEED := 0.01 # скорость печати

func _ready():
	dialog_completed_flag = false  # Сброс флага при начале
	
	if dialog_json_path.strip_edges() != "":
		var file = FileAccess.open(dialog_json_path, FileAccess.READ)
		if file:
			var json_text = file.get_as_text()
			var parsed = JSON.parse_string(json_text)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.has("dialog") and typeof(parsed["dialog"]) == TYPE_ARRAY:
				dialog = parsed["dialog"]
			else:
				push_error("dialog_json должен быть объектом с ключом 'dialog', содержащим массив объектов {name, text}")
		else:
			push_error("Не удалось открыть файл: %s" % dialog_json_path)
	show_next_line()

func show_next_line():
	# Предотвращаем выход за границы массива
	if current_line >= dialog.size():
		if not dialog_completed_flag:
			complete_dialog()
		return
	
	print("Диалог: строка ", current_line, " из ", dialog.size())
	
	name_label.text = dialog[current_line]["name"]
	dialog_text.text = ""
	char_index = 0
	is_typing = true
	# Включаем звук печати циклично
	if type_sound and type_sound_player:
		type_sound_player.stream = type_sound
		#type_sound_player.loop = true
		type_sound_player.play()
	$Timer.start(TEXT_SPEED)
	print('Диалог: начата печать строки')

func complete_dialog():
	# Предотвращаем повторные вызовы
	if dialog_completed_flag:
		return
	
	dialog_completed_flag = true
	print("Диалог завершен")
	
	# Используем SceneManager для перехода к следующей сцене
	await get_tree().create_timer(1.0).timeout
	SceneManager.complete_dialog()

func _on_Timer_timeout():
	var full_text = dialog[current_line]["text"]
	if char_index < full_text.length():
		dialog_text.append_text(full_text[char_index])
		char_index += 1
	else:
		is_typing = false
		$Timer.stop()
		# Останавливаем звук печати
		if type_sound_player and type_sound_player.playing:
			type_sound_player.stop()

func _unhandled_input(event):
	# Игнорируем ввод если диалог уже завершен
	if dialog_completed_flag:
		return
	
	# Обработка нажатий клавиш (любая клавиша)
	if event is InputEventKey and event.pressed and not event.echo:
		_handle_input()
	# Обработка нажатий мыши (левая, правая и средняя кнопка)
	elif event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE):
		_handle_input()

# Обработка ввода для переключения диалога
func _handle_input():
	if is_typing:
		# показать весь текст сразу
		dialog_text.text = dialog[current_line]["text"]
		is_typing = false
		$Timer.stop()
		if type_sound_player and type_sound_player.playing:
			type_sound_player.stop()
	else:
		current_line += 1
		show_next_line()

# Функция для настройки диалога программно
func set_dialog_data(dialog_data: Array):
	dialog = dialog_data
	current_line = 0
	dialog_completed_flag = false
	show_next_line()

# Функция для добавления строки диалога
func add_dialog_line(speaker_name: String, text: String):
	dialog.append({"name": speaker_name, "text": text})
