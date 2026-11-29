class_name Dog
extends CharacterBody2D
## Cachorro: fica esperando até o Mr Snowman passar do marcador de início,
## aí persegue e morde. Não pode ser vencido — para de perseguir quando chega
## no marcador de fim (ex.: uma cerca). Pula obstáculos e buracos sozinho.
## Se o Mr Snowman morrer, o cachorro volta para onde começou.

enum State { WAITING, CHASING, STOPPED }

## Quando o Mr Snowman passar deste ponto (posição x), o cachorro começa a correr.
## Se ficar vazio, começa quando o boneco chegar perto (activation_distance).
@export var start_marker: Node2D
## O cachorro não passa deste ponto (posição x). Ex.: a cerca.
@export var stop_marker: Node2D
@export var activation_distance: float = 250.0
@export var run_speed: float = 200.0 ## Mais rápido que a velocidade base do boneco (150).
@export var acceleration: float = 800.0
@export var jump_velocity: float = -360.0
@export var gravity: float = 1000.0
@export var pause_after_bite: float = 0.6 ## Segundos parado depois de morder.
@export var hidden_until_start: bool = false ## Fica invisível enquanto espera (aparece "do nada" correndo).
@export var death_y: float = 1200.0 ## Se cair abaixo disso (buraco), volta para o início.

var state: State = State.WAITING
var facing: int = 1

var _start_position: Vector2
var _pause_timer: float = 0.0
var _player: Player

@onready var visual: Node2D = $Visual
@onready var bite: Hazard = $Bite
@onready var wall_check: RayCast2D = $WallCheck
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var bark_label: Label = $BarkLabel


func _ready() -> void:
	_start_position = global_position
	bite.hit.connect(_on_bite_hit)
	_find_player.call_deferred()


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player:
		_player.died.connect(reset)


## Volta para o começo, esperando de novo.
func reset() -> void:
	global_position = _start_position
	velocity = Vector2.ZERO
	state = State.WAITING
	_pause_timer = 0.0
	bark_label.visible = false


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 600.0)

	match state:
		State.WAITING:
			velocity.x = 0.0
			if _should_start():
				state = State.CHASING
		State.CHASING:
			_chase(delta)
		State.STOPPED:
			velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
			facing = int(signf(_player.global_position.x - global_position.x)) if absf(_player.global_position.x - global_position.x) > 4.0 else facing

	move_and_slide()

	if global_position.y > death_y:
		reset()

	var waiting: bool = state == State.WAITING
	visible = not (waiting and hidden_until_start)
	bite.enabled = not waiting
	visual.scale.x = facing
	visual.set("running", absf(velocity.x) > 10.0)
	visual.set("sitting", state == State.WAITING)


func _should_start() -> bool:
	if start_marker:
		return _player.global_position.x >= start_marker.global_position.x
	return global_position.distance_to(_player.global_position) <= activation_distance


func _chase(delta: float) -> void:
	if _pause_timer > 0.0:
		_pause_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		return

	var dx: float = _player.global_position.x - global_position.x
	var dir: int = int(signf(dx)) if absf(dx) > 4.0 else 0
	if dir != 0:
		facing = dir
	velocity.x = move_toward(velocity.x, dir * run_speed, acceleration * delta)

	if _reached_stop():
		state = State.STOPPED
		global_position.x = stop_marker.global_position.x
		velocity.x = 0.0
		bark_label.visible = true
		return

	# Pula obstáculos (parede na frente) e buracos (sem chão na frente).
	if is_on_floor() and dir != 0:
		wall_check.target_position.x = absf(wall_check.target_position.x) * facing
		ledge_check.position.x = absf(ledge_check.position.x) * facing
		wall_check.force_raycast_update()
		ledge_check.force_raycast_update()
		if wall_check.is_colliding() or not ledge_check.is_colliding():
			velocity.y = jump_velocity


func _reached_stop() -> bool:
	if stop_marker == null:
		return false
	var stop_x: float = stop_marker.global_position.x
	if _start_position.x < stop_x:
		return global_position.x >= stop_x
	return global_position.x <= stop_x


func _on_bite_hit(_p: Player) -> void:
	_pause_timer = pause_after_bite
