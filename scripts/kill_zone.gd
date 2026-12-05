class_name KillZone
extends Area2D
## Fundo de buraco. Como as linhas do mapa ficam uma embaixo da outra (zigue-zague),
## cair num buraco não pode levar à linha de baixo: o boneco morre aqui (volta ao checkpoint)
## e o cachorro reaparece atrás do jogador.
## Coloque a área (CollisionShape2D) um pouco abaixo do buraco, cobrindo toda a largura dele.


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 | 4 # Player e inimigos
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).die.call_deferred("HOLE")
	elif body is Chaser:
		(body as Chaser).fell_in_hole.call_deferred()
