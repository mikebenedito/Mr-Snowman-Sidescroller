@tool
extends Node2D
## Desenho provisório do Mr Snowman, até termos o sprite em pixel art (Fase 6).
## A origem (0, 0) fica nos pés. Ele olha para a direita (+x).

const SNOW := Color("f4f8ff")
const OUTLINE := Color("8aa4bc")
const COAL := Color("1e2430")
const CARROT := Color("f08a24")
const SCARF := Color("d23c3c")

## Se a transparência (alpha) for maior que 0, desenha o boneco inteiro nesta
## cor sólida (silhueta). Usado pelo rastro do dash.
@export var flat_color: Color = Color(1, 1, 1, 0):
	set(value):
		flat_color = value
		queue_redraw()
## Cena do tiro (fase 2): buraquinho na barriga e a mãozinha de graveto segurando.
@export var wounded: bool = false:
	set(value):
		wounded = value
		queue_redraw()


func _draw() -> void:
	# Corpo
	draw_circle(Vector2(0, -8), 8.0, _c(OUTLINE))
	draw_circle(Vector2(0, -8), 7.0, _c(SNOW))
	# Cabeça
	draw_circle(Vector2(0, -20), 6.0, _c(OUTLINE))
	draw_circle(Vector2(0, -20), 5.0, _c(SNOW))
	# Nariz de cenoura
	draw_colored_polygon(PackedVector2Array([Vector2(4, -20), Vector2(10, -19), Vector2(4, -18)]), _c(CARROT))
	if flat_color.a > 0.0:
		return # Silhueta: sem detalhes internos.
	# Cachecol
	draw_rect(Rect2(-5, -15, 10, 2), SCARF)
	draw_rect(Rect2(-4, -14, 2, 5), SCARF)
	# Botões
	draw_rect(Rect2(0, -10, 1, 1), COAL)
	draw_rect(Rect2(0, -6, 1, 1), COAL)
	# Olhos
	draw_rect(Rect2(1, -23, 1, 2), COAL)
	draw_rect(Rect2(4, -23, 1, 2), COAL)
	if wounded:
		draw_circle(Vector2(2, -8), 1.5, Color("5a6b80"))
		draw_line(Vector2(-6, -12), Vector2(-1, -9), Color("6b4a2b"), 1.0) # braço de graveto
		draw_line(Vector2(-1, -9), Vector2(1, -8), Color("6b4a2b"), 1.0)


func _c(color: Color) -> Color:
	return flat_color if flat_color.a > 0.0 else color
