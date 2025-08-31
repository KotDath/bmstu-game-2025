extends Control

@onready var start_button: Button = $VBoxContainer/StartButton
@onready var quit_button: Button = $VBoxContainer/QuitButton

func _ready():
	# Подключаем кнопки
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# Уведомляем SceneManager что мы в главной сцене
	SceneManager.current_scene_index = 0
	
	print("Главное меню загружено")

func _on_start_pressed():
	print("Начинаем игру!")
	# Переходим к первому диалогу через SceneManager
	SceneManager.go_to_next_scene()

func _on_quit_pressed():
	print("Выход из игры")
	get_tree().quit() 
