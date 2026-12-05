@tool
class_name Npc
extends Node2D
## Personagem parado do cenário (carteiro, agentes da CIA, motorista, churrasqueiro, atendente do aeroporto).
## Desenho provisório até a Fase 6. Origem = nos pés.

enum Kind { MAILMAN, AGENT_JONES, AGENT_BROWN, DRIVER, GRILLER, ATTENDANT, AGENT_EXTRA }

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

@export_group("Churrasqueiro")
## Corre de um lado para o outro na fileira de churrasqueiras onde está, virando o hambúrguer de cada uma.
@export var run_along_grills: bool = false
@export var run_speed: float = 110.0
## A fala (SpeechLabel) só aparece com o boneco a até esta distância (px, na horizontal).
@export var speech_distance: float = 160.0

const GRILL_MAX_GAP := 40.0 ## Churrasqueiras mais separadas que isto não são da mesma fileira.
const SPATULA_REACH := 14.0
const TOSS_TIME := 0.9 ## Quanto tempo o hambúrguer fica no ar.
const TOSS_HEIGHT := 30.0
const TURN_PAUSE := 0.4 ## Parada em cada ponta da fileira.
const SPEECH_HEIGHT := 200.0 ## Distância vertical máxima para a fala (o boneco em outra linha do mapa não conta).
const SPEECH_FADE_TIME := 0.2
const SPEECH_COUNT := 8 ## Falas no CSV: GRILLER_1, GRILLER_2... (ao criar outra, aumentar aqui).

var _time: float = 0.0
var _grills: Array[Vector2] = [] ## Fileira, da esquerda para a direita.
var _tosses: Array[float] = [] ## Tempo que falta para o hambúrguer de cada churrasqueira cair.
var _pause: float = 0.0

## Última fala sorteada (de todos os churrasqueiros), para não repetir em seguida.
static var _last_speech: int = 0

@onready var _speech: Label = get_node_or_null("SpeechLabel")


func _ready() -> void:
	# No editor ele fica parado (senão a posição mudaria na cena salva).
	if run_along_grills and not Engine.is_editor_hint():
		_find_grills()
	if _speech and not Engine.is_editor_hint():
		_speech.modulate.a = 0.0


func _process(delta: float) -> void:
	if walking or kind == Kind.GRILLER:
		_time += delta
		queue_redraw()
	if not _grills.is_empty():
		_run_along_grills(delta)
	if _speech and not Engine.is_editor_hint():
		var target: float = 1.0 if _player_is_near() else 0.0
		if target > 0.0 and _speech.modulate.a == 0.0:
			_pick_speech()
		_speech.modulate.a = move_toward(_speech.modulate.a, target, delta / SPEECH_FADE_TIME)


## Sorteia uma fala diferente da última (cada vez que o boneco chega perto).
func _pick_speech() -> void:
	var line: int = randi_range(1, SPEECH_COUNT)
	if line == _last_speech:
		line = line % SPEECH_COUNT + 1
	_last_speech = line
	_speech.text = "GRILLER_%d" % line


func _player_is_near() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return false
	var distance: Vector2 = (player.global_position - global_position).abs()
	return distance.x <= speech_distance and distance.y <= SPEECH_HEIGHT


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
		Kind.AGENT_EXTRA:
			agent = true
			skin = Color("e0ac69")
			hair = Color("b5651d") # ruivo
		Kind.DRIVER:
			skin = Color("8d5524")
			shirt = Color("2c7a4a")
			cap = Color("2c7a4a")
		Kind.GRILLER:
			shirt = Color("c0392b")
			pants = Color("4a6a8a")
		Kind.ATTENDANT:
			skin = Color("e0ac69")
			hair = Color("2b1a10")
			shirt = Color("8e44ad")
			pants = Color("2b2b2b")
	if agent:
		shirt = Color("15171c")
		pants = Color("15171c")

	var f: int = facing
	var step: float = round(sin(_time * 12.0) * 2.0) if walking else 0.0
	if not _grills.is_empty() and _pause <= 0.0:
		step = round(sin(_time * 24.0) * 3.0)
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
	if kind == Kind.GRILLER:
		# Avental
		draw_rect(Rect2(-3, -17, 6, 11), Color("f4f4f4"))
		draw_rect(Rect2(-4, -13, 8, 1), Color("d0d4d8"))
		if _grills.is_empty():
			_draw_grilling(shirt, skin)
		else:
			_draw_running_grill(shirt, skin)
	else:
		draw_rect(Rect2(3 * f - 1, -18, 2, 7), shirt.lightened(0.1)) # braço
	# Sorvete
	if holding_ice_cream:
		draw_colored_polygon(PackedVector2Array([Vector2(4 * f - 2, -14), Vector2(4 * f + 2, -14), Vector2(4 * f, -10)]), Color("d9a35b"))
		draw_circle(Vector2(4 * f, -15), 2.0, Color("ff8fb1"))
	# Cabeça
	draw_rect(Rect2(-3, -26, 6, 7), skin)
	draw_rect(Rect2(-3, -27, 6, 2), hair)
	draw_rect(Rect2(f - 1 + f, -24, 1, 1), Color("1e2430"))
	if agent:
		draw_rect(Rect2(-3 if f < 0 else 0, -24, 3, 1), Color("1e2430")) # óculos escuros
	if kind == Kind.GRILLER:
		# Chapéu de cozinheiro
		draw_rect(Rect2(-3, -30, 6, 4), Color("f4f4f4"))
		draw_rect(Rect2(-4, -33, 8, 4), Color.WHITE)
	if cap.a > 0.0:
		draw_rect(Rect2(-4, -28, 8, 2), cap)
		draw_rect(Rect2(f * 3 - 1, -27, 3, 1), cap.darkened(0.3))


## Churrasqueiro: braço com espátula que vira o hambúrguer de tempos em tempos.
## O hambúrguer fica 16 px à frente dele: é a distância até o meio da churrasqueira.
func _draw_grilling(shirt: Color, skin: Color) -> void:
	var flip: float = clampf(fmod(_time, 2.4) / 0.7, 0.0, 1.0) # 0 a 1 enquanto o hambúrguer voa; depois espera
	var height: float = sin(flip * PI)
	var lift: float = round(sin(clampf(flip * 2.0, 0.0, 1.0) * PI) * 3.0)
	_draw_spatula(shirt, skin, lift)
	_draw_burger(Vector2(16 * facing, -18.0 - round(height * 14.0)), flip * TAU)


## Churrasqueiro corredor: um hambúrguer em cada churrasqueira da fileira; os já virados estão no ar.
func _draw_running_grill(shirt: Color, skin: Color) -> void:
	var lift: float = 0.0 if _pause > 0.0 else round(absf(sin(_time * 12.0)) * 4.0)
	_draw_spatula(shirt, skin, lift)
	for i in _grills.size():
		var t: float = 1.0 - _tosses[i] / TOSS_TIME # 0 = acabou de ser virado, 1 = na grelha
		var height: float = round(sin(t * PI) * TOSS_HEIGHT)
		_draw_burger(_grills[i] - global_position + Vector2(0, -18.0 - height), t * TAU * 2.0)


func _draw_spatula(shirt: Color, skin: Color, lift: float) -> void:
	var f: int = facing
	draw_line(Vector2(3 * f, -17), Vector2(8 * f, -16 - lift), shirt.lightened(0.15), 2.0)
	draw_rect(Rect2(8 * f - 1, -17 - lift, 2, 2), skin)
	draw_line(Vector2(9 * f, -16 - lift), Vector2(SPATULA_REACH * f, -17 - lift), Color("9aa3a8"), 1.0)


func _draw_burger(pos: Vector2, angle: float) -> void:
	draw_set_transform(pos, angle)
	draw_rect(Rect2(-4, -1, 8, 3), Color("5a2d18"))
	draw_rect(Rect2(-4, -1, 8, 1), Color("7d4426"))
	draw_set_transform(Vector2.ZERO)


## Acha a fileira de churrasqueiras em volta dele (mesma altura, uma perto da outra).
func _find_grills() -> void:
	var level: Node = owner if owner else get_parent()
	var all: Array[Vector2] = []
	for node in level.find_children("*", "", true, false):
		if node is Obstacle and node.kind == Obstacle.Kind.GRILL \
				and absf(node.global_position.y - global_position.y) <= 16.0:
			all.append(node.global_position)
	if all.is_empty():
		return
	all.sort()
	var nearest: int = 0
	for i in all.size():
		if absf(all[i].x - global_position.x) < absf(all[nearest].x - global_position.x):
			nearest = i
	var first: int = nearest
	while first > 0 and all[first].x - all[first - 1].x <= GRILL_MAX_GAP:
		first -= 1
	var last: int = nearest
	while last < all.size() - 1 and all[last + 1].x - all[last].x <= GRILL_MAX_GAP:
		last += 1
	_grills = all.slice(first, last + 1)
	_tosses.resize(_grills.size())
	_tosses.fill(0.0)


func _run_along_grills(delta: float) -> void:
	for i in _tosses.size():
		_tosses[i] = maxf(_tosses[i] - delta, 0.0)
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0:
			facing = -facing
		return
	var old_tip: float = global_position.x + SPATULA_REACH * facing
	global_position.x += run_speed * facing * delta
	var new_tip: float = global_position.x + SPATULA_REACH * facing
	# A espátula passou por uma churrasqueira: o hambúrguer dela voa.
	for i in _grills.size():
		var x: float = _grills[i].x
		if x > minf(old_tip, new_tip) and x <= maxf(old_tip, new_tip):
			_tosses[i] = TOSS_TIME
	var end: float = _grills.back().x if facing > 0 else _grills.front().x
	if (end - global_position.x) * facing <= 8.0:
		_pause = TURN_PAUSE
