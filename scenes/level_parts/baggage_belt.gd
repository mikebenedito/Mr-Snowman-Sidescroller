@tool
class_name BaggageBelt
extends Conveyor
## Esteira de malas (fase 2): igual à escada rolante no movimento, só que reta (horizontal).
## Parado, ela leva o boneco; andando a favor, mais rápido; contra, mais devagar (base `Conveyor`).
## Malas em quantidade sorteada passam por ela (só desenho, não colidem): saem de uma ponta,
## andam com a esteira e somem na outra, recomeçando.
## A origem é a ponta ESQUERDA da esteira, no chão. A superfície fica no nível do chão.

enum Direction { RIGHT, LEFT }

const BLOCK: float = 16.0
const BAND_HEIGHT: float = 2.0 ## Quanto a borracha aparece acima do chão (fica quase no nível dele, onde o boneco pisa).

## Comprimento em blocos de 16 px.
@export_range(2, 256) var blocks: int = 12:
	set(value):
		blocks = value
		_rebuild()
		_setup_bags()
## Para onde a esteira anda.
@export var direction: Direction = Direction.RIGHT:
	set(value):
		direction = value
		queue_redraw()
## Velocidade em px/s.
@export var speed: float = 120.0:
	set(value):
		speed = value
		queue_redraw()
## Quantas malas passando. -1 = sorteia (pelo nome do nó, ~1 a cada 4 blocos); 0 = nenhuma.
@export_range(-1, 32) var bags: int = -1:
	set(value):
		bags = value
		_setup_bags()
## Muda o sorteio das malas (cores, tamanhos, espaços entre elas).
@export var bags_seed: int = 0:
	set(value):
		bags_seed = value
		_setup_bags()

## Malas: {x (distância desde a ponta de entrada), size, color, style_seed}.
var _bags: Array[Dictionary] = []


func _ready() -> void:
	super()
	_setup_bags()
	if Engine.is_editor_hint():
		renamed.connect(_setup_bags)


func _dir() -> float:
	return 1.0 if direction == Direction.RIGHT else -1.0


func _length() -> float:
	return blocks * BLOCK


func carry_velocity() -> Vector2:
	return Vector2(_dir() * speed, 0.0)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	_make_shapes()
	var w: float = _length()
	# Superfície no nível do chão (y = 0); a colisão fica embaixo, dentro do chão.
	_body_shape.polygon = PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, BODY_THICKNESS), Vector2(0, BODY_THICKNESS)])
	# Faixa logo acima: quem está em pé nela está "na esteira".
	_detector_shape.polygon = PackedVector2Array([Vector2(0, -14), Vector2(w, -14), Vector2(w, 4), Vector2(0, 4)])
	queue_redraw()


# --- Malas passando (só desenho) ---

func _setup_bags() -> void:
	_bags.clear()
	if not is_inside_tree():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name)) + bags_seed * 7919
	var w: float = _length()
	var count: int = bags if bags >= 0 else rng.randi_range(maxi(1, blocks / 6), maxi(1, blocks / 3))
	var slot: float = w / float(maxi(count, 1))
	for i in count:
		var size := Vector2(rng.randi_range(12, 22), rng.randi_range(8, 14))
		_bags.append({
			"x": slot * i + rng.randf_range(0.0, maxf(slot - size.x, 0.0)),
			"size": size,
			"color": Obstacle.LUGGAGE_COLORS[rng.randi() % Obstacle.LUGGAGE_COLORS.size()],
			"style_seed": rng.randi(),
			"standing": rng.randf() < 0.3, # mala em pé (mais alta que larga)
		})
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if not Engine.is_editor_hint():
		var w: float = _length()
		for b in _bags:
			b.x += speed * delta
			if b.x > w:
				b.x -= w + (b.size as Vector2).x # recomeça entrando pela outra ponta
	queue_redraw()


# --- Desenho ---

func _draw() -> void:
	var w: float = _length()
	var dir: float = _dir()
	# Base de metal (um pouco abaixo do chão aparece a lateral) e a borracha.
	draw_rect(Rect2(-3, -BAND_HEIGHT - 2, w + 6, BAND_HEIGHT + 10), Color("5b6478"))
	draw_rect(Rect2(0, -BAND_HEIGHT, w, BAND_HEIGHT + 3), Color("2b2f38"))
	# Placas da borracha andando: riscos a cada 8 px.
	var gap: float = 8.0
	var shift: float = fposmod(_time * speed * dir, gap)
	var x: float = shift
	while x < w:
		draw_rect(Rect2(x, -BAND_HEIGHT, 1, BAND_HEIGHT + 3), Color("454b57"))
		x += gap
	# Roletes nas pontas.
	for px in [0.0, w]:
		draw_circle(Vector2(px, 0.5), 3.0, Color("8c979a"))
		draw_circle(Vector2(px, 0.5), 1.0, Color("2b2f38"))
	# Malas (atrás das bordas, por cima da borracha).
	for b in _bags:
		_draw_bag_on_belt(b, w, dir)
	# Bocas com cortina de borracha nas duas pontas: as malas entram e saem por elas.
	for left in [0.0, w - 14.0]:
		draw_rect(Rect2(left - 1, -31, 16, 29), Color("3a3f4b"))
		draw_rect(Rect2(left - 1, -31, 16, 3), Color("5b6478"))
		for k in 5:
			var sway: float = round(sin(_time * 6.0 + k + left) * 0.6)
			draw_rect(Rect2(left + 1 + k * 3 + sway, -28, 2, 24), Color("1d1f24"))
	# Setinhas amarelas mostrando o sentido.
	var arrows: int = maxi(1, int(w / 96.0))
	for i in arrows:
		var ax: float = w * (i + 0.5) / arrows
		var tip := Vector2(ax + dir * 2.0, 6.0)
		draw_line(Vector2(ax - dir * 2.0, 4.5), tip, Color("ffd34d"), 1.0)
		draw_line(Vector2(ax - dir * 2.0, 7.5), tip, Color("ffd34d"), 1.0)


func _draw_bag_on_belt(b: Dictionary, w: float, dir: float) -> void:
	var size: Vector2 = b.size
	if b.standing:
		size = Vector2(size.y, size.x)
	# `x` conta a partir da ponta de entrada; a mala só aparece em cima da esteira.
	var left: float = b.x if dir > 0.0 else w - b.x - size.x
	var clip_left: float = maxf(left, 0.0)
	var clip_right: float = minf(left + size.x, w)
	if clip_right - clip_left < 2.0:
		return
	var r := Rect2(clip_left, -BAND_HEIGHT - size.y, clip_right - clip_left, size.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = b.style_seed
	Obstacle.draw_bag(self, r.abs(), b.color, rng)
	# Alça em cima (se a mala inteira está aparecendo).
	if clip_left == left and clip_right == left + size.x:
		draw_rect(Rect2(r.get_center().x - 2, r.position.y - 2, 4, 2), Color("2b2b2b"))
