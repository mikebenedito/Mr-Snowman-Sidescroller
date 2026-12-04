@tool
class_name Conveyor
extends StaticBody2D
## Base da escada rolante (`Escalator`) e da esteira de malas (`BaggageBelt`): chão próprio que leva
## quem está em cima (Player, Dog, Agent). Parado = é levado; a favor = soma; contra = perde.
## Cada tipo define a forma (`_rebuild`), a inclinação (`surface_normal`) e o empurrão (`carry_velocity`).
## Quem é levado tem `enter_escalator` / `exit_escalator` (nome antigo, vale para os dois).

const BODY_THICKNESS: float = 8.0 ## Espessura da colisão, embaixo da superfície.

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


## Normal da superfície (para cima, para fora). Cada tipo sobrescreve.
func surface_normal() -> Vector2:
	return Vector2.UP


## Velocidade com que leva quem está em cima. Cada tipo sobrescreve.
func carry_velocity() -> Vector2:
	return Vector2.ZERO


## Das esteiras/escadas encostando em `body`, a que está sob os pés (chão com a mesma inclinação), ou null.
## Usado pelo Player e pelos perseguidores (Dog/Agent).
static func under_feet(body: CharacterBody2D, conveyors: Array[Conveyor]) -> Conveyor:
	if conveyors.is_empty() or not body.is_on_floor():
		return null
	var n: Vector2 = body.get_floor_normal()
	for conveyor in conveyors:
		if is_instance_valid(conveyor) and n.dot(conveyor.surface_normal()) > 0.97:
			return conveyor
	return null


## Leva `body` junto por um quadro (chamar depois do move_and_slide()).
## É um movimento separado da velocidade do corpo: parado = só a esteira leva;
## a favor = soma; contra = perde. Somar na `velocity` deixava resíduo e o corpo disparava.
func carry(body: CharacterBody2D, delta: float) -> void:
	body.move_and_collide(carry_velocity() * delta)
	body.apply_floor_snap()


## `false`: vira só desenho (dá para atravessar) e não leva mais ninguém. Usado em eventos.
func set_solid(on: bool) -> void:
	collision_layer = 1 if on else 0
	if _detector == null:
		return
	if not on:
		for body in _detector.get_overlapping_bodies():
			_on_body_exited(body)
	_detector.set_deferred("monitoring", on)


## Recalcula a colisão e o desenho. Cada tipo sobrescreve (chamando `_make_shapes()` antes).
func _rebuild() -> void:
	pass


## Cria a colisão e o sensor de "quem está em cima" (uma vez só).
func _make_shapes() -> void:
	if _body_shape != null:
		return
	_body_shape = CollisionPolygon2D.new()
	add_child(_body_shape)
	_detector = Area2D.new()
	_detector.collision_layer = 0
	_detector.collision_mask = 2 | 4 # Player + inimigos (agentes e bichos também são levados)
	_detector_shape = CollisionPolygon2D.new()
	_detector.add_child(_detector_shape)
	add_child(_detector)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("enter_escalator"): # Player e perseguidores (Dog/Agent)
		body.enter_escalator(self)


func _on_body_exited(body: Node2D) -> void:
	if body.has_method("exit_escalator"):
		body.exit_escalator(self)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
