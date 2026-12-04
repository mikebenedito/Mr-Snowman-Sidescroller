@tool
class_name Janitor
extends Node2D
## Zelador do aeroporto passando o mop (ou varrendo com a vassoura) no chão. Só cenário: não colide com o boneco.
## O balde (Obstacle BUCKET, filho na cena janitor.tscn) é um obstáculo que dá para atropelar.
## Deixa uma mancha de piso molhado onde passa o mop. Origem = nos pés.

@export var facing: int = 1: ## 1 = olha para a direita (mop na frente dele), -1 = esquerda.
	set(value):
		facing = 1 if value >= 0 else -1
		queue_redraw()
## Anda devagar de um lado para o outro enquanto passa o mop (px para a direita). 0 = fica no lugar.
@export var walk_range: float = 0.0
@export var walk_speed: float = 14.0
## Mop (deixa o chão molhado; a cena janitor.tscn tem o balde) ou vassoura (janitor_broom.tscn, sem balde).
@export var broom: bool = false:
	set(value):
		broom = value
		queue_redraw()
## Desligado: fica parado segurando a ferramenta (ex.: falando numa cena).
@export var working: bool = true
@export var skin: Color = Color("c68642"):
	set(value):
		skin = value
		queue_redraw()

const UNIFORM := Color("4a6fa5")
const UNIFORM_DARK := Color("34507a")
const MOP_STICK := Color("b08a5a")
const MOP_HEAD := Color("e8e2cf")
const WET := Color(0.55, 0.8, 1.0, 0.35)

var _time: float = 0.0
var _offset: float = 0.0
var _walk_dir: int = 1


func _process(delta: float) -> void:
	_time += delta
	if working and walk_range > 0.0 and not Engine.is_editor_hint():
		_offset += _walk_dir * walk_speed * delta
		if _offset >= walk_range or _offset <= 0.0:
			_offset = clampf(_offset, 0.0, walk_range)
			_walk_dir = -_walk_dir
	queue_redraw()


func _draw() -> void:
	var x: float = _offset
	var f: float = float(facing)
	var walks: bool = working and walk_range > 0.0 and not Engine.is_editor_hint()
	if walks:
		f = float(_walk_dir)
	var motion: float = sin(_time * 5.0) if working else 0.0
	if not broom:
		# Piso molhado: mancha comprida no chão por onde o mop passou.
		var wet_from: float = minf(0.0, _offset) - 10.0
		var wet_to: float = maxf(walk_range if walk_range > 0.0 else 0.0, _offset) + 26.0
		if facing < 0 and walk_range <= 0.0:
			wet_from = -26.0
			wet_to = 10.0
		draw_rect(Rect2(wet_from, -1, wet_to - wet_from, 2), WET)
		for i in 4:
			var sx: float = wet_from + 6.0 + i * (wet_to - wet_from - 12.0) / 3.0
			draw_rect(Rect2(sx, -2, 3, 1), Color(1, 1, 1, 0.35 + 0.25 * sin(_time * 3.0 + i)))

	var hands := Vector2(x + f * 5.0, -15.0)
	if broom:
		# Vassoura: cabo comprido e cerdas que varrem para a frente (com poeirinha).
		var sweep: float = round(motion * 5.0)
		var head := Vector2(x + f * (13.0 + sweep), -1.0)
		if not working:
			head = Vector2(x + f * 7.0, -1.0) # em pé, segurando a vassoura do lado
		draw_line(hands + Vector2(0, -6), head + Vector2(0, -3), MOP_STICK, 1.0)
		draw_colored_polygon(PackedVector2Array([head + Vector2(-3, -4), head + Vector2(3, -4),
				head + Vector2(5, 1), head + Vector2(-5, 1)]), Color("c9a24a"))
		draw_rect(Rect2(head.x - 3, head.y - 5, 6, 1), Color("8e5a2a"))
		if working and motion > 0.6:
			draw_rect(Rect2(head.x + f * 6.0, -3, 1, 1), Color(0.8, 0.75, 0.65, 0.7))
			draw_rect(Rect2(head.x + f * 8.0, -5, 1, 1), Color(0.8, 0.75, 0.65, 0.5))
	else:
		# Mop: o cabo vai das mãos até a cabeça do mop, que vai e volta no chão.
		var swing: float = round(motion * 7.0)
		var head := Vector2(x + f * (16.0 + swing), -2.0)
		draw_line(hands + Vector2(0, -5), head, MOP_STICK, 1.0)
		draw_rect(Rect2(head.x - 5, head.y - 1, 10, 3), MOP_HEAD)
		for i in 4:
			draw_rect(Rect2(head.x - 5 + i * 3, head.y + 1, 1, 1), MOP_HEAD.darkened(0.2))

	# Corpo (macacão), inclinado para a frente acompanhando a ferramenta.
	var lean: float = round(f * (1.0 + motion)) if working else 0.0
	var step: float = 0.0
	if walks:
		step = round(sin(_time * 6.0))
	draw_rect(Rect2(x - 3 + step, -9, 2, 9), UNIFORM_DARK) # pernas
	draw_rect(Rect2(x + 1 - step, -9, 2, 9), UNIFORM_DARK)
	draw_rect(Rect2(x - 3 + step, -1, 3, 1), Color("2b2b2b")) # sapatos
	draw_rect(Rect2(x + 1 - step, -1, 3, 1), Color("2b2b2b"))
	draw_rect(Rect2(x - 4 + lean, -20, 8, 12), UNIFORM)
	draw_rect(Rect2(x - 3 + lean, -19, 6, 4), UNIFORM.lightened(0.15)) # peitilho
	draw_rect(Rect2(x - 1 + lean, -18, 2, 1), Color("f1c40f")) # crachá
	# Braços até o cabo
	draw_line(Vector2(x + lean, -18), hands, UNIFORM, 2.0)
	draw_rect(Rect2(hands.x - 1, hands.y - 1, 2, 2), skin)
	# Cabeça, boné e bigode
	var hx: float = x - 3 + lean
	draw_rect(Rect2(hx, -27, 6, 7), skin)
	draw_rect(Rect2(hx, -28, 6, 2), UNIFORM_DARK)
	draw_rect(Rect2(hx + (4.0 if f > 0 else -2.0), -27, 4, 1), UNIFORM_DARK) # aba
	draw_rect(Rect2(hx + (3.0 if f > 0 else 0.0), -24, 1, 1), Color("1e2430")) # olho
	draw_rect(Rect2(hx + (2.0 if f > 0 else 1.0), -22, 3, 1), Color("5a3a22")) # bigode
