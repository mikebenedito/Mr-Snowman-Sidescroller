@tool
class_name SodaCan
extends Pickup
## Latinha de Soda (marca inventada): dá boost de velocidade e cura bem pouquinho.
## NÃO conta no contador de sorvetes.

@export var heal_amount: float = 5.0      ## % de vida que recupera.
@export var boost_speed: float = 150.0    ## Velocidade extra.
@export var boost_duration: float = 2.0   ## Segundos de boost.


func _apply(player: Player) -> void:
	player.melt.heal(heal_amount)
	player.apply_speed_boost(boost_speed, boost_duration)
