@tool
extends Node2D
## Desenho provisório do rato (Fase 6 troca por pixel art).
## Origem nos pés; olha para a direita (+x). O Dog liga `running` e `sitting`.

const FUR := Color("7d7d86")
const DARK := Color("55555e")
const PINK := Color("f2a7b5")
const BLACK := Color("1e2430")

@export var running: bool = false
## Esperando: em pé nas patas de trás, cheirando o ar.
@export var sitting: bool = false

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var tail_wave: float = round(sin(_time * 10.0) * 1.5)
	if sitting:
		_draw_sitting(tail_wave)
		return
	var leg: float = round(sin(_time * 30.0) * 1.5) if running else 0.0
	var bounce: float = round(absf(sin(_time * 15.0))) if running else 0.0
	var y: float = -7.0 - bounce
	# Rabo comprido e rosa
	draw_line(Vector2(-7, y + 4), Vector2(-12, y + 2 + tail_wave), PINK, 1.0)
	draw_line(Vector2(-12, y + 2 + tail_wave), Vector2(-16, y + 4 - tail_wave), PINK, 1.0)
	# Patinhas
	draw_rect(Rect2(-5 + leg, -2, 2, 2), PINK)
	draw_rect(Rect2(3 - leg, -2, 2, 2), PINK)
	# Corpo (oval baixinho)
	draw_rect(Rect2(-7, y, 13, 5), FUR)
	draw_rect(Rect2(-6, y - 1, 10, 1), FUR)
	draw_rect(Rect2(-6, y + 5, 11, 1), DARK)
	# Cabeça pontuda
	draw_rect(Rect2(5, y, 4, 4), FUR)
	draw_rect(Rect2(9, y + 1, 2, 2), FUR)
	draw_rect(Rect2(11, y + 1, 1, 1), PINK) # nariz
	draw_rect(Rect2(7, y + 1, 1, 1), BLACK) # olho
	draw_rect(Rect2(4, y - 3, 3, 3), FUR) # orelha
	draw_rect(Rect2(5, y - 2, 1, 1), PINK)
	# Bigodes
	draw_rect(Rect2(10, y + 3, 3, 1), Color(1, 1, 1, 0.5))


func _draw_sitting(tail_wave: float) -> void:
	var sniff: float = round(sin(_time * 12.0) * 0.6)
	draw_line(Vector2(-3, -1), Vector2(-9, -1 + tail_wave), PINK, 1.0)
	draw_rect(Rect2(-3, -2, 2, 2), PINK) # pés
	draw_rect(Rect2(1, -2, 2, 2), PINK)
	draw_rect(Rect2(-3, -10, 6, 8), FUR) # corpo em pé
	draw_rect(Rect2(-2, -8, 4, 5), FUR.lightened(0.2)) # barriga
	draw_rect(Rect2(2, -7, 2, 1), PINK) # mãozinhas
	draw_rect(Rect2(-1, -14, 5, 4), FUR) # cabeça
	draw_rect(Rect2(4 + sniff, -13, 2, 2), FUR) # focinho
	draw_rect(Rect2(6 + sniff, -13, 1, 1), PINK)
	draw_rect(Rect2(2, -13, 1, 1), BLACK)
	draw_rect(Rect2(-2, -17, 3, 3), FUR) # orelha
	draw_rect(Rect2(-1, -16, 1, 1), PINK)
