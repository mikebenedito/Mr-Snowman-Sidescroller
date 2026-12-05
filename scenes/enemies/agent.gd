class_name Agent
extends Chaser
## Agente da CIA que persegue o Mr Snowman (fase 2). Script próprio (não é mais o do cachorro);
## só multidão, escada rolante e buraco vêm da base comum `Chaser`.
## - Espera escondido até o boneco passar do `start_marker`, aí persegue (agarrar = perde vida + empurrão).
## - **Não cansa** (2026-12-05, pedido do usuário; `never_tires`, ligado por padrão). Com ele desligado: corre
##   `run_blocks` blocos (16 px) e para para descansar `rest_time` segundos (suando).
## - **Na multidão anda a `crowd_speed` (145)**, mais rápido que o boneco (90) (2026-12-05, pedido do usuário).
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

## Extra = um terceiro agente (outra cara), com os números do Jones. Usado nas emboscadas.
@export_enum("Jones", "Brown", "Extra") var who: int = 0
## Números deste agente. Vazio = o arquivo padrão do tipo (Jones ou Brown).
@export var stats: AgentStats

@export_group("Perseguição")
## Quando o Mr Snowman passar deste ponto (posição x), o agente começa a correr.
## Vazio = quando o boneco passar pelo próprio agente (no sentido da perseguição).
@export var start_marker: Node2D
## O agente não passa deste ponto (posição x): para ali gritando.
@export var stop_marker: Node2D
## Trigger de início (Area2D): o agente começa a correr quando o boneco entra nela.
## Tem prioridade sobre o `start_marker` (que só olha o x e confunde no zigue-zague).
@export var start_area: Area2D
## Trigger de fim (Area2D): quando o boneco entra nela, o agente some (fim do trecho dele).
## Se o boneco morrer, volta para o começo esperando de novo.
@export var end_area: Area2D
## Some quando o boneco pega um checkpoint novo depois que este agente começou a correr
## (ex.: o próximo checkpoint depois do duto do rato). Volta ao início se o boneco morrer.
@export var vanish_at_checkpoint: bool = false
@export var start_delay: float = 0.5 ## Segundos depois de o boneco passar até o agente começar a correr.
## Só conta como "passou" se o boneco estiver até essa distância na vertical.
@export var notice_height: float = 150.0
## Boneco mais longe que isso na vertical (outra linha do zigue-zague): desiste e volta ao início.
@export var give_up_height: float = 400.0
@export var hidden_until_start: bool = false ## Fica invisível enquanto espera.
## Ligado: nunca começa a perseguir sozinho; só aparece quando uma cena da fase chama `stand_still()`.
@export var scripted_only: bool = false
@export var jump_velocity: float = -360.0
@export var gravity: float = 1000.0
@export var pause_after_grab: float = 0.6 ## Segundos parado depois de agarrar o boneco.
@export var respawn_distance: float = 280.0 ## Caiu num buraco: reaparece a essa distância atrás do boneco.
@export var respawn_delay: float = 1.2 ## Segundos parado depois de reaparecer.
@export_group("Perigo")
## Longe do boneco (mais que `catch_up_distance` na horizontal), corre nessa velocidade para alcançar
## (elástico). 0 = desligado.
@export var catch_up_speed: float = 300.0
@export var catch_up_distance: float = 260.0
## Ficou mais longe do boneco que isso (px) por 1,5 s: reaparece logo atrás dele, fora da tela.
## 0 = desligado. (Agentes do beco: ligado, para nunca deixarem de vir atrás.)
@export var max_lag_distance: float = 0.0
## Ligado (padrão): nunca para para descansar. Desligado: corre `run_blocks` blocos e descansa.
@export var never_tires: bool = true
## Velocidade máxima no meio da multidão (px/s). 0 = passa pelo povo sem ficar lento;
## negativo = usa o limite da própria multidão (o mesmo do boneco, 90).
@export var crowd_speed: float = 145.0
## Bote: perto do boneco, se agacha um instante (aviso "!") e se joga para a frente. Pegou = tira mais
## vida e o boneco fica preso um instante. Dá para escapar pulando.
@export var lunge: bool = true
@export var lunge_range: float = 110.0
@export var lunge_windup: float = 0.45
@export var lunge_speed: float = 430.0
@export var lunge_time: float = 0.35
@export var lunge_cooldown: float = 2.5
@export var lunge_damage: float = 15.0
@export var lunge_hold: float = 0.5 ## Segundos que o boneco fica preso quando o bote pega.
## Emboscada: ao começar, o agente sai por esta porta (ela abre e fecha), na frente do boneco.
@export var ambush_door: Prop
@export_group("Caminho")
## Ligado: com o boneco em outro andar, o agente segue as pegadas dele (sobe/desce as mesmas
## escadas) em vez de ficar correndo embaixo/em cima dele.
@export var follow_path: bool = false
## Área de patrulha (Area2D com um CollisionShape2D retangular). Depois que o agente entra nela,
## não sai mais: persegue o boneco só até as bordas dela e, com o boneco fora (ex.: no duto
## em cima), fica andando lá dentro embaixo dele. Volta ao normal quando o boneco morre.
@export var patrol_area: Area2D
@export_group("")

const SAME_FLOOR_HEIGHT: float = 48.0 ## Diferença de altura até onde conta como "mesmo andar".
const TRAIL_STEP: float = 16.0 ## Distância entre as pegadas guardadas.
const DIRECT_CHASE_DISTANCE: float = 96.0 ## Com `follow_path`, só corre direto para o boneco quando está perto assim (x).
const STUCK_TIME: float = 2.0 ## Travado esse tempo (sem sair do lugar, boneco longe) = reaparece atrás dele.
const LAG_TIME: float = 1.5 ## Mais longe que `max_lag_distance` esse tempo = reaparece atrás dele.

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
## Cenas: x para onde o agente está entrando correndo (`run_in_to`). NAN = nenhum.
var enter_x: float = NAN
var _enter_speed: float = 0.0
var _trail: PackedVector2Array = [] ## Pegadas do boneco (no chão e no ar) desde que a perseguição começou.
var _trail_air: PackedByteArray = [] ## 1 = a pegada de mesmo índice foi gravada com o boneco no ar.
var _stuck_time: float = 0.0 ## Segundos sem sair do lugar perseguindo (ver `_check_stuck`).
var _stuck_ref: Vector2 ## Onde estava quando começou a contar `_stuck_time`.
var _lag_time: float = 0.0 ## Segundos mais longe do boneco que `max_lag_distance`.
var _trail_index: int = -1 ## Pegada para onde está indo (-1 = não está seguindo pegadas).
var _patrol_rect: Rect2 ## Retângulo da `patrol_area` (global).
var _in_patrol: bool = false ## Já entrou na `patrol_area` (não sai mais).
var _lunge_phase: int = 0 ## 0 = nada, 1 = agachado (aviso), 2 = se jogando.
var _double_throw_timer: float = -1.0 ## >= 0: conta até jogar a segunda mala seguida.
var _lunge_timer: float = 0.0
var _lunge_cooldown_timer: float = 0.0
var _grab_damage: float = 0.0
var _grab_knockback: Vector2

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
	visual.set("kind", [Npc.Kind.AGENT_JONES, Npc.Kind.AGENT_BROWN, Npc.Kind.AGENT_EXTRA][who])
	grab.hit.connect(_on_grab_hit)
	_grab_damage = grab.damage
	_grab_knockback = grab.knockback
	_find_player.call_deferred()
	if patrol_area:
		_patrol_rect = _area_rect(patrol_area)


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player:
		_player.died.connect(_on_player_died)
		_player.checkpoint_reached.connect(_on_checkpoint_reached)
	if end_area:
		end_area.body_entered.connect(_on_end_area_entered)


## Volta para o começo, esperando de novo.
func reset() -> void:
	enter_x = NAN
	if state == State.GIVING_UP:
		return # desistiu: só volta com come_back()
	process_mode = Node.PROCESS_MODE_INHERIT # pode ter sumido no `end_area`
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
	_trail.clear()
	_trail_air.clear()
	_stuck_time = 0.0
	_lag_time = 0.0
	_trail_index = -1
	_in_patrol = false
	_end_lunge()
	_lunge_cooldown_timer = 0.0
	_double_throw_timer = -1.0
	if ambush_door:
		ambush_door.door_open = false


## Para na hora, olhando para o boneco (usado nas cenas).
## Cenas: entra correndo (ou andando, com `speed` baixo) até `x` e fica parado olhando para o boneco.
## Quando chega, `enter_x` volta a NAN.
func run_in_to(x: float, speed: float = 0.0) -> void:
	stand_still()
	enter_x = x
	_enter_speed = speed if speed > 0.0 else stats.run_speed


func _run_in(delta: float) -> void:
	var dx: float = enter_x - global_position.x
	if absf(dx) <= 2.0:
		enter_x = NAN
		velocity.x = 0.0
		_face_player()
		return
	facing = int(signf(dx))
	velocity.x = signf(dx) * minf(_enter_speed, absf(dx) / delta)


func stand_still() -> void:
	enter_x = NAN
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
			if not is_nan(enter_x):
				_run_in(delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, stats.acceleration * delta)
				_face_player()
		State.GIVING_UP:
			_update_giving_up(delta)

	_update_throw(delta)
	_check_stuck(delta)
	if follow_path and (state == State.CHASING or state == State.RESTING):
		_record_trail()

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
	# Bote: agacha (aviso) e depois se joga de cara para a frente.
	visual.scale.y = 0.8 if _lunge_phase == 1 else 1.0
	visual.rotation = facing * 1.2 if _lunge_phase == 2 else 0.0


## Começa a perseguir agora (ex.: no fim de uma cena da fase).
func start_chase() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	_start_chasing()


func _start_chasing() -> void:
	state = State.CHASING
	_run_distance = 0.0
	_throw_timer = stats.throw_cooldown * 0.5 # não joga logo de cara
	_lunge_cooldown_timer = lunge_cooldown * 0.5
	if ambush_door:
		_ambush_out()


func _should_start() -> bool:
	if scripted_only:
		return false
	if start_area:
		return start_area.overlaps_body(_player)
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

	# Bote: agachado ou se jogando, não faz mais nada.
	if _lunge_phase != 0:
		_update_lunge(delta)
		return
	_lunge_cooldown_timer = maxf(_lunge_cooldown_timer - delta, 0.0)
	if _can_lunge():
		_lunge_phase = 1
		_lunge_timer = lunge_windup
		_face_player()
		shout_label.text = "AGENT_LUNGE"
		shout_label.visible = true
		return

	var dx: float = _chase_target_x() - global_position.x
	var dir: int = int(signf(dx)) if absf(dx) > 4.0 else 0
	if dir != 0:
		facing = dir
	# Elástico: longe do boneco, corre mais para alcançar.
	var speed: float = stats.run_speed
	if catch_up_speed > speed and absf(_player.global_position.x - global_position.x) > catch_up_distance:
		speed = catch_up_speed
	velocity.x = move_toward(velocity.x, dir * speed, stats.acceleration * delta)

	# Cansaço: depois de correr `run_blocks` blocos, para para descansar.
	_run_distance += absf(velocity.x) * delta
	if not never_tires and is_on_floor() and _run_distance >= stats.run_blocks * BLOCK:
		state = State.RESTING
		_rest_timer = stats.rest_time
		shout_label.text = "AGENT_TIRED"
		shout_label.visible = true
		return

	# Pula obstáculos e buracos. Em cima da escada rolante não pula (a rampa não é parede nem buraco).
	if _trail_jump_here():
		velocity.y = jump_velocity
	elif is_on_floor() and dir != 0 and escalator_under_feet() == null:
		wall_check.target_position.x = absf(wall_check.target_position.x) * facing
		ledge_check.position.x = absf(ledge_check.position.x) * facing
		wall_check.force_raycast_update()
		ledge_check.force_raycast_update()
		# A escada rolante não é parede; a esteira de malas é um degrau baixo que o raio não vê
		# (`_blocked_ahead`): pula.
		var wall: bool = (wall_check.is_colliding() and not wall_check.get_collider() is Escalator) \
				or _blocked_ahead()
		# Seguindo uma queda do boneco (pegada do ar mais baixa): a beirada não é buraco para pular, cai junto.
		var dropping: bool = follow_path and _trail_index >= 0 and _trail_air[_trail_index] == 1 \
				and _trail[_trail_index].y > global_position.y + 4.0
		if wall or (not ledge_check.is_colliding() and not dropping):
			velocity.y = jump_velocity


## Brown: segura a mala em cima da cabeça um instante e joga no boneco.
func _update_throw(delta: float) -> void:
	if not stats.throws_suitcases:
		return
	var can_throw: bool = state == State.CHASING or (state == State.RESTING and stats.throw_while_resting)
	if _double_throw_timer >= 0.0:
		_double_throw_timer += delta
		if not can_throw:
			_double_throw_timer = -1.0
		elif _double_throw_timer >= stats.double_throw_delay:
			_double_throw_timer = 1.0 # marca "já é a segunda" (não emenda uma terceira)
			_face_player()
			_throw_suitcase()
			_double_throw_timer = -1.0
		return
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
	var t: float = stats.throw_flight_time
	# Mira um pouco à frente de onde o boneco vai estar (ele está correndo).
	var target: Vector2 = _player.global_position + Vector2(_player.velocity.x * t * 0.6, -10)
	# Pulando: mira onde ele vai cair (o chão embaixo de onde ele vai estar).
	if stats.aim_at_landing and not _player.is_on_floor():
		var land_x: float = _player.global_position.x + _player.velocity.x * t
		var ground: Variant = _find_ground(land_x)
		if ground != null:
			target = Vector2(land_x, (ground as Vector2).y - 10.0)
	var suitcase := ThrownSuitcase.create(from, target, t, gravity, stats.suitcase_damage, stats.suitcase_knockback)
	get_parent().add_child(suitcase)
	suitcase.global_position = from
	# Às vezes joga uma segunda logo em seguida.
	if _double_throw_timer < 0.0 and randf() < stats.double_throw_chance:
		_double_throw_timer = 0.0
	else:
		_double_throw_timer = -1.0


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


func _on_grab_hit(p: Player) -> void:
	if _lunge_phase == 2:
		p.hold(lunge_hold) # o bote pegou: fica preso um instante
		_end_lunge()
	_pause_timer = pause_after_grab


## Caiu num buraco: se o boneco está na mesma linha, reaparece atrás dele; senão volta ao início.
func fell_in_hole() -> void:
	if (state == State.CHASING or state == State.RESTING) \
			and absf(_player.global_position.y - global_position.y) <= give_up_height:
		_appear_behind_player()
	else:
		reset()


## Reaparece atrás do boneco, fora da tela, e continua perseguindo. `delay` = segundos parado antes
## de correr (-1 = `respawn_delay`). "Atrás" = contrário ao lado para onde o boneco está indo.
func _appear_behind_player(delay: float = -1.0) -> void:
	var dir: float = _chase_direction()
	if stop_marker == null:
		var vx: float = _player.velocity.x
		dir = signf(vx) if absf(vx) > 20.0 else float(_player.facing)
	var target_x: float = _player.global_position.x - respawn_distance * dir
	var ground: Variant = _find_ground(target_x, true)
	var tries: int = 0
	while ground == null and tries < 8:
		target_x += 40.0 * dir
		ground = _find_ground(target_x, true)
		tries += 1
	if ground == null:
		ground = _player.global_position
		target_x = _player.global_position.x - 40.0 * dir
	global_position = Vector2(target_x, (ground as Vector2).y)
	velocity = Vector2.ZERO
	state = State.CHASING
	_run_distance = 0.0
	_pause_timer = respawn_delay if delay < 0.0 else delay
	_windup_timer = -1.0
	_end_lunge()
	_trail_index = -1
	_stuck_time = 0.0
	_lag_time = 0.0
	_stuck_ref = global_position
	shout_label.visible = false


## Nunca fica parado de vez: travado (sem sair do lugar) por `STUCK_TIME` com o boneco longe, ou
## mais longe que `max_lag_distance` por `LAG_TIME`, reaparece atrás dele fora da tela.
func _check_stuck(delta: float) -> void:
	if state != State.CHASING or _in_patrol or not _player.controls_enabled:
		_stuck_time = 0.0
		_lag_time = 0.0
		_stuck_ref = global_position
		return
	var player_dist: float = global_position.distance_to(_player.global_position)
	var waiting_on_purpose: bool = _pause_timer > 0.0 or _lunge_phase != 0 or player_dist < 80.0
	if waiting_on_purpose or global_position.distance_to(_stuck_ref) > 12.0:
		_stuck_ref = global_position
		_stuck_time = 0.0
	else:
		_stuck_time += delta
	if max_lag_distance > 0.0 and player_dist > max_lag_distance:
		_lag_time += delta
	else:
		_lag_time = 0.0
	if _stuck_time >= STUCK_TIME or _lag_time >= LAG_TIME:
		_appear_behind_player(0.3)


## Chão em `x` perto da altura do boneco. `same_floor` = procura a partir de pouco acima dele
## (não pega o chão de um andar de cima).
func _find_ground(x: float, same_floor: bool = false) -> Variant:
	var py: float = _player.global_position.y
	var from_y: float = py - (40.0 if same_floor else 300.0)
	var query := PhysicsRayQueryParameters2D.create(Vector2(x, from_y), Vector2(x, py + 400.0), 1)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.position


## Para onde o agente corre (x): o boneco, as pegadas dele (outro andar) ou só até a borda da patrulha.
func _chase_target_x() -> float:
	var target_x: float = _player.global_position.x
	if patrol_area:
		if not _in_patrol and is_on_floor() and _patrol_rect.grow(8.0).has_point(global_position):
			_in_patrol = true
		if _in_patrol:
			_trail_index = -1
			return clampf(target_x, _patrol_rect.position.x, _patrol_rect.end.x)
	var near: bool = absf(_player.global_position.y - global_position.y) <= SAME_FLOOR_HEIGHT \
			and absf(_player.global_position.x - global_position.x) <= DIRECT_CHASE_DISTANCE
	if follow_path and not near:
		var step: Vector2 = _next_trail_point()
		if not is_nan(step.x):
			var pos: Vector2 = global_position
			# Ficou em cima de uma beirada com a pegada bem embaixo (passou das pegadas do ar pulando):
			# volta para o começo da queda do boneco.
			if is_on_floor() and absf(step.x - pos.x) < 12.0 and step.y > pos.y + SAME_FLOOR_HEIGHT:
				var first_air: int = _drop_start(_trail_index)
				if first_air >= 0:
					_trail_index = first_air
					step = _trail[first_air]
			# Pegada do ar abaixo dele: o boneco caiu de uma beirada. Passa do x dela, na direção em que
			# o boneco saiu do chão, para sair da beirada também (senão fica parado em cima dela).
			if _trail_air[_trail_index] == 1 and is_on_floor() and step.y > pos.y + 24.0:
				# Direção: da pegada do chão de onde ele saiu para a primeira do ar. Sem pegada anterior
				# (a perseguição começou com o boneco no ar, ex.: descendo a escada rolante), vai na
				# direção da pegada.
				var first: int = _drop_start(_trail_index)
				var drop_dir: float = 0.0
				if first >= 1 and first < _trail.size():
					drop_dir = signf(_trail[first].x - _trail[first - 1].x)
				if drop_dir == 0.0:
					drop_dir = signf(step.x - pos.x)
				if drop_dir == 0.0:
					drop_dir = facing
				return step.x + drop_dir * 24.0
			return step.x
	_trail_index = -1
	return target_x


## Guarda por onde o boneco passou, a cada TRAIL_STEP px: no chão e também no ar (marcado em
## `_trail_air`). Sem as do ar, o agente não sabia refazer um caminho como "sair pela beirada para a
## esquerda e cair numa ladeira embaixo, indo para a direita" e ficava parado em cima da pegada de baixo.
func _record_trail() -> void:
	var p: Vector2 = _player.global_position
	if _trail.is_empty() or _trail[_trail.size() - 1].distance_to(p) >= TRAIL_STEP:
		_trail.append(p)
		_trail_air.append(0 if _player.is_on_floor() else 1)


## Próxima pegada a seguir. Começando, pega a do chão mais perto do agente (altura pesa mais, para não
## escolher uma pegada do andar de cima); chegando perto de uma, passa para a seguinte. Pegada do ar
## conta como alcançada pelo x quando o agente já chegou na altura dela (pulou ou caiu junto).
func _next_trail_point() -> Vector2:
	if _trail.is_empty():
		return Vector2(NAN, NAN)
	var pos: Vector2 = global_position
	if _trail_index < 0:
		var best: float = INF
		for i in _trail.size():
			if _trail_air[i] == 1:
				continue
			var score: float = absf(_trail[i].x - pos.x) + absf(_trail[i].y - pos.y) * 4.0
			if score < best:
				best = score
				_trail_index = i
		if _trail_index < 0:
			_trail_index = _trail.size() - 1
	while _trail_index < _trail.size() - 1 \
			and absf(_trail[_trail_index].x - pos.x) < 12.0 \
			and (absf(_trail[_trail_index].y - pos.y) < SAME_FLOOR_HEIGHT
				or (_trail_air[_trail_index] == 1 and pos.y >= _trail[_trail_index].y - 24.0)):
		_trail_index += 1
	return _trail[_trail_index]


## Retângulo global do primeiro CollisionShape2D retangular da área.
static func _area_rect(area: Area2D) -> Rect2:
	for child in area.get_children():
		var shape_node := child as CollisionShape2D
		if shape_node and shape_node.shape is RectangleShape2D:
			var size: Vector2 = (shape_node.shape as RectangleShape2D).size * shape_node.global_scale.abs()
			return Rect2(shape_node.global_position - size * 0.5, size)
	return Rect2(area.global_position, Vector2.ZERO)


## Bateu de frente em algo no último movimento (que não seja a escada rolante)?
func _blocked_ahead() -> bool:
	for i in get_slide_collision_count():
		var c: KinematicCollision2D = get_slide_collision(i)
		var n: Vector2 = c.get_normal()
		if absf(n.x) > 0.7 and int(signf(n.x)) == -facing and not c.get_collider() is Escalator:
			return true
	return false


## O boneco chegou no fim do trecho deste agente: some (até o boneco morrer).
func _on_end_area_entered(body: Node2D) -> void:
	if body is Player:
		_vanish()


func _on_checkpoint_reached() -> void:
	if vanish_at_checkpoint and state != State.WAITING:
		_vanish()


## Some até o boneco morrer (fim do trecho deste agente).
func vanish() -> void:
	_vanish()


func _vanish() -> void:
	if state == State.GIVING_UP:
		return
	state = State.STOPPED
	velocity = Vector2.ZERO
	_windup_timer = -1.0
	shout_label.visible = false
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED


## Seguindo as pegadas: o boneco pulou daqui? Pula também em cima da escada rolante (ex.: do topo da
## escada para o outro lado do vão). Pulo = depois da última pegada do chão vêm pegadas do ar que
## sobem (só cair de uma beirada não é pulo), ou um buraco entre duas pegadas (dash, teletransporte).
func _trail_jump_here() -> bool:
	if _trail_index < 1 or not is_on_floor():
		return false
	# Pegada do ar logo acima dele: pula (passou do ponto de onde o boneco pulou).
	var target: Vector2 = _trail[_trail_index]
	if _trail_air[_trail_index] == 1 and target.y < global_position.y - 24.0 \
			and absf(target.x - global_position.x) < 16.0:
		return true
	# Última pegada do chão antes da atual (de onde ele saiu).
	var k: int = _trail_index - 1
	while k > 0 and _trail_air[k] == 1:
		k -= 1
	var from: Vector2 = _trail[k]
	if absf(global_position.x - from.x) >= 12.0 or absf(global_position.y - from.y) >= 24.0:
		return false
	var to: Vector2 = _trail[k + 1]
	if _trail_air[k + 1] == 0:
		return from.distance_to(to) > TRAIL_STEP * 2.0
	# Pegadas do ar: subiu mais que 12 px acima de onde saiu = pulou.
	var i: int = k + 1
	while i < _trail.size() and _trail_air[i] == 1:
		if _trail[i].y < from.y - 12.0:
			return true
		i += 1
	return false


# --- Bote ---

func _can_lunge() -> bool:
	if not lunge or _lunge_cooldown_timer > 0.0 or not is_on_floor() or escalator_under_feet() != null:
		return false
	if not _player.controls_enabled or _player.is_invulnerable() or _player.melt.is_melted:
		return false
	var d: Vector2 = _player.global_position - global_position
	return absf(d.y) <= 24.0 and absf(d.x) >= 24.0 and absf(d.x) <= lunge_range


func _update_lunge(delta: float) -> void:
	_lunge_timer -= delta
	if _lunge_phase == 1:
		# Agachado: o aviso para o jogador pular.
		velocity.x = move_toward(velocity.x, 0.0, stats.acceleration * 2.0 * delta)
		_face_player()
		if _lunge_timer <= 0.0:
			_lunge_phase = 2
			_lunge_timer = lunge_time
			velocity = Vector2(facing * lunge_speed, -140.0)
			shout_label.visible = false
			grab.damage = lunge_damage
			grab.knockback = Vector2(60, 60)
	else:
		velocity.x = facing * lunge_speed
		if _lunge_timer <= 0.0 or (is_on_floor() and _lunge_timer < lunge_time - 0.1):
			_end_lunge()
			_pause_timer = 0.4 # levanta do chão: a chance de fugir


func _end_lunge() -> void:
	if _lunge_phase != 0:
		_lunge_cooldown_timer = lunge_cooldown
	_lunge_phase = 0
	if grab != null:
		grab.damage = _grab_damage
		grab.knockback = _grab_knockback
	if shout_label != null and shout_label.text == "AGENT_LUNGE":
		shout_label.visible = false


# --- Emboscada ---

## Sai pela `ambush_door`: a porta abre, ele aparece nela e fecha logo depois.
func _ambush_out() -> void:
	global_position = ambush_door.global_position
	velocity = Vector2.ZERO
	_pause_timer = 0.35
	_face_player()
	ambush_door.door_open = true
	get_tree().create_timer(1.0).timeout.connect(func() -> void:
		if state != State.WAITING:
			ambush_door.door_open = false)


## Primeira pegada do ar do trecho no ar que termina em `index` (ou que contém `index`): logo depois
## da última pegada do chão de onde o boneco saiu. -1 = não tem trecho no ar antes.
func _drop_start(index: int) -> int:
	var j: int = mini(index, _trail.size() - 1)
	if _trail_air[j] == 0:
		j -= 1
	if j < 1 or _trail_air[j] == 0:
		return -1
	while j > 0 and _trail_air[j - 1] == 1:
		j -= 1
	return j


## Multidão: o agente fica limitado a `crowd_speed` (não ao limite da multidão, que é o do boneco).
func limit_speed(max_speed: float) -> void:
	if crowd_speed > 0.0:
		super(crowd_speed)
	elif crowd_speed < 0.0:
		super(max_speed)
