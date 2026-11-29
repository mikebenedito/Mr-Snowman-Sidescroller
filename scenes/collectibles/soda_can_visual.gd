@tool
extends Node2D
## Desenho provisório da latinha de Soda: vermelha, fácil de identificar.
## Origem no meio da latinha. Fase 6 troca por pixel art.

const RED := Color("d7262e")
const SILVER := Color("c9d1d6")
const WHITE := Color("f4f4f4")

@export var bob: bool = true ## Flutua para cima e para baixo.

var _time: float = 0.0


func _process(delta: float) -> void:
	if bob:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var o: Vector2 = Vector2(0, round(sin(_time * 3.0 + 1.0) * 1.5)) if bob else Vector2.ZERO
	# Corpo
	draw_rect(Rect2(Vector2(-4, -6) + o, Vector2(8, 12)), RED)
	# Tampa e fundo prateados
	draw_rect(Rect2(Vector2(-3, -8) + o, Vector2(6, 2)), SILVER)
	draw_rect(Rect2(Vector2(-3, 6) + o, Vector2(6, 1)), SILVER)
	# Faixa branca ondulada
	draw_rect(Rect2(Vector2(-4, -1) + o, Vector2(3, 1)), WHITE)
	draw_rect(Rect2(Vector2(-1, 0) + o, Vector2(3, 1)), WHITE)
	draw_rect(Rect2(Vector2(2, -1) + o, Vector2(2, 1)), WHITE)
	# Brilho
	draw_rect(Rect2(Vector2(-3, -5) + o, Vector2(1, 3)), RED.lightened(0.4))
