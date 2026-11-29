class_name Player
extends CharacterBody2D
## Mr Snowman: andar com embalo, ladeiras, pulo, abaixar e dash.
## Todos os números de ajuste estão nos @export abaixo. Dá para mexer neles
## pelo Inspetor do Godot (selecione o nó Player) sem tocar no código.

## Emitido quando o dash começa (na Fase 2 vai custar vida).
signal dashed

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
@export var dash_cooldown: float = 0.35
@export var air_dashes: int = 1 ## Quantos dashes no ar por pulo.

@export_group("Outros")
@export var death_y: float = 1200.0 ## Se cair abaixo disso, volta para o ponto de início.

var facing: int = 1
var boost_timer: float = 0.0
var is_crouching: bool = false
var is_dashing: bool = false
var spawn_position: Vector2

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _air_dashes_left: int = 0
var _stand_height: float = 0.0
var _crouch_height: float = 16.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Node2D = $Visual
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	spawn_position = global_position
	collision_shape.shape = collision_shape.shape.duplicate()
	_stand_height = (collision_shape.shape as CapsuleShape2D).height
	_air_dashes_left = air_dashes


func _physics_process(delta: float) -> void:
	var input_dir: int = int(signf(Input.get_axis("move_left", "move_right")))
	var on_floor: bool = is_on_floor()

	_update_timers(delta, on_floor)
	if input_dir != 0:
		facing = input_dir

	# Dash: Espaço + A ou D. Espaço sozinho não faz nada.
	if Input.is_action_just_pressed("dash") and input_dir != 0 and can_dash():
		_start_dash(input_dir)

	if is_dashing:
		_process_dash(delta)
	else:
		_update_crouch(on_floor)
		_apply_horizontal(delta, input_dir, on_floor)
		_apply_gravity(delta, on_floor)
		_handle_jump()

	move_and_slide()

	if global_position.y > death_y:
		respawn()

	_update_camera(delta)
	_update_visual(delta)


# --- API pública (usada por sorvetes, checkpoints etc. nas próximas fases) ---

func can_dash() -> bool:
	if is_dashing or _dash_cooldown_timer > 0.0:
		return false
	return is_on_floor() or _air_dashes_left > 0


## Dá velocidade extra por um tempo (ex.: sorvete de morango, gelo).
func apply_speed_boost(extra_speed: float, duration: float) -> void:
	var new_speed: float = minf(maxf(absf(velocity.x), base_speed) + extra_speed, max_speed)
	velocity.x = facing * new_speed
	boost_timer = maxf(boost_timer, duration)


func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	boost_timer = 0.0
	is_dashing = false
	_set_crouch(false)
	camera.reset_smoothing()


# --- Internos ---

func _update_timers(delta: float, on_floor: bool) -> void:
	if on_floor:
		_coyote_timer = coyote_time
		_air_dashes_left = air_dashes
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time

	_dash_cooldown_timer = maxf(_dash_cooldown_timer - delta, 0.0)
	boost_timer = maxf(boost_timer - delta, 0.0)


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
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0


func _start_dash(dir: int) -> void:
	is_dashing = true
	_dash_timer = dash_duration
	if not is_on_floor():
		_air_dashes_left -= 1
	var speed: float = dash_speed
	if int(signf(velocity.x)) == dir:
		speed = maxf(speed, absf(velocity.x))
	velocity = Vector2(dir * minf(speed, max_speed), 0.0)
	dashed.emit()


func _process_dash(delta: float) -> void:
	_dash_timer -= delta
	velocity.y = 0.0
	if _dash_timer <= 0.0 or is_on_wall():
		is_dashing = false
		_dash_cooldown_timer = dash_cooldown
		boost_timer = momentum_hold_time


func _update_crouch(on_floor: bool) -> void:
	var wants_crouch: bool = Input.is_action_pressed("crouch") and on_floor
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
	visual.scale = Vector2(facing * sx, sy)

	# Inclina o boneco junto com a ladeira.
	var target_rot: float = 0.0
	if is_on_floor():
		target_rot = get_floor_normal().angle() + PI / 2.0
	visual.rotation = lerp_angle(visual.rotation, target_rot, 1.0 - exp(-15.0 * delta))
