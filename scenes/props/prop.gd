@tool
class_name Prop
extends Node2D
## Elementos de cenário (só visuais, sem colisão). Desenho provisório até a Fase 6.
## Origem (0, 0) = no chão, no meio do objeto.

enum Kind { HOUSE, PUDDLE, BUS, BUS_STOP, CONE, SIGN, RAMP }

@export var kind: Kind = Kind.HOUSE:
	set(value):
		kind = value
		queue_redraw()
## Só para RAMP: largura e altura da rampa. A origem fica no pé da rampa (início da subida).
## Deve bater com a subida desenhada no polígono do chão.
@export var ramp_size: Vector2 = Vector2(90, 45):
	set(value):
		ramp_size = value
		queue_redraw()


## Espelha o desenho (ex.: rampa virada para a esquerda, nos trechos em que o mapa vai para a esquerda).
@export var flip_h: bool = false:
	set(value):
		flip_h = value
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0 if flip_h else 1.0, 1.0))
	match kind:
		Kind.HOUSE:
			_draw_house()
		Kind.PUDDLE:
			_draw_puddle()
		Kind.BUS:
			_draw_bus()
		Kind.BUS_STOP:
			_draw_bus_stop()
		Kind.CONE:
			_draw_cone()
		Kind.SIGN:
			_draw_sign()
		Kind.RAMP:
			_draw_ramp()


func _draw_house() -> void:
	var wall := Color("f2e2b5")
	draw_rect(Rect2(32, -104, 10, 22), Color("7a4a3a")) # chaminé
	draw_colored_polygon(PackedVector2Array([Vector2(-70, -70), Vector2(70, -70), Vector2(0, -112)]), Color("8b3a3a"))
	draw_rect(Rect2(-60, -70, 120, 70), wall)
	draw_rect(Rect2(-60, -70, 120, 3), wall.darkened(0.2))
	# Porta
	draw_rect(Rect2(-10, -34, 20, 34), Color("6b4a2b"))
	draw_rect(Rect2(5, -18, 2, 2), Color("ffd34d"))
	# Janelas
	for x in [-48, 24]:
		draw_rect(Rect2(x - 1, -57, 26, 20), Color.WHITE)
		draw_rect(Rect2(x, -56, 24, 18), Color("a9d6ef"))
		draw_rect(Rect2(x + 11, -56, 2, 18), Color.WHITE)
	# Degrau
	draw_rect(Rect2(-16, -3, 32, 3), Color("b8b0a0"))


func _draw_puddle() -> void:
	# Poça da Ms Snowman: água, cenoura, carvões e o lacinho rosa dela.
	var water := PackedVector2Array()
	for i in 16:
		var a: float = TAU * i / 16.0
		water.append(Vector2(cos(a) * 18.0, -1.0 + sin(a) * 3.0))
	draw_colored_polygon(water, Color(0.62, 0.82, 0.93, 0.85))
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -2), Vector2(-1, -1), Vector2(-8, 0)]), Color("f08a24"))
	draw_rect(Rect2(3, -2, 2, 2), Color("1e2430"))
	draw_rect(Rect2(8, -1, 2, 2), Color("1e2430"))
	draw_colored_polygon(PackedVector2Array([Vector2(12, -4), Vector2(15, -2), Vector2(12, 0)]), Color("ff6fa5"))
	draw_colored_polygon(PackedVector2Array([Vector2(18, -4), Vector2(15, -2), Vector2(18, 0)]), Color("ff6fa5"))


func _draw_bus() -> void:
	var body := Color("f4f4f4")
	draw_rect(Rect2(-60, -46, 120, 38), body)
	draw_rect(Rect2(-60, -24, 120, 4), Color("2c5aa0"))
	for i in 6:
		draw_rect(Rect2(-54 + i * 16, -42, 12, 12), Color("a9d6ef"))
	draw_rect(Rect2(44, -42, 12, 32), Color("7fb3d0")) # porta
	draw_rect(Rect2(-60, -10, 120, 3), Color("9aa3a8"))
	for x in [-38, 38]:
		draw_circle(Vector2(x, -7), 7.0, Color("222222"))
		draw_circle(Vector2(x, -7), 3.0, Color("9aa3a8"))
	# Letreiro
	draw_rect(Rect2(-56, -52, 50, 7), Color("1e2430"))
	draw_string(ThemeDB.fallback_font, Vector2(-54, -46), "AIRPORT", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color("ffb347"))


func _draw_bus_stop() -> void:
	draw_rect(Rect2(-1, -40, 2, 40), Color("8c979a"))
	draw_rect(Rect2(-8, -50, 16, 11), Color("2c5aa0"))
	draw_string(ThemeDB.fallback_font, Vector2(-7, -42), "BUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
	# Banco
	draw_rect(Rect2(8, -9, 26, 3), Color("6b4a2b"))
	draw_rect(Rect2(10, -6, 2, 6), Color("4a4f57"))
	draw_rect(Rect2(30, -6, 2, 6), Color("4a4f57"))


func _draw_cone() -> void:
	draw_rect(Rect2(-5, -2, 10, 2), Color("e8620c"))
	draw_colored_polygon(PackedVector2Array([Vector2(-3, -2), Vector2(3, -2), Vector2(0, -12)]), Color("ff7a1a"))
	draw_rect(Rect2(-2, -7, 4, 2), Color.WHITE)


func _draw_ramp() -> void:
	# Rampa de madeira improvisada (tipo de skate) no fim da descida.
	var w: float = ramp_size.x
	var h: float = ramp_size.y
	var wood := Color("b07a45")
	draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, -h)]), wood)
	# Tábuas
	for i in range(1, 5):
		var x: float = w * i / 5.0
		draw_line(Vector2(x, 0), Vector2(x, -h * x / w), wood.darkened(0.25), 1.0)
	# Borda de cima (listrada, para chamar atenção)
	for i in 6:
		var a: float = float(i) / 6.0
		var b: float = float(i + 1) / 6.0
		var col: Color = Color("ffd34d") if i % 2 == 0 else Color("1e2430")
		draw_line(Vector2(w * a, -h * a), Vector2(w * b, -h * b), col, 2.0)
	# Suporte
	draw_rect(Rect2(w - 3, -h, 3, h), wood.darkened(0.35))


func _draw_sign() -> void:
	# Placa verde de rua. O texto fica num Label filho (traduzido).
	draw_rect(Rect2(-1, -34, 2, 34), Color("8c979a"))
	draw_rect(Rect2(-49, -49, 98, 16), Color.WHITE)
	draw_rect(Rect2(-48, -48, 96, 14), Color("1f7a4a"))
