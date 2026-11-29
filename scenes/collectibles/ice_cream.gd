@tool
class_name IceCream
extends Pickup
## Sorvete de chocolate: o único coletável que cura de verdade.
## Conta no contador de sorvetes.

@export var heal_amount: float = 20.0 ## % de vida que recupera.


func _apply(player: Player) -> void:
	player.melt.heal(heal_amount)
	player.add_ice_cream()
