class_name Player
extends CharacterBody2D
## Mr Snowman: andar com embalo, ladeiras, pulo, abaixar e dash.
## Todos os números de ajuste estão nos @export abaixo. Dá para mexer neles
## pelo Inspetor do Godot (selecione o nó Player) sem tocar no código.
## A vida/derretimento fica no nó filho "Melt" (melt.gd).

## Emitido quando o dash começa.
signal dashed
## Emitido quando o boneco ganha ou gasta a carga de dash.
signal dash_charge_changed(has_charge: bool)
## Emitido quando o número de sorvetes coletados muda.
signal ice_creams_changed(count: int)
## Emitido quando o boneco morre (derreteu ou caiu num buraco).
signal died
## Emitido quando o boneco leva dano (mordida, churrasqueira...).
signal hurt
## Emitido quando passa por um checkpoint novo.
signal checkpoint_reached

@export_group("Andar")
@export var base_speed: float = 150.0          ## Velocidade normal andando (pixels/segundo).
@export var max_speed: float = 480.0           ## Limite absoluto de velocidade.
@export var ground_acceleration: float = 900.0 ## Quão rápido chega na velocidade base no chão.
@export var air_acceleration: float = 600.0    ## Controle no ar.
@export var turn_acceleration: float = 1800.0  ## Força de frenagem ao inverter a direção.
@export var ground_friction: float = 800.0     ## Freio ao soltar A/D no chão.
@export var crouch_friction: float = 160.0     ## Abaixado no plano: desliza mais antes de parar.
@export var air_friction: float = 120.0        ## Freio ao soltar A/D no ar.

@export_group("Embalo")
@export var momentum_hold_time: float = 1.2 ## Segundos que a velocidade extra dura (se continuar andando).
@export var momentum_decay: float = 150.0   ## Depois disso, quanto da velocidade extra perde por segundo.

@export_group("Ladeiras")
@export var slope_acceleration: float = 750.0   ## Força da ladeira puxando para baixo.
@export var crouch_slope_multiplier: float = 1.8 ## Multiplicador ao segurar S na ladeira.
@export var min_slope: float = 0.1               ## Inclinação mínima para contar como ladeira.
@export var ramp_launch_multiplier: float = 1.5  ## Força do lançamento ao sair do topo de uma rampa subindo.
@export var ramp_jump_bonus: float = 0.6         ## Quanto da força da rampa soma ao pulo (rampa + W = pulo gigante).

@export_group("Pulo")
@export var jump_velocity: float = -360.0      ## Força do pulo (negativo = para cima).
@export var gravity: float = 1000.0
@export var fall_gravity_multiplier: float = 1.4 ## Cai mais rápido do que sobe (pulo mais "firme").
@export var max_fall_speed: float = 600.0
@export var jump_cut_multiplier: float = 0.45  ## Soltar W cedo = pulo mais baixo.
@export var coyote_time: float = 0.1           ## Ainda pode pular logo depois de sair da borda.
@export var jump_buffer_time: float = 0.12     ## Apertar W um pouco antes de cair no chão ainda pula.

@export_group("Dash")
@export var dash_speed: float = 420.0
@export var dash_duration: float = 0.16
@export var start_with_dash_charge: bool = false ## Começa a fase com o dash carregado?

@export_group("Dano")
@export var invulnerable_time: float = 1.0 ## Segundos piscando sem levar dano depois de um golpe.
@export var hurt_time: float = 0.3         ## Segundos sem controle durante o empurrão.

@export_group("Outros")
@export var death_y: float = 1200.0 ## Se cair abaixo disso, morre (buraco).
@export var min_visual_scale: float = 0.6 ## Tamanho do boneco quase derretido (1 = normal).

var facing: int = 1
var boost_timer: float = 0.0
var is_crouching: bool = false
var is_dashing: bool = false
var has_dash_charge: bool = false
var ice_creams_collected: int = 0
## false durante cenas (cutscenes): o jogador não controla o boneco.
var controls_enabled: bool = true
## Onde o boneco renasce. Os checkpoints atualizam isso.
var spawn_position: Vector2

## Quantos sorvetes tinha ao passar no último checkpoint (o contador volta para isso ao morrer).
var _ice_creams_at_checkpoint: int = 0

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _dash_timer: float = 0.0
var _was_on_floor: bool = false
## Velocidade para cima que a rampa daria agora (negativa = para cima; 0 fora de rampa).
var _ramp_lift: float = 0.0
## Lembra da rampa por um instante (na quina do topo o chão "parece" outro).
var _ramp_memory: float = 0.0
var _hurt_timer: float = 0.0
var _invulnerable_timer: float = 0.0
var _stand_height: float = 0.0
var _crouch_height: float = 16.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Node2D = $Visual
@onready var camera: Camera2D = $Camera2D
@onready var melt: Melt = $Melt


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	collision_shape.shape = collision_shape.shape.duplicate()
	_stand_height = (collision_shape.shape as CapsuleShape2D).height
	has_dash_charge = start_with_dash_charge
	melt.melted.connect(die)


func _physics_process(delta: float) -> void:
	var input_dir: int = 0
	if controls_enabled:
		input_dir = int(signf(Input.get_axis("move_left", "move_right")))
	var on_floor: bool = is_on_floor()

	_update_timers(delta, on_floor)
	if input_dir != 0:
		facing = input_dir

	# Dash: Espaço + A ou D. Espaço sozinho não faz nada. Precisa de carga (sorvete).
	if controls_enabled and Input.is_action_just_pressed("dash") and input_dir != 0 and can_dash() and _hurt_timer <= 0.0:
		_start_dash(input_dir)

	if is_dashing:
		_process_dash(delta)
	elif _hurt_timer > 0.0:
		# Sendo empurrado: sem controle por um instante.
		_apply_gravity(delta, on_floor)
		velocity.x = move_toward(velocity.x, 0.0, air_friction * delta)
	else:
		_update_crouch(on_floor)
		_apply_horizontal(delta, input_dir, on_floor)
		_apply_gravity(delta, on_floor)
		_handle_jump()

	move_and_slide()
	_update_ramp_launch(delta)

	if global_position.y > death_y:
		die()

	_update_camera(delta)
	_update_visual(delta)


# --- API pública (usada por sorvetes, inimigos, checkpoints etc.) ---

func can_dash() -> bool:
	return has_dash_charge and not is_dashing


## Dá a carga de dash (máximo 1, não acumula).
func give_dash_charge() -> void:
	if has_dash_charge:
		return
	has_dash_charge = true
	dash_charge_changed.emit(true)


func add_ice_cream() -> void:
	ice_creams_collected += 1
	ice_creams_changed.emit(ice_creams_collected)


## Salva o checkpoint: onde renascer e quantos sorvetes tinha neste momento.
func set_checkpoint(pos: Vector2) -> void:
	spawn_position = pos
	_ice_creams_at_checkpoint = ice_creams_collected
	checkpoint_reached.emit()


## Dá velocidade extra por um tempo (ex.: sorvete de morango, gelo).
func apply_speed_boost(extra_speed: float, duration: float) -> void:
	var new_speed: float = minf(maxf(absf(velocity.x), base_speed) + extra_speed, max_speed)
	velocity.x = facing * new_speed
	boost_timer = maxf(boost_timer, duration)


## Leva um golpe: perde vida, é empurrado para longe de `from_x` e fica
## invulnerável por um tempo. Retorna false se estava invulnerável.
func take_hit(damage: float, from_x: float, knockback: Vector2) -> bool:
	if _invulnerable_timer > 0.0 or melt.is_melted:
		return false
	var dir: float = signf(global_position.x - from_x)
	if dir == 0.0:
		dir = -facing
	is_dashing = false
	velocity = Vector2(dir * knockback.x, -knockback.y)
	_hurt_timer = hurt_time
	_invulnerable_timer = invulnerable_time
	hurt.emit()
	melt.spend(damage)
	return true


func is_invulnerable() -> bool:
	return _invulnerable_timer > 0.0


## Liga/desliga o modo cena: sem controle do jogador e sem derreter.
func set_cutscene_mode(on: bool) -> void:
	controls_enabled = not on
	melt.frozen = on
	if on:
		is_dashing = false
		_jump_buffer_timer = 0.0


## Morreu (derreteu ou caiu): volta para o último checkpoint com a vida cheia.
func die() -> void:
	died.emit()
	respawn()


func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	boost_timer = 0.0
	is_dashing = false
	_hurt_timer = 0.0
	_invulnerable_timer = 0.0
	_ramp_lift = 0.0
	_set_crouch(false)
	melt.reset()
	give_dash_charge() # Renasce com o dash carregado.
	# Os sorvetes pegos depois do checkpoint voltam para o mapa, então saem do contador.
	ice_creams_collected = _ice_creams_at_checkpoint
	ice_creams_changed.emit(ice_creams_collected)
	camera.reset_smoothing()


# --- Internos ---

func _update_timers(delta: float, on_floor: bool) -> void:
	if on_floor:
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	if controls_enabled and Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time

	boost_timer = maxf(boost_timer - delta, 0.0)
	_hurt_timer = maxf(_hurt_timer - delta, 0.0)
	_invulnerable_timer = maxf(_invulnerable_timer - delta, 0.0)


func _apply_horizontal(delta: float, input_dir: int, on_floor: bool) -> void:
	var floor_normal: Vector2 = get_floor_normal() if on_floor else Vector2.UP
	var on_slope: bool = on_floor and absf(floor_normal.x) >= min_slope

	# Ladeira: puxa o boneco para baixo, mesmo sem apertar nada.
	if on_slope:
		var slope_force: float = slope_acceleration * floor_normal.x
		if is_crouching:
			slope_force *= crouch_slope_multiplier
		velocity.x += slope_force * delta
		var downhill: int = int(signf(floor_normal.x))
		if int(signf(velocity.x)) == downhill and absf(velocity.x) > base_speed:
			boost_timer = momentum_hold_time

	var moving_dir: int = int(signf(velocity.x))

	if input_dir != 0 and not is_crouching:
		var target: float = input_dir * base_speed
		if moving_dir != 0 and input_dir != moving_dir:
			# Invertendo a direção: freia forte.
			velocity.x = move_toward(velocity.x, target, turn_acceleration * delta)
		elif absf(velocity.x) < base_speed:
			var accel: float = ground_acceleration if on_floor else air_acceleration
			velocity.x = move_toward(velocity.x, target, accel * delta)
		elif boost_timer <= 0.0:
			# Acima da velocidade base: mantém o embalo e só perde devagar depois do tempo de boost.
			velocity.x = move_toward(velocity.x, target, momentum_decay * delta)
	elif not on_slope:
		if is_crouching and on_floor and absf(velocity.x) > base_speed:
			# Abaixado e rápido: desliza mantendo o embalo, igual a quem segura a direção.
			if boost_timer <= 0.0:
				velocity.x = move_toward(velocity.x, signf(velocity.x) * base_speed, momentum_decay * delta)
		else:
			var friction: float = air_friction
			if on_floor:
				friction = crouch_friction if is_crouching else ground_friction
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	velocity.x = clampf(velocity.x, -max_speed, max_speed)


func _apply_gravity(delta: float, on_floor: bool) -> void:
	if on_floor:
		return
	var g: float = gravity
	if velocity.y > 0.0:
		g *= fall_gravity_multiplier
	velocity.y = minf(velocity.y + g * delta, max_fall_speed)
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier


func _handle_jump() -> void:
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		# Pulando de uma rampa (ou logo depois de sair dela): pulo gigante.
		velocity.y = jump_velocity + _ramp_lift * ramp_jump_bonus
		_ramp_lift = 0.0
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		melt.spend(melt.jump_cost)


## Rampa: subindo uma ladeira que termina num buraco, o boneco é lançado
## para cima ao sair do topo (em vez de só cair).
func _update_ramp_launch(delta: float) -> void:
	var on_floor_now: bool = is_on_floor()
	if on_floor_now:
		var n: Vector2 = get_floor_normal()
		var going_uphill: bool = absf(n.x) >= min_slope and n.y < -0.5 and signf(velocity.x) == -signf(n.x)
		if going_uphill:
			_ramp_lift = -absf(velocity.x) * absf(n.x / n.y)
			_ramp_memory = 0.12
		else:
			_ramp_memory -= delta
			if _ramp_memory <= 0.0:
				_ramp_lift = 0.0
	elif _was_on_floor and _ramp_lift < 0.0 and velocity.y >= 0.0 and not is_dashing:
		# Acabou de sair do topo da rampa sem pular: lança.
		velocity.y = _ramp_lift * ramp_launch_multiplier
	_was_on_floor = on_floor_now


func _start_dash(dir: int) -> void:
	is_dashing = true
	_dash_timer = dash_duration
	has_dash_charge = false
	dash_charge_changed.emit(false)
	var speed: float = dash_speed
	if int(signf(velocity.x)) == dir:
		speed = maxf(speed, absf(velocity.x))
	velocity = Vector2(dir * minf(speed, max_speed), 0.0)
	melt.spend(melt.dash_cost)
	dashed.emit()


func _process_dash(delta: float) -> void:
	_dash_timer -= delta
	velocity.y = 0.0
	if _dash_timer <= 0.0 or is_on_wall():
		is_dashing = false
		boost_timer = momentum_hold_time


func _update_crouch(on_floor: bool) -> void:
	var wants_crouch: bool = controls_enabled and Input.is_action_pressed("crouch") and on_floor
	if wants_crouch == is_crouching:
		return
	if wants_crouch:
		_set_crouch(true)
	elif _can_stand():
		_set_crouch(false)


func _set_crouch(value: bool) -> void:
	is_crouching = value
	var shape: CapsuleShape2D = collision_shape.shape as CapsuleShape2D
	var h: float = _crouch_height if value else _stand_height
	shape.height = h
	collision_shape.position.y = -h / 2.0


func _can_stand() -> bool:
	return not test_move(global_transform, Vector2(0.0, -(_stand_height - _crouch_height)))


func _update_camera(delta: float) -> void:
	# Câmera olha um pouco à frente na direção do movimento (jogo rápido).
	var target: float = clampf(velocity.x * 0.25, -100.0, 100.0)
	camera.offset.x = lerpf(camera.offset.x, target, 1.0 - exp(-3.0 * delta))


func _update_visual(delta: float) -> void:
	var sx: float = 1.0
	var sy: float = 1.0
	if is_dashing:
		sx = 1.3
		sy = 0.8
	elif is_crouching:
		sy = 0.6
	# Encolhe conforme derrete (só visual, a colisão não muda).
	var size: float = lerpf(min_visual_scale, 1.0, melt.ratio())
	visual.scale = Vector2(facing * sx, sy) * size

	# Pisca enquanto está invulnerável.
	var blink: bool = _invulnerable_timer > 0.0 and fmod(_invulnerable_timer, 0.12) < 0.06
	visual.modulate.a = 0.25 if blink else 1.0

	# Inclina o boneco junto com a ladeira.
	var target_rot: float = 0.0
	if is_on_floor():
		target_rot = get_floor_normal().angle() + PI / 2.0
	visual.rotation = lerp_angle(visual.rotation, target_rot, 1.0 - exp(-15.0 * delta))
