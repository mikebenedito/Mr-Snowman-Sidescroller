@tool
class_name SodaCan
extends Pickup
## Latinha de Soda (marca inventada): dá um SUGAR RUSH e cura bem pouquinho.
## Sugar Rush: muito mais aceleração, corrida mais rápida e golpes que não empurram (mas ainda tiram vida).
## NÃO conta no contador de sorvetes.

@export var heal_amount: float = 5.0             ## % de vida que recupera.
@export var acceleration_multiplier: float = 4.0 ## 4.0 = +300% de aceleração.
@export var rush_duration: float = 3.0           ## Segundos que o Sugar Rush dura.
@export var rush_run_speed: float = 400.0        ## Até onde a corrida sobe no Sugar Rush (normal: 260).


func _apply(player: Player) -> void:
	player.melt.heal(heal_amount)
	player.start_sugar_rush(acceleration_multiplier, rush_duration, rush_run_speed)
