class_name Dog
extends Chaser
## Cachorro: fica esperando até o Mr Snowman passar do marcador de início,
## aí persegue e morde. Não pode ser vencido — para de perseguir quando chega
## no marcador de fim (ex.: uma cerca). Pula obstáculos e buracos pequenos sozinho.
## - Com `follow_up_platforms` ligado, também SOBE atrás do boneco: guarda onde ele pisou
##   ("pegadas") e pula de plataforma em plataforma pelo mesmo caminho. Nesse modo o
##   `stop_marker` pode ficar em cima de uma plataforma: o cachorro para ao pisar nela.
## - Se cair num buraco, reaparece atrás do Mr Snowman e continua perseguindo.
## - Se o Mr Snowman morrer, o cachorro volta para onde começou e espera de novo.
## - Multidão e escada rolante: regras comuns em `Chaser` (base também do Agent).
## - Com `chase_area` (ex.: o duto do rato), só persegue com o boneco DENTRO da área; ele saiu,
##   o bicho volta para o lugar dele e espera (os marcadores de início/fim não valem).

enum State { WAITING, CHASING, STOPPED }

## Quando o Mr Snowman passar deste ponto (posição x), o cachorro começa a correr.
## Se ficar vazio, começa quando o boneco passar pelo próprio cachorro (no sentido da perseguição).
@export var start_marker: Node2D
## O cachorro não passa deste ponto (posição x). Ex.: a cerca.
@export var stop_marker: Node2D
@export var start_delay: float = 0.5 ## Segundos depois de o boneco passar até o cachorro começar a correr.
## Só conta como "passou" se o boneco estiver até essa distância na vertical
## (para não disparar quando ele passa numa linha de cima/de baixo do zigue-zague).
@export var notice_height: float = 150.0
## Se o boneco ficar mais longe que isso na vertical (foi para outra linha do zigue-zague),
## o cachorro desiste e volta para onde começou. Evita cachorro "caindo do céu" em outra linha.
@export var give_up_height: float = 400.0
@export var run_speed: float = 200.0 ## Mais rápido que a velocidade base do boneco (150).
@export var acceleration: float = 800.0
@export var jump_velocity: float = -360.0
@export var gravity: float = 1000.0
@export var pause_after_bite: float = 0.6 ## Segundos parado depois de morder.
@export var hidden_until_start: bool = false ## Fica invisível enquanto espera (aparece "do nada" correndo).
@export var respawn_distance: float = 280.0 ## Distância atrás do jogador onde o cachorro reaparece.
@export var respawn_delay: float = 1.2 ## Segundos parado depois de reaparecer (vantagem para o jogador).

@export_group("Subir plataformas")
## Liga: o cachorro segue o boneco para cima, pulando nas plataformas onde ele pisou.
@export var follow_up_platforms: bool = false
## Distância horizontal máxima para pular até a próxima plataforma.
@export var climb_jump_reach: float = 110.0
## Folga em cima da plataforma no pulo (px acima dela no ponto mais alto).
@export var climb_jump_clearance: float = 24.0
@export_group("")

@export_group("Território")
## Área (Area2D, máscara do Player) onde o bicho mora. Vazio = persegue normal (marcadores).
@export var chase_area: Area2D
@export_group("")

var state: State = State.WAITING
var facing: int = 1

## Lugares onde o boneco pisou (aterrissou) desde que o cachorro foi ativado, em ordem.
var _footholds: Array[Vector2] = []
var _player_was_on_floor: bool = true
## Em um pulo calculado para uma plataforma (não mexe no x até aterrissar).
var _climb_jumping: bool = false

var _start_position: Vector2
var _start_timer: float = -1.0 ## -1 = o boneco ainda não passou; senão, conta até start_delay.
var _pause_timer: float = 0.0
var _player: Player

@onready var visual: Node2D = $Visual
@onready var bite: Hazard = $Bite
@onready var wall_check: RayCast2D = $WallCheck
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var bark_label: Label = $BarkLabel


func _ready() -> void:
	_start_position = global_position
	facing = int(_chase_direction())
	bite.hit.connect(_on_bite_hit)
	_find_player.call_deferred()


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player:
		_player.died.connect(_on_player_died)


## Volta para o começo, esperando de novo.
func reset() -> void:
	global_position = _start_position
	velocity = Vector2.ZERO
	state = State.WAITING
	_pause_timer = 0.0
	_start_timer = -1.0
	_footholds.clear()
	_climb_jumping = false
	visible = true
	bark_label.visible = false
	facing = int(_chase_direction())


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 600.0)
	elif _climb_jumping and velocity.y >= 0.0:
		_climb_jumping = false
	_record_footholds()

	match state:
		State.WAITING:
			velocity.x = 0.0
			if _start_timer < 0.0 and _should_start():
				_start_timer = 0.0
			if _start_timer >= 0.0:
				_start_timer += delta
				if _start_timer >= start_delay:
					state = State.CHASING
		State.CHASING:
			if absf(_player.global_position.y - global_position.y) > give_up_height:
				reset()
			else:
				_chase(delta)
		State.STOPPED:
			velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
			var dx: float = _player.global_position.x - global_position.x
			if absf(dx) > 4.0:
				facing = int(signf(dx))

	# Multidão, escada rolante e buraco (Chaser). Subindo a rampa a velocidade y já é negativa;
	# só pulo tem y perto do `jump_velocity`.
	move_chaser(delta, _climb_jumping or velocity.y <= jump_velocity * 0.8)

	var waiting: bool = state == State.WAITING
	visible = not (waiting and hidden_until_start)
	bite.enabled = not waiting
	visual.scale.x = facing
	visual.set("running", absf(velocity.x) > 10.0)
	visual.set("sitting", waiting)


func _should_start() -> bool:
	if chase_area:
		return _player_in_area()
	if start_marker:
		# Só vale com o boneco na mesma linha do marcador. Sem isso, ao renascer num checkpoint
		# de outra linha que fica depois do marcador no x, o cachorro disparava e caía nessa linha.
		if absf(_player.global_position.y - start_marker.global_position.y) > notice_height:
			return false
		# Funciona nas duas direções: "passou do marcador" no sentido da perseguição (início → cerca).
		return (_player.global_position.x - start_marker.global_position.x) * _chase_direction() >= 0.0
	if absf(_player.global_position.y - global_position.y) > notice_height:
		return false
	return (_player.global_position.x - global_position.x) * _chase_direction() >= 0.0


func _chase(delta: float) -> void:
	if _pause_timer > 0.0:
		_pause_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		return

	if _is_past_stop(global_position.x):
		_stop_at_fence()
		return

	# No meio de um pulo para uma plataforma: deixa o pulo seguir.
	if _climb_jumping:
		return

	# Território: o boneco saiu da área, volta para casa e espera.
	var target_x: float = _player.global_position.x
	if chase_area and not _player_in_area():
		if absf(global_position.y - _start_position.y) > 24.0 and is_on_floor():
			reset() # caiu para outro andar: não dá para voltar andando
			return
		target_x = _start_position.x
		if absf(target_x - global_position.x) <= 4.0 and is_on_floor():
			state = State.WAITING
			_start_timer = -1.0
			velocity.x = 0.0
			return

	# Subindo atrás do boneco: vai para a próxima "pegada" mais alta e pula até ela.
	var climb_target: Variant = _next_climb_target()
	if climb_target != null:
		target_x = (climb_target as Vector2).x
		if is_on_floor() and absf(target_x - global_position.x) <= climb_jump_reach:
			_jump_to(climb_target as Vector2)
			return

	var dx: float = target_x - global_position.x
	var dir: int = int(signf(dx)) if absf(dx) > 4.0 else 0
	if dir != 0:
		facing = dir
	velocity.x = move_toward(velocity.x, dir * run_speed, acceleration * delta)

	# Pula obstáculos (parede na frente) e buracos (sem chão na frente).
	# Em cima da escada rolante não pula nada (a rampa não é parede nem buraco; pulando, a escada não leva).
	if is_on_floor() and dir != 0 and escalator_under_feet() == null:
		wall_check.target_position.x = absf(wall_check.target_position.x) * facing
		ledge_check.position.x = absf(ledge_check.position.x) * facing
		wall_check.force_raycast_update()
		ledge_check.force_raycast_update()
		# O pé da escada rolante também não é parede: entra nela andando.
		var wall: bool = wall_check.is_colliding() and not wall_check.get_collider() is Conveyor
		if wall or not ledge_check.is_colliding():
			velocity.y = jump_velocity


func _player_in_area() -> bool:
	return chase_area.overlaps_body(_player)


func _chase_direction() -> float:
	if stop_marker:
		return signf(stop_marker.global_position.x - _start_position.x)
	return 1.0


## Guarda onde o boneco aterrissou (só depois que o cachorro foi ativado).
func _record_footholds() -> void:
	var on_floor: bool = _player.is_on_floor()
	if follow_up_platforms and on_floor and not _player_was_on_floor \
			and (state == State.CHASING or _start_timer >= 0.0):
		var spot: Vector2 = _player.global_position
		if _footholds.is_empty() or _footholds[-1].distance_to(spot) > 8.0:
			_footholds.append(spot)
			if _footholds.size() > 32:
				_footholds.pop_front()
	_player_was_on_floor = on_floor


## Próxima pegada mais alta que o cachorro (ou null se não precisa subir).
## Pegadas da mesma altura ou mais baixas são descartadas (a perseguição normal resolve).
func _next_climb_target() -> Variant:
	if not follow_up_platforms:
		return null
	while not _footholds.is_empty():
		var spot: Vector2 = _footholds[0]
		if spot.y < global_position.y - 20.0:
			return spot
		if not is_on_floor():
			return null # Decide quando pisar de novo.
		_footholds.pop_front()
	return null


## Pulo calculado para cair em cima do ponto `spot` (um pouco acima, por causa da folga).
func _jump_to(spot: Vector2) -> void:
	var height: float = global_position.y - spot.y + climb_jump_clearance
	var vy: float = -sqrt(2.0 * gravity * height)
	var time: float = -vy / gravity + sqrt(2.0 * climb_jump_clearance / gravity)
	var dx: float = spot.x - global_position.x
	velocity = Vector2(clampf(dx / time, -run_speed * 1.5, run_speed * 1.5), vy)
	if absf(dx) > 4.0:
		facing = int(signf(dx))
	_climb_jumping = true


func _is_past_stop(x: float) -> bool:
	if stop_marker == null:
		return false
	if follow_up_platforms:
		# Marcador em cima de uma plataforma: para ao pisar nela (ou se já estiver mais alto, perto dela).
		if not is_on_floor():
			return false
		var to_marker: Vector2 = stop_marker.global_position - global_position
		if absf(to_marker.y) <= 24.0 and absf(to_marker.x) <= 40.0:
			return true
		return to_marker.y > 24.0 and absf(to_marker.x) <= 200.0
	var stop_x: float = stop_marker.global_position.x
	if _start_position.x < stop_x:
		return x >= stop_x
	return x <= stop_x


func _stop_at_fence() -> void:
	state = State.STOPPED
	if not follow_up_platforms: # Na plataforma não "puxa" o cachorro (podia tirá-lo de cima dela).
		global_position.x = stop_marker.global_position.x
	velocity.x = 0.0
	bark_label.visible = true


func _on_player_died() -> void:
	# Espera o Mr Snowman ser levado ao checkpoint antes de decidir.
	_after_player_respawn.call_deferred()


func _after_player_respawn() -> void:
	# Sempre que o Mr Snowman morre, o cachorro volta para onde começou e espera de novo
	# (decisão do usuário, 2026-12-01).
	reset()


## Reaparece no chão, um pouco atrás do Mr Snowman, e volta a perseguir
## depois de um tempinho.
func _appear_behind_player() -> void:
	var dir: float = _chase_direction()
	var target_x: float = _player.global_position.x - respawn_distance * dir
	var ground: Variant = _find_ground(target_x)
	# Se não tiver chão ali (buraco), tenta mais perto do jogador.
	var tries: int = 0
	while ground == null and tries < 8:
		target_x += 40.0 * dir
		ground = _find_ground(target_x)
		tries += 1
	if ground == null:
		ground = _player.global_position
		target_x = _player.global_position.x - 40.0 * dir
	global_position = Vector2(target_x, (ground as Vector2).y)
	velocity = Vector2.ZERO
	state = State.CHASING
	_pause_timer = respawn_delay
	_climb_jumping = false
	bark_label.visible = false


func _find_ground(x: float) -> Variant:
	var py: float = _player.global_position.y
	var query := PhysicsRayQueryParameters2D.create(Vector2(x, py - 300.0), Vector2(x, py + 400.0), 1)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.position


func _on_bite_hit(_p: Player) -> void:
	_pause_timer = pause_after_bite


## Caiu num buraco (passou do death_y ou entrou numa KillZone): reaparece atrás do boneco.
func fell_in_hole() -> void:
	# Só reaparece atrás do boneco se ele estiver na mesma linha (senão surgia do nada em outra).
	if state == State.CHASING and absf(_player.global_position.y - global_position.y) <= give_up_height:
		_appear_behind_player()
	else:
		reset()
