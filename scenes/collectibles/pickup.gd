@tool
class_name Pickup
extends Area2D
## Base dos coletáveis (sorvete, latinha de Soda).
## Cuida de: pegar ao encostar, animação de "pop" e voltar para o mapa quando o
## Mr Snowman morre — só os que foram pegos DEPOIS do último checkpoint voltam.
## Cada tipo de coletável sobrescreve `_apply(player)` com o seu efeito.

var _collected: bool = false
## Pego depois do último checkpoint? (Só esses voltam quando o boneco morre.)
var _since_checkpoint: bool = false
var _tween: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	_connect_player.call_deferred()


func _connect_player() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player:
		player.died.connect(restore)
		player.checkpoint_reached.connect(_on_checkpoint_reached)


func _on_checkpoint_reached() -> void:
	_since_checkpoint = false


## Faz o coletável voltar (depois que o Mr Snowman morre).
func restore() -> void:
	if not _collected or not _since_checkpoint:
		return
	if _tween:
		_tween.kill()
	_collected = false
	visible = true
	scale = Vector2.ONE
	modulate.a = 1.0
	set_deferred("monitoring", true)


## Efeito ao ser pego. Cada tipo de coletável implementa o seu.
func _apply(_player: Player) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if _collected or player == null:
		return
	_collected = true
	_since_checkpoint = true
	set_deferred("monitoring", false)
	_apply(player)

	# Animação de "pop" e some (fica escondido até o Mr Snowman morrer).
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.2)
	_tween.tween_property(self, "modulate:a", 0.0, 0.2)
	_tween.chain().tween_callback(hide)
