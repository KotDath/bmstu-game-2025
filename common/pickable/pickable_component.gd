extends Area3D
class_name PickableComponent

signal interaction_requested(text: String)
signal interacted(picker: Node)

@export var interaction_text: String = "Взаимодействовать [F]"
@export var interaction_key: String = "interact" # Название действия в InputMap (например, F)

var player_in_area: Node = null

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_area = body
		InteractionUi.show_interaction(interaction_text)

func _on_body_exited(body):
	if body == player_in_area:
		player_in_area = null
		InteractionUi.hide_interaction()

func _process(_delta):
	if player_in_area and Input.is_action_just_pressed(interaction_key):
		interact(player_in_area)

func interact(picker: Node):
	# Переопределяйте этот метод или подключайте сигнал interacted
	interacted.emit(picker)
	print("Взаимодействие с объектом: ", self.name, " игрок: ", picker.name)
