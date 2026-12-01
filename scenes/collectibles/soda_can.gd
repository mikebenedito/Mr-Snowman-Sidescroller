@tool
class_name SodaCan
extends Pickup
## Latinha de Soda (marca inventada): aumenta a ACELERAÇÃO do boneco por um tempo e cura bem pouquinho.
## Não dá velocidade pronta: o boneco chega mais rápido na velocidade de corrida e ela sobe mais rápido.
## NÃO conta no contador de sorvetes.

@export var heal_amount: float = 5.0             ## % de vida que recupera.
@export var acceleration_multiplier: float = 1.5 ## 1.5 = +50% de aceleração.
@export var boost_duration: float = 1.0          ## Segundos que o efeito dura.


func _apply(player: Player) -> void:
	player.melt.heal(heal_amount)
	player.apply_acceleration_boost(acceleration_multiplier, boost_duration)
