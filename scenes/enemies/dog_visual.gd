@tool
extends Node2D
## Desenho provisório do cachorro (Fase 6 troca por pixel art).
## Origem nos pés; olha para a direita (+x).

const FUR := Color("a0662f")
const DARK := Color("6b4220")
const BLACK := Color("1e2430")
const COLLAR := Color("d23c3c")

@export var running: bool = false
@export var sitting: bool = false

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var leg_swing: float = sin(_time * 22.0) * 2.0 if running else 0.0
	var tail_wag: float = round(sin(_time * 14.0) * 2.0)
	var body_y: float = -14.0
	if sitting:
		body_y = -12.0

	# Patas
	if sitting:
		draw_rect(Rect2(-9, -4, 5, 4), FUR)
		draw_rect(Rect2(5, -6, 2, 6), FUR)
		draw_rect(Rect2(8, -6, 2, 6), FUR)
	else:
		draw_rect(Rect2(-8 + round(leg_swing), -6, 2, 6), DARK)
		draw_rect(Rect2(-4 - round(leg_swing), -6, 2, 6), FUR)
		draw_rect(Rect2(4 + round(leg_swing), -6, 2, 6), DARK)
		draw_rect(Rect2(8 - round(leg_swing), -6, 2, 6), FUR)
	# Rabo
	draw_line(Vector2(-10, body_y + 2), Vector2(-14, body_y - 3 + tail_wag), FUR, 2.0)
	# Corpo
	draw_rect(Rect2(-10, body_y, 20, 8), FUR)
	# Coleira
	draw_rect(Rect2(7, body_y - 1, 2, 6), COLLAR)
	# Cabeça
	draw_rect(Rect2(7, body_y - 6, 8, 7), FUR)
	draw_rect(Rect2(14, body_y - 3, 3, 3), FUR) # focinho
	draw_rect(Rect2(16, body_y - 3, 1, 1), BLACK) # nariz
	draw_rect(Rect2(8, body_y - 7, 3, 5), DARK) # orelha
	draw_rect(Rect2(12, body_y - 5, 1, 1), BLACK) # olho
