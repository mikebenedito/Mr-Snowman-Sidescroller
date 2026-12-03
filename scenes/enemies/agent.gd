class_name Agent
extends Chaser
## Agente da CIA que persegue o Mr Snowman (fase 2). Script próprio (não é mais o do cachorro);
## só multidão, escada rolante e buraco vêm da base comum `Chaser`.
## - Espera escondido até o boneco passar do `start_marker`, aí persegue (agarrar = perde vida + empurrão).
## - **Cansa:** corre `run_blocks` blocos (16 px) e para para descansar `rest_time` segundos (suando).
## - **Jones** corre um pouco mais rápido, mas cansa mais rápido.
## - **Brown** corre mais devagar e **joga malas** no boneco (a mala tira um pouco de vida e empurra).
##   Antes de jogar, levanta a mala em cima da cabeça por um instante (aviso para o jogador).
## - Os números ficam nos arquivos `stats` (agent_jones.tres / agent_brown.tres), um por tipo.
## - Para no `stop_marker` gritando; volta ao início quando o boneco morre;
##   caindo num buraco, reaparece atrás do boneco.
## - `give_up(x)` (evento da fase): corre até x e fica ali de vez pegando fôlego; não persegue mais
##   até `come_back()`.

enum State { WAITING, CHASING, RESTING, STOPPED, GIVING_UP }

const BLOCK: float = 16.0
const JONES_STATS: AgentStats = preload("res://scenes/level_2/enemies/agent_jones.tres")
const BROWN_STATS: AgentStats = preload("res://scenes/level_2/enemies/agent_brown.tres")
const WINDUP_TIME: float = 0.3 ## Segundos com a mala em cima da cabeça antes de jogar.

@export_enum("Jones", "Brown") var who: int = 0
## Números deste agente. Vazio = o arquivo padrão do tipo (Jones ou Brown).
@export var stats: AgentStats

@export_group("Perseguição")
## Quando o Mr Snowman passar deste ponto (posição x), o agente começa a correr.
## Vazio = quando o boneco passar pelo próprio agente (no sentido da perseguição).
@export var start_marker: Node2D
## O agente não passa deste ponto (posição x): para ali gritando.
@export var stop_marker: Node2D
@export var start_delay: float = 0.5 ## Segundos depois de o boneco passar até o agente começar a correr.
## Só conta como "passou" se o boneco estiver até essa distância na vertical.
@export var notice_height: float = 150.0
## Boneco mais longe que isso na vertical (outra linha do zigue-zague): desiste e volta ao início.
@export var give_up_height: float = 400.0
@export var hidden_until_start: bool = false ## Fica invisível enquanto espera.
@export var jump_velocity: float = -360.0
@export var gravity: float = 1000.0
@export var pause_after_grab: float = 0.6 ## Segundos parado depois de agarrar o boneco.
@export var respawn_distance: float = 280.0 ## Caiu num buraco: reaparece a essa distância atrás do boneco.
@export var respawn_delay: float = 1.2 ## Segundos parado depois de reaparecer.
@export_group("")

var state: State = State.WAITING
var facing: int = 1

var _start_position: Vector2
var _start_timer: float = -1.0 ## -1 = o boneco ainda não passou; senão, conta até start_delay.
var _pause_timer: float = 0.0
var _rest_timer: float = 0.0
var _run_distance: float = 0.0 ## Quanto já correu desde o último descanso (px).
var _throw_timer: float = 0.0
var _windup_timer: float = -1.0 ## >= 0: segurando a mala para jogar.
var _player: Player
var _give_up_x: float = 0.0 ## Onde para de vez (evento give_up).
var _give_up_arrived: bool = false

@onready var visual: Node2D = $Visual
@onready var grab: Hazard = $Bite
@onready var wall_check: RayCast2D = $WallCheck
@onready var ledge_check: RayCast2D = $LedgeCheck
@onready var shout_label: Label = $BarkLabel


func _ready() -> void:
	if stats == null:
		stats = BROWN_STATS if who == 1 else JONES_STATS
	_start_position = global_position
	facing = int(_chase_direction())
	visual.set("kind", Npc.Kind.AGENT_BROWN if who == 1 else Npc.Kind.AGENT_JONES)
	grab.hit.connect(_on_grab_hit)
	_find_player.call_deferred()


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player:
		_player.died.connect(_on_player_died)


## Volta para o começo, esperando de novo.
func reset() -> void:
	if state == State.GIVING_UP:
		return # desistiu: só volta com come_back()
	global_position = _start_position
	velocity = Vector2.ZERO
	state = State.WAITING
	_pause_timer = 0.0
	_start_timer = -1.0
	_rest_timer = 0.0
	_run_distance = 0.0
	_windup_timer = -1.0
	visible = true
	shout_label.visible = false
	facing = int(_chase_direction())


## Para na hora, olhando para o boneco (usado nas cenas).
func stand_still() -> void:
	state = State.STOPPED
	velocity = Vector2.ZERO
	visible = true
	_windup_timer = -1.0
	shout_label.visible = false


func is_resting() -> bool:
	return state == State.RESTING


## Evento da fase: corre até `stop_x` (ou para onde está, se for NAN) e fica ali de vez pegando fôlego.
## Não persegue mais, nem quando o boneco morre, até chamar `come_back()`.
func give_up(stop_x: float = NAN) -> void:
	if state == State.GIVING_UP:
		return
	var was_hidden: bool = state == State.WAITING and not visible
	state = State.GIVING_UP
	_windup_timer = -1.0
	_pause_timer = 0.0
	_give_up_x = global_position.x if is_nan(stop_x) else stop_x
	_give_up_arrived = false
	if was_hidden:
		# Nem tinha aparecido: some de vez.
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED


## Desfaz o `give_up()`: volta para o começo, esperando de novo.
func come_back() -> void:
	state = State.WAITING
	process_mode = Node.PROCESS_MODE_INHERIT
	reset()


## GIVING_UP: corre até o ponto de parada e fica ali ofegando.
func _update_giving_up(delta: float) -> void:
	var dx: float = _give_up_x - global_position.x
	if not _give_up_arrived and absf(dx) > 4.0:
		facing = int(signf(dx))
		velocity.x = move_toward(velocity.x, facing * stats.run_speed, stats.acceleration * delta)
		# Não passa do ponto.
		if absf(velocity.x * delta) >= absf(dx):
			velocity.x = dx / delta
		return
	if not _give_up_arrived:
		_give_up_arrived = true
		shout_label.text = "AGENT_TIRED"
		shout_label.visible = true
	velocity.x = move_toward(velocity.x, 0.0, stats.acceleration * delta)
	_face_player()


func _physics_process(delta: float) -> void:
	if _player == null:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 600.0)
	_throw_timer = maxf(_throw_timer - delta, 0.0)

	match state:
		State.WAITING:
			velocity.x = 0.0
			if _start_timer < 0.0 and _should_start():
				_start_timer = 0.0
			if _start_timer >= 0.0:
				_start_timer += delta
				if _start_timer >= start_delay:
					_start_chasing()
		State.CHASING:
			if absf(_player.global_position.y - global_position.y) > give_up_height:
				reset()
			else:
				_chase(delta)
		State.RESTING:
			velocity.x = move_toward(velocity.x, 0.0, stats.acceleration * delta)
			_face_player()
			_rest_timer -= delta
			if _rest_timer <= 0.0:
				state = State.CHASING
				_run_distance = 0.0
				shout_label.visible = false
		State.STOPPED:
			velocity.x = move_toward(velocity.x, 0.0, stats.acceleration * delta)
			_face_player()
		State.GIVING_UP:
			_update_giving_up(delta)

	_update_throw(delta)

	# Multidão, escada rolante e buraco (Chaser). Pulo = y perto do `jump_velocity`.
	move_chaser(delta, velocity.y <= jump_velocity * 0.8)

	var waiting: bool = state == State.WAITING
	var giving_up: bool = state == State.GIVING_UP
	if not giving_up:
		visible = not (waiting and hidden_until_start)
	grab.enabled = not waiting and not giving_up
	visual.scale.x = facing
	visual.set("running", absf(velocity.x) > 10.0)
	visual.set("tired", state == State.RESTING or (giving_up and _give_up_arrived))
	visual.set("holding_suitcase", _windup_timer >= 0.0)


func _start_chasing() -> void:
	state = State.CHASING
	_run_distance = 0.0
	_throw_timer = stats.throw_cooldown * 0.5 # não joga logo de cara


func _should_start() -> bool:
	if start_marker:
		if absf(_player.global_position.y - start_marker.global_position.y) > notice_height:
			return false
		return (_player.global_position.x - start_marker.global_position.x) * _chase_direction() >= 0.0
	if absf(_player.global_position.y - global_position.y) > notice_height:
		return false
	return (_player.global_position.x - global_position.x) * _chase_direction() >= 0.0


func _chase(delta: float) -> void:
	if _pause_timer > 0.0:
		_pause_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, stats.acceleration * delta)
		return

	if _is_past_stop(global_position.x):
		_stop_at_marker()
		return

	var dx: float = _player.global_position.x - global_position.x
	var dir: int = int(signf(dx)) if absf(dx) > 4.0 else 0
	if dir != 0:
		facing = dir
	velocity.x = move_toward(velocity.x, dir * stats.run_speed, stats.acceleration * delta)

	# Cansaço: depois de correr `run_blocks` blocos, para para descansar.
	_run_distance += absf(velocity.x) * delta
	if is_on_floor() and _run_distance >= stats.run_blocks * BLOCK:
		state = State.RESTING
		_rest_timer = stats.rest_time
		shout_label.text = "AGENT_TIRED"
		shout_label.visible = true
		return

	# Pula obstáculos e buracos. Em cima da escada rolante não pula (a rampa não é parede nem buraco).
	if is_on_floor() and dir != 0 and escalator_under_feet() == null:
		wall_check.target_position.x = absf(wall_check.target_position.x) * facing
		ledge_check.position.x = absf(ledge_check.position.x) * facing
		wall_check.force_raycast_update()
		ledge_check.force_raycast_update()
		var wall: bool = wall_check.is_colliding() and not wall_check.get_collider() is Escalator
		if wall or not ledge_check.is_colliding():
			velocity.y = jump_velocity


## Brown: segura a mala em cima da cabeça um instante e joga no boneco.
func _update_throw(delta: float) -> void:
	if not stats.throws_suitcases:
		return
	var can_throw: bool = state == State.CHASING or (state == State.RESTING and stats.throw_while_resting)
	if _windup_timer >= 0.0:
		if not can_throw:
			_windup_timer = -1.0
			return
		_face_player()
		_windup_timer += delta
		if _windup_timer >= WINDUP_TIME:
			_windup_timer = -1.0
			_throw_suitcase()
		return
	if can_throw and _throw_timer <= 0.0 and is_on_floor() and _player_in_throw_range():
		_windup_timer = 0.0


func _player_in_throw_range() -> bool:
	if not _player.controls_enabled or _player.melt.is_melted:
		return false
	var d: Vector2 = _player.global_position - global_position
	return absf(d.x) >= stats.throw_min_distance and absf(d.x) <= stats.throw_max_distance \
			and absf(d.y) <= 96.0


func _throw_suitcase() -> void:
	_throw_timer = stats.throw_cooldown
	var from: Vector2 = global_position + Vector2(0, -36)
	# Mira um pouco à frente de onde o boneco vai estar (ele está correndo).
	var t: float = stats.throw_flight_time
	var target: Vector2 = _player.global_position + Vector2(_player.velocity.x * t * 0.6, -10)
	var suitcase := ThrownSuitcase.create(from, target, t, gravity, stats.suitcase_damage, stats.suitcase_knockback)
	get_parent().add_child(suitcase)
	suitcase.global_position = from


func _face_player() -> void:
	var dx: float = _player.global_position.x - global_position.x
	if absf(dx) > 4.0:
		facing = int(signf(dx))


func _chase_direction() -> float:
	if stop_marker:
		return signf(stop_marker.global_position.x - _start_position.x)
	return 1.0


func _is_past_stop(x: float) -> bool:
	if stop_marker == null:
		return false
	var stop_x: float = stop_marker.global_position.x
	if _start_position.x < stop_x:
		return x >= stop_x
	return x <= stop_x


func _stop_at_marker() -> void:
	state = State.STOPPED
	global_position.x = stop_marker.global_position.x
	velocity.x = 0.0
	_windup_timer = -1.0
	shout_label.text = "AGENT_SHOUT"
	shout_label.visible = true


func _on_player_died() -> void:
	# Espera o Mr Snowman ser levado ao checkpoint e volta para o começo.
	reset.call_deferred()


func _on_grab_hit(_p: Player) -> void:
	_pause_timer = pause_after_grab


## Caiu num buraco: se o boneco está na mesma linha, reaparece atrás dele; senão volta ao início.
func fell_in_hole() -> void:
	if (state == State.CHASING or state == State.RESTING) \
			and absf(_player.global_position.y - global_position.y) <= give_up_height:
		_appear_behind_player()
	else:
		reset()


func _appear_behind_player() -> void:
	var dir: float = _chase_direction()
	var target_x: float = _player.global_position.x - respawn_distance * dir
	var ground: Variant = _find_ground(target_x)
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
	_run_distance = 0.0
	_pause_timer = respawn_delay
	_windup_timer = -1.0
	shout_label.visible = false


func _find_ground(x: float) -> Variant:
	var py: float = _player.global_position.y
	var query := PhysicsRayQueryParameters2D.create(Vector2(x, py - 300.0), Vector2(x, py + 400.0), 1)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.position
