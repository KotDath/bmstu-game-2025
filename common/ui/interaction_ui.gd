extends CanvasLayer

signal player_ready(player: Node)

@onready var label: Label = $InteractionLabel

func show_interaction(text: String):
	label.text = text
	label.visible = true
	# Центрируем по X, чуть ниже центра по Y
	var viewport_size = get_viewport().size
	label.anchor_left = 0.5
	label.anchor_right = 0.5
	label.anchor_top = 0.5
	label.anchor_bottom = 0.5
	label.offset_left = -label.size.x / 2
	label.offset_top = 100  # 100px ниже центра, можно изменить

func hide_interaction():
	label.visible = false

func notify_player_ready(player: Node):
	print("InteractionUi: Уведомляем о готовности игрока")
	player_ready.emit(player)

func _ready():
	label.visible = false
