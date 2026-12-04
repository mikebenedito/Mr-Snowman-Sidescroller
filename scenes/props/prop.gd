@tool
class_name Prop
extends Node2D
## Elementos de cenário (só visuais, sem colisão): rua (fase 1) e aeroporto (fase 2). Desenho provisório até a Fase 6.
## Origem (0, 0) = no chão, no meio do objeto.

enum Kind { HOUSE, PUDDLE, BUS, BUS_STOP, CONE, SIGN, RAMP, AIRPORT_DOORS, INFO_DESK, GATE, SECURITY, JET_BRIDGE, PLANE, DEPARTURES_BOARD, DOOR }
enum DoorStyle { STAFF, RESTROOM, GLASS }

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
## Só para DOOR: porta de funcionários (cinza, placa amarela), banheiro (ícones) ou de vidro.
@export var door_style: DoorStyle = DoorStyle.STAFF:
	set(value):
		door_style = value
		queue_redraw()
## Só para DOOR: aberta (vão escuro e a folha da porta encostada na parede).
@export var door_open: bool = false:
	set(value):
		door_open = value
		queue_redraw()


## Espelha o desenho (ex.: rampa virada para a esquerda, nos trechos em que o mapa vai para a esquerda).
@export var flip_h: bool = false:
	set(value):
		flip_h = value
		queue_redraw()


var _time: float = 0.0


func _process(delta: float) -> void:
	if kind == Kind.DEPARTURES_BOARD: # "AGORA" piscando
		_time += delta
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw() # textos do painel de voos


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
		Kind.AIRPORT_DOORS:
			_draw_airport_doors()
		Kind.INFO_DESK:
			_draw_info_desk()
		Kind.GATE:
			_draw_gate()
		Kind.SECURITY:
			_draw_security()
		Kind.JET_BRIDGE:
			_draw_jet_bridge()
		Kind.PLANE:
			_draw_plane()
		Kind.DEPARTURES_BOARD:
			_draw_departures_board()
		Kind.DOOR:
			_draw_door()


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

# --- Aeroporto (fase 2) ---

func _draw_airport_doors() -> void:
	# Portas automáticas de vidro da entrada.
	var frame := Color("5b6478")
	draw_rect(Rect2(-26, -60, 52, 60), frame)
	draw_rect(Rect2(-23, -56, 22, 56), Color(0.66, 0.84, 0.94, 0.8))
	draw_rect(Rect2(1, -56, 22, 56), Color(0.66, 0.84, 0.94, 0.8))
	draw_rect(Rect2(-26, -66, 52, 6), Color("2c3e50"))
	draw_rect(Rect2(-6, -64, 12, 2), Color("4cff7a")) # sensor


func _draw_info_desk() -> void:
	draw_rect(Rect2(-26, -22, 52, 22), Color("d8dde3"))
	draw_rect(Rect2(-28, -24, 56, 3), Color("8c979a"))
	draw_rect(Rect2(-6, -52, 12, 12), Color("2c5aa0")) # placa "i"
	draw_rect(Rect2(-1, -40, 2, 16), Color("8c979a"))
	draw_rect(Rect2(-1, -49, 2, 1), Color.WHITE)
	draw_rect(Rect2(-1, -47, 2, 5), Color.WHITE)


func _draw_gate() -> void:
	# Portão de embarque: batente da porta + painel (o texto fica num Label filho, traduzido).
	draw_rect(Rect2(-18, -46, 36, 46), Color("5b6478"))
	draw_rect(Rect2(-15, -43, 30, 43), Color("2c3e50"))
	draw_rect(Rect2(-1, -70, 2, 24), Color("8c979a"))
	draw_rect(Rect2(-62, -84, 124, 16), Color.WHITE)
	draw_rect(Rect2(-61, -83, 122, 14), Color("1e2430"))


func _draw_security() -> void:
	# Segurança fechada: grade de ferro baixada até o chão (fim do corredor).
	draw_rect(Rect2(-18, -96, 36, 96), Color("4a4f57"))
	for y in range(-92, 0, 6):
		draw_rect(Rect2(-16, y, 32, 2), Color("8c979a"))
	draw_rect(Rect2(-20, -102, 40, 8), Color("c0392b"))


func _draw_jet_bridge() -> void:
	# Ponte de embarque (túnel até a porta do avião), o boneco passa na frente.
	draw_rect(Rect2(0, -40, 96, 40), Color("8c979a"))
	draw_rect(Rect2(0, -40, 96, 4), Color("5b6478"))
	for x in range(8, 96, 16):
		draw_rect(Rect2(x, -30, 8, 8), Color("a9d6ef"))


func _draw_plane() -> void:
	# Avião visto de lado, bico para a esquerda (porta logo atrás do bico).
	var body := Color("eef1f5")
	draw_rect(Rect2(-10, -52, 220, 40), body)
	draw_circle(Vector2(-10, -32), 20.0, body)
	draw_colored_polygon(PackedVector2Array([Vector2(170, -52), Vector2(215, -96), Vector2(232, -96), Vector2(210, -52)]), Color("c0392b"))
	draw_colored_polygon(PackedVector2Array([Vector2(70, -26), Vector2(150, -26), Vector2(110, -4)]), Color("aab4c4"))
	draw_rect(Rect2(-10, -28, 220, 3), Color("c0392b"))
	for x in range(30, 190, 14):
		draw_rect(Rect2(x, -44, 6, 6), Color("2c5aa0"))
	draw_rect(Rect2(6, -48, 12, 22), Color("aab4c4")) # porta
	draw_rect(Rect2(-24, -40, 8, 5), Color("2c3e50")) # janela da cabine
	draw_rect(Rect2(20, -12, 3, 12), Color("444b55")) # trem de pouso
	draw_circle(Vector2(21, -3), 3.0, Color("222222"))
	draw_rect(Rect2(150, -12, 3, 12), Color("444b55"))
	draw_circle(Vector2(151, -3), 3.0, Color("222222"))


## Painel de partidas (horários dos voos). Origem no chão, no meio do poste. Textos traduzidos
## (BOARD_*). O "AGORA" do Cairo pisca. Não espelha o texto com `flip_h`.
func _draw_departures_board() -> void:
	draw_set_transform(Vector2.ZERO)
	var font: Font = ThemeDB.fallback_font
	var amber := Color("ffb347")
	var size: int = 7
	# Poste e moldura
	draw_rect(Rect2(-2, -62, 4, 62), Color("3a3f4b"))
	draw_rect(Rect2(-12, -2, 24, 2), Color("3a3f4b"))
	draw_rect(Rect2(-66, -110, 132, 50), Color("8c979a"))
	draw_rect(Rect2(-64, -108, 128, 46), Color("10141c"))
	# Título
	draw_rect(Rect2(-64, -108, 128, 11), Color("2c3e50"))
	draw_string(font, Vector2(-60, -100), tr("BOARD_TITLE"), HORIZONTAL_ALIGNMENT_LEFT, 80, size, Color.WHITE)
	draw_string(font, Vector2(20, -100), tr("BOARD_GATE"), HORIZONTAL_ALIGNMENT_RIGHT, 40, size, Color.WHITE)
	# Voos: destino, situação, portão.
	var rows: Array = [
		["BOARD_CAIRO", "BOARD_NOW", "8", true],
		["BOARD_NORTH_POLE", "BOARD_10MIN", "7", false],
	]
	for i in rows.size():
		var y: float = -86.0 + i * 12.0
		var row: Array = rows[i]
		draw_rect(Rect2(-62, y - 8, 124, 10), Color("1a2230") if i % 2 == 0 else Color("141a26"))
		draw_string(font, Vector2(-60, y), tr(row[0]), HORIZONTAL_ALIGNMENT_LEFT, 62, size, amber)
		var blink: bool = row[3] and fmod(_time, 0.8) > 0.4
		var status_color: Color = Color("ff5a4a") if row[3] else Color("7bed9f")
		if not blink:
			draw_string(font, Vector2(2, y), tr(row[1]), HORIZONTAL_ALIGNMENT_LEFT, 44, size, status_color)
		draw_string(font, Vector2(20, y), row[2], HORIZONTAL_ALIGNMENT_RIGHT, 40, size, amber)
	# Luzinhas embaixo
	for x in range(-58, 60, 8):
		draw_rect(Rect2(x, -66, 2, 1), Color(1, 0.7, 0.3, 0.35))


## Porta simples na parede (só visual). Estilo em `door_style`; sem texto (ícones), para não precisar traduzir.
func _draw_door() -> void:
	var frame := Color("4b5263")
	draw_rect(Rect2(-14, -44, 28, 44), frame) # batente
	match door_style:
		DoorStyle.STAFF:
			var metal := Color("8e9aaf")
			draw_rect(Rect2(-12, -42, 24, 42), metal)
			draw_rect(Rect2(-12, -42, 24, 1), metal.lightened(0.2))
			draw_rect(Rect2(-12, -22, 24, 1), metal.darkened(0.15))
			draw_rect(Rect2(-6, -36, 12, 8), Color("f1c40f")) # placa "só funcionários"
			draw_rect(Rect2(-1, -35, 2, 4), Color("1e2430")) # "!"
			draw_rect(Rect2(-1, -30, 2, 1), Color("1e2430"))
			draw_rect(Rect2(6, -22, 4, 2), Color("d0d6e0")) # maçaneta (barra)
		DoorStyle.RESTROOM:
			var wood := Color("2e86ab")
			draw_rect(Rect2(-12, -42, 24, 42), wood)
			draw_rect(Rect2(-12, -42, 24, 1), wood.lightened(0.2))
			draw_rect(Rect2(-9, -38, 18, 10), Color("ecf0f1")) # placa
			# Homem (esquerda) e mulher (direita)
			var icon := Color("1e2430")
			draw_rect(Rect2(-6, -37, 2, 2), icon)
			draw_rect(Rect2(-7, -35, 4, 4), icon)
			draw_rect(Rect2(-7, -31, 1, 2), icon)
			draw_rect(Rect2(-4, -31, 1, 2), icon)
			draw_rect(Rect2(-1, -37, 1, 8), icon) # divisória
			draw_rect(Rect2(3, -37, 2, 2), icon)
			draw_rect(Rect2(3, -35, 2, 1), icon)
			draw_rect(Rect2(2, -34, 4, 3), icon) # vestido
			draw_rect(Rect2(3, -31, 1, 2), icon)
			draw_rect(Rect2(4, -31, 1, 2), icon)
			draw_rect(Rect2(7, -21, 2, 3), Color("d0d6e0")) # maçaneta
		DoorStyle.GLASS:
			draw_rect(Rect2(-12, -42, 24, 42), Color(0.66, 0.84, 0.94, 0.75))
			draw_line(Vector2(-8, -38), Vector2(-2, -44 + 12), Color(1, 1, 1, 0.5), 1.0) # reflexo
			draw_line(Vector2(-6, -30), Vector2(0, -36), Color(1, 1, 1, 0.35), 1.0)
			draw_rect(Rect2(6, -26, 2, 10), Color("d0d6e0")) # puxador
	if door_open:
		# Vão escuro e a folha aberta (vista de lado, fina) encostada no batente da direita.
		draw_rect(Rect2(-12, -42, 24, 42), Color("15181f"))
		draw_rect(Rect2(-12, -42, 24, 3), Color("0c0e12"))
		draw_rect(Rect2(10, -43, 5, 43), Color("8e9aaf") if door_style == DoorStyle.STAFF else (Color("2e86ab") if door_style == DoorStyle.RESTROOM else Color(0.66, 0.84, 0.94, 0.75)))
	draw_rect(Rect2(-14, -1, 28, 1), frame.darkened(0.3)) # soleira
