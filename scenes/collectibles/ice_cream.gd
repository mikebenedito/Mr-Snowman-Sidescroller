@tool
class_name IceCream
extends Area2D
## Sorvete coletável.
## - Chocolate: cura.
## - Morango: cura um pouco menos e dá boost de velocidade.
## Qualquer sorvete dá a carga do dash (máximo 1).

@export var flavor: IceCreamVisual.Flavor = IceCreamVisual.Flavor.CHOCOLATE:
	set(value):
		flavor = value
		_apply_flavor()

@export var chocolate_heal: float = 20.0          ## % de vida que o chocolate recupera.
@export var strawberry_heal: float = 12.0         ## % de vida que o morango recupera.
@export var strawberry_boost_speed: float = 150.0 ## Velocidade extra do morango.
@export var strawberry_boost_duration: float = 2.0 ## Segundos de boost do morango.

var _collected: bool = false


func _ready() -> void:
	_apply_flavor()
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)


func _apply_flavor() -> void:
	var visual: IceCreamVisual = get_node_or_null("Visual") as IceCreamVisual
	if visual:
		visual.flavor = flavor


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if _collected or player == null:
		return
	_collected = true
	set_deferred("monitoring", false)

	if flavor == IceCreamVisual.Flavor.STRAWBERRY:
		player.melt.heal(strawberry_heal)
		player.apply_speed_boost(strawberry_boost_speed, strawberry_boost_duration)
	else:
		player.melt.heal(chocolate_heal)
	player.give_dash_charge()
	player.add_ice_cream()

	# Animação de "pop" e some.
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(queue_free)
