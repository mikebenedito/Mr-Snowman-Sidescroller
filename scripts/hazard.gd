class_name Hazard
extends Area2D
## Área que machuca o Mr Snowman ao encostar: tira vida e empurra.
## Usada pela mordida do cachorro, pela churrasqueira etc.
## Enquanto o boneco continuar encostando, machuca de novo quando a
## invulnerabilidade dele acabar.

## Emitido quando acertou o Mr Snowman.
signal hit(player: Player)

@export var damage: float = 5.0                     ## % de vida tirada.
@export var knockback: Vector2 = Vector2(200, 160)  ## Força do empurrão (x = para o lado, y = para cima).
@export var enabled: bool = true


func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	for body in get_overlapping_bodies():
		var player: Player = body as Player
		if player and player.take_hit(damage, global_position.x, knockback):
			hit.emit(player)
