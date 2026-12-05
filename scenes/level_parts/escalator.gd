@tool
class_name Escalator
extends Conveyor
## Escada rolante (fase 2): rampa de 45° com chão próprio que leva o boneco junto (base `Conveyor`).
## Em cima dela a ladeira NÃO puxa o boneco (não escorrega). Parado, ele vai junto com a escada;
## andando a favor, soma as velocidades; contra, perde velocidade. Para descer mais rápido, só pulando.
## A origem é o pé da escada (embaixo, no chão). Cada degrau = 16 px (igual ao grid dos tiles).
## Leva de 1 a 3 pessoas (só desenho, não colidem com ninguém): sobem/descem no sentido da escada,
## andam um pouquinho ao chegar no fim e ficam paradas. Só começam a andar quando o boneco chega perto
## (`riders_start_distance`). Voltam ao começo (esperando de novo) quando o boneco morre.

enum Slope { RISES_RIGHT, RISES_LEFT }
enum Direction { UP, DOWN }

const STEP: float = 16.0
const PANEL_THICKNESS: float = 14.0 ## Espessura da lateral desenhada.
const RAIL_HEIGHT: float = 18.0     ## Altura do corrimão acima dos degraus.

## Quantos degraus de 16 px (a escada sobe `steps * 16` px e anda o mesmo tanto para o lado).
@export_range(2, 128) var steps: int = 8:
	set(value):
		steps = value
		_rebuild()
## Para que lado fica o topo da escada.
@export var slope: Slope = Slope.RISES_RIGHT:
	set(value):
		slope = value
		_rebuild()
## Para onde os degraus andam.
@export var direction: Direction = Direction.UP:
	set(value):
		direction = value
		queue_redraw()
## Velocidade da escada, em px/s ao longo da rampa.
@export var speed: float = 120.0:
	set(value):
		speed = value
		queue_redraw()
## Quantas pessoas usando a escada. -1 = sorteia de 1 a 3 (pelo nome do nó); 0 = ninguém.
@export_range(-1, 3) var people: int = -1:
	set(value):
		people = value
		_setup_riders()
## Muda o sorteio das pessoas (roupas, posições, quanto andam no fim).
@export var people_seed: int = 0:
	set(value):
		people_seed = value
		_setup_riders()
## Em manutenção: só desenho (sem colisão, não leva ninguém), degraus parados, sem gente
## e com faixas de bloqueio nas duas pontas.
@export var maintenance: bool = false:
	set(value):
		maintenance = value
		_setup_riders()
		queue_redraw()

## As pessoas só começam a andar com o boneco a até essa distância (px) da escada. 0 = andam desde o começo.
@export var riders_start_distance: float = 220.0

## Pessoas: {look, start, d (px andados na rampa), walked, walk_max}.
var _riders: Array[Dictionary] = []
var _riders_moving: bool = false ## O boneco já chegou perto (as pessoas estão andando).
var _player: Player


func _ready() -> void:
	super()
	_setup_riders()
	if Engine.is_editor_hint():
		renamed.connect(_setup_riders)
	else:
		_connect_player.call_deferred()
		if maintenance:
			set_solid(false)


func _connect_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.died.connect(_reset_riders)
	_player = player


## 1 = o topo fica à direita, -1 = à esquerda.
func side() -> float:
	return 1.0 if slope == Slope.RISES_RIGHT else -1.0


## Normal da superfície (para cima, para fora da rampa).
func surface_normal() -> Vector2:
	return Vector2(-side(), -1.0).normalized()


## Velocidade com que a escada leva o boneco (ao longo da rampa).
func carry_velocity() -> Vector2:
	var up_dir := Vector2(side(), -1.0).normalized()
	return up_dir * speed * (1.0 if direction == Direction.UP else -1.0)


func _length() -> float:
	return steps * STEP


func _top() -> Vector2:
	return Vector2(side() * _length(), -_length())


func _rebuild() -> void:
	if not is_inside_tree():
		return
	_make_shapes()
	var top: Vector2 = _top()
	var down := Vector2(0, BODY_THICKNESS)
	_body_shape.polygon = PackedVector2Array([Vector2.ZERO, top, top + down, down])
	# Faixa logo acima dos degraus: o boneco em pé nela está "na escada".
	var up := Vector2(0, -14)
	var below := Vector2(0, 4)
	_detector_shape.polygon = PackedVector2Array([up, top + up, top + below, below])
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if not Engine.is_editor_hint():
		_move_riders(delta)
	queue_redraw()


# --- Pessoas na escada (só desenho) ---

const RIDER_WALK_SPEED: float = 40.0


func _setup_riders() -> void:
	_riders.clear()
	if not is_inside_tree():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name)) + people_seed * 7919
	var count: int = people if people >= 0 else rng.randi_range(1, 3)
	if maintenance:
		count = 0
	var ramp: float = _length() * sqrt(2.0)
	# Espalhadas pela escada, com espaço entre elas.
	var slot: float = ramp / float(maxi(count, 1))
	for i in count:
		var start: float = slot * i + rng.randf_range(0.1, 0.6) * slot
		_riders.append({
			"look": AirportPerson.random_look(rng),
			"start": start,
			"d": start,
			"walked": 0.0,
			"walk_max": rng.randf_range(14.0, 40.0) + i * 14.0,
		})
	queue_redraw()


func _reset_riders() -> void:
	_riders_moving = false
	for r in _riders:
		r.d = r.start
		r.walked = 0.0


## Na rampa: anda com a escada (parado nos degraus). No fim: anda um pouco e para.
func _move_riders(delta: float) -> void:
	if not _riders_moving:
		if not _player_near():
			return
		_riders_moving = true
	var ramp: float = _length() * sqrt(2.0)
	for r in _riders:
		if r.d < ramp:
			r.d = minf(r.d + speed * delta, ramp)
		elif r.walked < r.walk_max:
			r.walked = minf(r.walked + RIDER_WALK_SPEED * delta, r.walk_max)


## Onde estão os pés da pessoa e para que lado ela vai. `d` conta a partir de onde ela entrou.
func _rider_feet(r: Dictionary) -> Vector2:
	var ramp: float = _length() * sqrt(2.0)
	var t: float = clampf(r.d / ramp, 0.0, 1.0)
	if direction == Direction.DOWN:
		t = 1.0 - t
	return _top() * t + Vector2(_rider_dir() * r.walked, 0.0)


## Lado para onde a pessoa sai da escada (1 = direita).
func _rider_dir() -> int:
	return int(side()) if direction == Direction.UP else -int(side())


func _draw_riders() -> void:
	var ramp: float = _length() * sqrt(2.0)
	for r in _riders:
		var walking: bool = r.d >= ramp and r.walked < r.walk_max
		AirportPerson.draw(self, _rider_feet(r).round(), r.look, _time, 1.0 if walking else 0.0, _rider_dir())


func _draw() -> void:
	var top: Vector2 = _top()
	var s: float = side()
	var panel := Vector2(0, PANEL_THICKNESS)
	# Lateral (metal escuro) embaixo dos degraus.
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO, top, top + panel, panel]), Color("3a4150"))
	draw_line(panel, top + panel, Color("262b35"), 1.0)
	# Faixa dos degraus.
	draw_colored_polygon(PackedVector2Array([Vector2.ZERO, top, top + Vector2(0, 4), Vector2(0, 4)]), Color("8a939c"))
	# Degraus andando: riscos a cada 8 px, deslizando no sentido da escada.
	var gap: float = 8.0
	var along: float = speed / sqrt(2.0) * (1.0 if direction == Direction.UP else -1.0)
	if maintenance:
		along = 0.0 # parada
	var shift: float = fposmod(_time * along, gap)
	var x: float = shift
	while x < _length():
		var p := Vector2(s * x, -x)
		draw_line(p + Vector2(0, -1), p + Vector2(0, 4), Color("2f3540"), 1.0)
		x += gap
	# Pessoas (atrás do corrimão).
	_draw_riders()
	# Corrimão (borracha preta) e as duas pontas arredondadas.
	var rail := Vector2(0, -RAIL_HEIGHT)
	draw_line(rail, top + rail, Color("1d1f24"), 3.0)
	draw_line(Vector2.ZERO, rail, Color("5b6478"), 2.0)
	draw_line(top, top + rail, Color("5b6478"), 2.0)
	draw_circle(rail, 2.5, Color("1d1f24"))
	draw_circle(top + rail, 2.5, Color("1d1f24"))
	if maintenance:
		_draw_barrier(Vector2.ZERO, s)
		_draw_barrier(top, -s)
		return
	# Setinha amarela no meio mostrando o sentido.
	var mid: Vector2 = top / 2.0 + Vector2(0, PANEL_THICKNESS / 2.0 + 2.0)
	var dir: Vector2 = carry_velocity().normalized()
	var perp := Vector2(-dir.y, dir.x)
	draw_line(mid - dir * 4.0 + perp * 3.0, mid + dir * 2.0, Color("ffd34d"), 1.0)
	draw_line(mid - dir * 4.0 - perp * 3.0, mid + dir * 2.0, Color("ffd34d"), 1.0)


## Em manutenção: cavalete listrado (amarelo e preto) na ponta, um pouco para fora da escada.
func _draw_barrier(at: Vector2, inward: float) -> void:
	var x: float = at.x - inward * 10.0
	var y: float = at.y
	var post := Color("5b6478")
	draw_rect(Rect2(x - 9, y - 14, 2, 14), post)
	draw_rect(Rect2(x + 7, y - 14, 2, 14), post)
	for i in 5:
		var c: Color = Color("f1c40f") if i % 2 == 0 else Color("1e2430")
		draw_colored_polygon(PackedVector2Array([Vector2(x - 10 + i * 4, y - 14), Vector2(x - 6 + i * 4, y - 14),
				Vector2(x - 8 + i * 4, y - 10), Vector2(x - 12 + i * 4, y - 10)]), c)



## O boneco está perto da escada? (Distância até o retângulo que ela ocupa.)
func _player_near() -> bool:
	if riders_start_distance <= 0.0:
		return true
	if _player == null:
		return false
	var rect := Rect2(global_position, Vector2.ZERO).expand(global_position + _top())
	var p: Vector2 = _player.global_position
	var dx: float = maxf(0.0, maxf(rect.position.x - p.x, p.x - rect.end.x))
	var dy: float = maxf(0.0, maxf(rect.position.y - p.y, p.y - rect.end.y))
	return dx <= riders_start_distance and dy <= riders_start_distance * 0.6
