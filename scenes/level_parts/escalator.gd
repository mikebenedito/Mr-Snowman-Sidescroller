@tool
class_name Escalator
extends StaticBody2D
## Escada rolante (fase 2): rampa de 45° com chão próprio que leva o boneco junto.
## Em cima dela a ladeira NÃO puxa o boneco (não escorrega). Parado, ele vai junto com a escada;
## andando a favor, soma as velocidades; contra, perde velocidade. Para descer mais rápido, só pulando.
## A origem é o pé da escada (embaixo, no chão). Cada degrau = 16 px (igual ao grid dos tiles).

enum Slope { RISES_RIGHT, RISES_LEFT }
enum Direction { UP, DOWN }

const STEP: float = 16.0
const BODY_THICKNESS: float = 8.0   ## Espessura da colisão, embaixo da superfície.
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

var _time: float = 0.0
var _body_shape: CollisionPolygon2D
var _detector: Area2D
var _detector_shape: CollisionPolygon2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_rebuild()
	if not Engine.is_editor_hint():
		_detector.body_entered.connect(_on_body_entered)
		_detector.body_exited.connect(_on_body_exited)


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


## Das escadas encostando em `body`, a que está sob os pés (chão com a mesma inclinação dela), ou null.
## Usado pelo Player e pelos perseguidores (Dog/Agent).
static func under_feet(body: CharacterBody2D, escalators: Array[Escalator]) -> Escalator:
	if escalators.is_empty() or not body.is_on_floor():
		return null
	var n: Vector2 = body.get_floor_normal()
	for escalator in escalators:
		if is_instance_valid(escalator) and n.dot(escalator.surface_normal()) > 0.97:
			return escalator
	return null


## Leva `body` junto com a escada por um quadro (chamar depois do move_and_slide()).
## É um movimento separado da velocidade do corpo: parado = só a escada leva;
## a favor = soma; contra = perde. Somar na `velocity` deixava resíduo e o corpo disparava.
func carry(body: CharacterBody2D, delta: float) -> void:
	body.move_and_collide(carry_velocity() * delta)
	body.apply_floor_snap()


## `false`: a escada vira só desenho (dá para atravessar) e não leva mais ninguém. Usado em eventos.
func set_solid(on: bool) -> void:
	collision_layer = 1 if on else 0
	if _detector == null:
		return
	if not on:
		for body in _detector.get_overlapping_bodies():
			_on_body_exited(body)
	_detector.set_deferred("monitoring", on)


func _length() -> float:
	return steps * STEP


func _top() -> Vector2:
	return Vector2(side() * _length(), -_length())


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _body_shape == null:
		_body_shape = CollisionPolygon2D.new()
		add_child(_body_shape)
		_detector = Area2D.new()
		_detector.collision_layer = 0
		_detector.collision_mask = 2 | 4 # Player + inimigos (agentes também são levados)
		_detector_shape = CollisionPolygon2D.new()
		_detector.add_child(_detector_shape)
		add_child(_detector)
	var top: Vector2 = _top()
	var down := Vector2(0, BODY_THICKNESS)
	_body_shape.polygon = PackedVector2Array([Vector2.ZERO, top, top + down, down])
	# Faixa logo acima dos degraus: o boneco em pé nela está "na escada".
	var up := Vector2(0, -14)
	var below := Vector2(0, 4)
	_detector_shape.polygon = PackedVector2Array([up, top + up, top + below, below])
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("enter_escalator"): # Player e perseguidores (Dog/Agent)
		body.enter_escalator(self)


func _on_body_exited(body: Node2D) -> void:
	if body.has_method("exit_escalator"):
		body.exit_escalator(self)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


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
	var shift: float = fposmod(_time * along, gap)
	var x: float = shift
	while x < _length():
		var p := Vector2(s * x, -x)
		draw_line(p + Vector2(0, -1), p + Vector2(0, 4), Color("2f3540"), 1.0)
		x += gap
	# Corrimão (borracha preta) e as duas pontas arredondadas.
	var rail := Vector2(0, -RAIL_HEIGHT)
	draw_line(rail, top + rail, Color("1d1f24"), 3.0)
	draw_line(Vector2.ZERO, rail, Color("5b6478"), 2.0)
	draw_line(top, top + rail, Color("5b6478"), 2.0)
	draw_circle(rail, 2.5, Color("1d1f24"))
	draw_circle(top + rail, 2.5, Color("1d1f24"))
	# Setinha amarela no meio mostrando o sentido.
	var mid: Vector2 = top / 2.0 + Vector2(0, PANEL_THICKNESS / 2.0 + 2.0)
	var dir: Vector2 = carry_velocity().normalized()
	var perp := Vector2(-dir.y, dir.x)
	draw_line(mid - dir * 4.0 + perp * 3.0, mid + dir * 2.0, Color("ffd34d"), 1.0)
	draw_line(mid - dir * 4.0 - perp * 3.0, mid + dir * 2.0, Color("ffd34d"), 1.0)
