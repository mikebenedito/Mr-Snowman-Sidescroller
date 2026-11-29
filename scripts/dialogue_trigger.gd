class_name DialogueTrigger
extends Area2D
## Quando o Mr Snowman passa por aqui, toca uma conversa (só uma vez).
## A forma da área (CollisionShape2D) deve ser alta, para não dar para pular por cima.

signal finished

@export var dialogue_id: String = ""
@export var pause_game: bool = true

var _done: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _done or not body is Player:
		return
	_done = true
	await Dialogue.play(dialogue_id, pause_game)
	finished.emit()
