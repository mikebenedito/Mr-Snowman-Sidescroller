@tool
class_name IceCream
extends Pickup
## Sorvete de chocolate: o único coletável que cura de verdade.
## Conta no contador de sorvetes.

@export var heal_amount: float = 20.0 ## % de vida que recupera.


func _ready() -> void:
	super._ready()
	if not Engine.is_editor_hint():
		add_to_group("ice_cream") # O HUD conta o grupo para mostrar o total (ex.: 0/13).


func _apply(player: Player) -> void:
	player.melt.heal(heal_amount)
	player.add_ice_cream()
