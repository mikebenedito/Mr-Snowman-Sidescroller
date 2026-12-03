@tool
class_name Crowd
extends Area2D
## Multidão do aeroporto (fase 2): dá para passar no meio, mas o boneco anda devagar
## (perde a velocidade de corrida). Dá para pular por cima ou passar de dash.
## Pessoas com roupa/cabelo/acessório sorteados (pelo nome do nó + `seed_value`).
## Com o boneco perto, alguém comenta ("Nossa, mas que demora..."): só a multidão mais perto fala.
## Desenho provisório até a Fase 6. Origem (0, 0) = no chão, no meio da multidão.

const HEIGHT := 28.0
const SPEECH_COUNT := 10 ## Falas no CSV: CROWD_1, CROWD_2... (ao criar outra, aumentar aqui).
const SPEECH_HEIGHT := 120.0 ## Distância vertical máxima para falar.
const SPEECH_FADE_TIME := 0.2

## Largura da multidão (px). Cabe mais ou menos uma pessoa a cada 9 px.
@export var width: float = 64.0:
	set(value):
		width = maxf(value, 16.0)
		_update_shape()
		queue_redraw()
## Velocidade máxima no meio do povo (a base do boneco é 150).
@export var max_speed: float = 90.0
## Sorteio das pessoas (mude para trocar a "cara" da multidão).
@export var seed_value: int = 1:
	set(value):
		seed_value = value
		queue_redraw()
## Alguém da multidão comenta quando o boneco chega perto.
@export var comments: bool = true
## Distância (além da borda da multidão) em que o comentário aparece.
@export var speech_distance: float = 100.0

static var _last_speech: int = 0

var _time: float = 0.0
var _shape: CollisionShape2D
var _speech: Label


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 | 4 # Player + inimigos (os agentes também ficam lentos no meio do povo)
	_update_shape()
	if Engine.is_editor_hint():
		renamed.connect(queue_redraw) # o sorteio usa o nome
	else:
		add_to_group("crowd")
		_make_speech()


func _update_shape() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.shape = RectangleShape2D.new()
		add_child(_shape)
	(_shape.shape as RectangleShape2D).size = Vector2(width, HEIGHT)
	_shape.position = Vector2(0, -HEIGHT / 2.0)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for body in get_overlapping_bodies():
		if body is Player:
			(body as Player).limit_speed(max_speed)
		elif body is Chaser:
			(body as Chaser).limit_speed(max_speed)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _speech:
		_update_speech(delta)


# --- Comentários do povo ("Nossa, mas que demora...") ---

## Cria o texto em cima da multidão (só no jogo).
func _make_speech() -> void:
	_speech = Label.new()
	_speech.add_theme_font_size_override("font_size", 8)
	_speech.add_theme_color_override("font_color", Color("fdf6e3"))
	_speech.add_theme_color_override("font_outline_color", Color("1e2430"))
	_speech.add_theme_constant_override("outline_size", 3)
	_speech.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech.size = Vector2(200, 12)
	_speech.modulate.a = 0.0
	_speech.z_index = 5
	add_child(_speech)


## Só a multidão mais perto do boneco fala (senão as vizinhas falariam todas juntas).
func _update_speech(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var target: float = 0.0
	if player and comments and _is_closest_crowd(player):
		var d: Vector2 = (player.global_position - global_position).abs()
		if d.x <= width / 2.0 + speech_distance and d.y <= SPEECH_HEIGHT:
			target = 1.0
	if target > 0.0 and _speech.modulate.a == 0.0:
		_pick_speech()
	_speech.modulate.a = move_toward(_speech.modulate.a, target, delta / SPEECH_FADE_TIME)


func _is_closest_crowd(player: Node2D) -> bool:
	var mine: float = player.global_position.distance_squared_to(global_position)
	for other in get_tree().get_nodes_in_group("crowd"):
		if other != self and (other as Crowd).comments \
				and player.global_position.distance_squared_to((other as Node2D).global_position) < mine:
			return false
	return true


## Sorteia uma fala diferente da última e põe em cima de uma pessoa qualquer.
func _pick_speech() -> void:
	var line: int = randi_range(1, SPEECH_COUNT)
	if line == _last_speech:
		line = line % SPEECH_COUNT + 1
	_last_speech = line
	_speech.text = "CROWD_%d" % line
	var x: float = randf_range(-width / 2.0 + 6.0, width / 2.0 - 6.0)
	_speech.position = Vector2(round(x) - _speech.size.x / 2.0, -HEIGHT - 22.0)


# --- Desenho ---

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name)) + seed_value
	var count: int = maxi(int(width / 9.0), 2)
	for i in count:
		var x: float = -width / 2.0 + 4.0 + (width - 8.0) * i / maxf(count - 1, 1)
		x += round(rng.randf_range(-1.5, 1.5))
		_draw_person(x, rng)


## Uma pessoa em pé (andando no lugar), com roupa, cabelo e acessório sorteados.
func _draw_person(x: float, rng: RandomNumberGenerator) -> void:
	var shirt: Color = Obstacle.CLOTH_COLORS[rng.randi() % Obstacle.CLOTH_COLORS.size()]
	var pants: Color = Obstacle.PANTS_COLORS[rng.randi() % Obstacle.PANTS_COLORS.size()]
	var skin: Color = Obstacle.SKIN_TONES[rng.randi() % Obstacle.SKIN_TONES.size()]
	var hair: Color = Obstacle.HAIR_COLORS[rng.randi() % Obstacle.HAIR_COLORS.size()]
	var hair_style: int = rng.randi() % 4 # 0 curto, 1 comprido, 2 careca, 3 boné
	var extra: int = rng.randi() % 6 # 0-1 nada, 2 mala de mão, 3 mochila, 4 celular, 5 criança
	var tall: float = rng.randf_range(0.0, 4.0)
	if extra == 5:
		tall = -6.0 # criança: mais baixinha
	var phase: float = rng.randf() * TAU
	var step: float = round(sin(_time * 8.0 + phase) * 1.0)
	var bob: float = round(absf(sin(_time * 4.0 + phase)))
	var top: float = -26.0 - tall + bob
	var leg_top: float = -9.0 if extra != 5 else -6.0
	# Pernas
	draw_rect(Rect2(x - 3 + step, leg_top, 2, -leg_top), pants)
	draw_rect(Rect2(x + 1 - step, leg_top, 2, -leg_top), pants)
	# Corpo
	if extra == 3: # mochila (atrás)
		draw_rect(Rect2(x - 6, top + 8, 3, 7), Obstacle.LUGGAGE_COLORS[rng.randi() % Obstacle.LUGGAGE_COLORS.size()])
	draw_rect(Rect2(x - 4, top + 7, 8, leg_top - top - 7), shirt)
	draw_rect(Rect2(x - 4, top + 7, 8, 1), shirt.lightened(0.2))
	# Cabeça e cabelo
	draw_rect(Rect2(x - 3, top, 6, 7), skin)
	match hair_style:
		0:
			draw_rect(Rect2(x - 3, top - 1, 6, 2), hair)
		1:
			draw_rect(Rect2(x - 3, top - 1, 6, 2), hair)
			draw_rect(Rect2(x - 4, top, 2, 8), hair)
			draw_rect(Rect2(x + 2, top, 2, 8), hair)
		3:
			var cap: Color = Obstacle.CLOTH_COLORS[rng.randi() % Obstacle.CLOTH_COLORS.size()]
			draw_rect(Rect2(x - 3, top - 2, 6, 3), cap)
			draw_rect(Rect2(x + 2, top, 3, 1), cap)
	# Acessórios
	match extra:
		2: # mala de mão
			var bag: Color = Obstacle.LUGGAGE_COLORS[rng.randi() % Obstacle.LUGGAGE_COLORS.size()]
			draw_rect(Rect2(x + 4, -12, 5, 7), bag)
			draw_rect(Rect2(x + 6, -14, 1, 2), Color("2b2b2b"))
		4: # celular na mão (brilho da tela)
			draw_rect(Rect2(x + 1, top + 9, 2, 3), Color("1e2430"))
			draw_rect(Rect2(x + 1, top + 9, 2, 1), Color("74b9ff"))
