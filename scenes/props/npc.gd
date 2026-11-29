@tool
class_name Npc
extends Node2D
## Personagem parado do cenário (carteiro, agentes da CIA, motorista).
## Desenho provisório até a Fase 6. Origem = nos pés.

enum Kind { MAILMAN, AGENT_JONES, AGENT_BROWN, DRIVER }

@export var kind: Kind = Kind.MAILMAN:
	set(value):
		kind = value
		queue_redraw()
@export var facing: int = -1: ## 1 = olha para a direita, -1 = esquerda.
	set(value):
		facing = 1 if value >= 0 else -1
		queue_redraw()
@export var holding_ice_cream: bool = false:
	set(value):
		holding_ice_cream = value
		queue_redraw()
@export var walking: bool = false

var _time: float = 0.0


func _process(delta: float) -> void:
	if walking:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var skin := Color("f1c27d")
	var hair := Color("5a3a22")
	var shirt := Color("3b5998")
	var pants := Color("2b3a55")
	var cap := Color.TRANSPARENT
	var agent: bool = false
	match kind:
		Kind.MAILMAN:
			cap = Color("3b5998")
		Kind.AGENT_JONES:
			agent = true
			hair = Color("15171c")
		Kind.AGENT_BROWN:
			agent = true
			skin = Color("8d5524")
			hair = Color("15171c")
		Kind.DRIVER:
			skin = Color("8d5524")
			shirt = Color("2c7a4a")
			cap = Color("2c7a4a")
	if agent:
		shirt = Color("15171c")
		pants = Color("15171c")

	var f: int = facing
	var step: float = round(sin(_time * 12.0) * 2.0) if walking else 0.0
	# Pernas
	draw_rect(Rect2(-3 + step, -9, 2, 9), pants)
	draw_rect(Rect2(1 - step, -9, 2, 9), pants)
	# Tronco
	draw_rect(Rect2(-4, -19, 8, 10), shirt)
	if agent:
		draw_rect(Rect2(-1, -19, 2, 6), Color.WHITE)
		draw_rect(Rect2(0, -18, 1, 5), Color("d23c3c"))
	if kind == Kind.MAILMAN:
		draw_rect(Rect2(-5 * f - 1, -15, 3, 6), Color("8b5a2b")) # bolsa de cartas
	# Braço e sorvete
	draw_rect(Rect2(3 * f - 1, -18, 2, 7), shirt.lightened(0.1))
	if holding_ice_cream:
		draw_colored_polygon(PackedVector2Array([Vector2(4 * f - 2, -14), Vector2(4 * f + 2, -14), Vector2(4 * f, -10)]), Color("d9a35b"))
		draw_circle(Vector2(4 * f, -15), 2.0, Color("ff8fb1"))
	# Cabeça
	draw_rect(Rect2(-3, -26, 6, 7), skin)
	draw_rect(Rect2(-3, -27, 6, 2), hair)
	draw_rect(Rect2(f - 1 + f, -24, 1, 1), Color("1e2430"))
	if agent:
		draw_rect(Rect2(-3 if f < 0 else 0, -24, 3, 1), Color("1e2430")) # óculos escuros
	if cap.a > 0.0:
		draw_rect(Rect2(-4, -28, 8, 2), cap)
		draw_rect(Rect2(f * 3 - 1, -27, 3, 1), cap.darkened(0.3))
