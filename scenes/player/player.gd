class_name Player
extends CharacterBody2D
## Mr Snowman: andar com embalo, ladeiras, pulo, abaixar, slide e dash.
## Todos os números de ajuste estão nos @export abaixo. Dá para mexer neles
## pelo Inspetor do Godot (selecione o nó Player) sem tocar no código.
## A vida/derretimento fica no nó filho "Melt" (melt.gd).

## Emitido quando o dash começa.
signal dashed
## Emitido quando o slide começa.
signal slid
## Emitido quando o número de sorvetes coletados muda.
signal ice_creams_changed(count: int)
## Emitido quando o boneco morre (derreteu ou caiu num buraco).
signal died
## Emitido quando o boneco leva dano (mordida, churrasqueira...).
signal hurt
## Emitido quando passa por um checkpoint novo.
signal checkpoint_reached

@export_group("Andar")
@export var base_speed: float = 150.0          ## Velocidade inicial andando (pixels/segundo).
@export var max_run_speed: float = 260.0       ## Andando sempre para o mesmo lado, a velocidade sobe até aqui.
@export var run_speed_gain: float = 22.0       ## Quanto a velocidade andando sobe por segundo (150 → 260 em ~5 s).
@export var max_speed: float = 0.0             ## Limite absoluto de velocidade. 0 = sem limite (ladeira + slide + Soda + dash se somam).
@export var ground_acceleration: float = 900.0 ## Quão rápido chega na velocidade de corrida no chão.
@export var air_acceleration: float = 600.0    ## Controle no ar.
@export var turn_acceleration: float = 1800.0  ## Força de frenagem ao inverter a direção.
@export var ground_friction: float = 800.0     ## Freio ao soltar A/D no chão.
@export var crouch_friction: float = 160.0     ## Abaixado no plano: desliza mais antes de parar.
@export var air_friction: float = 120.0        ## Freio ao soltar A/D no ar.

@export_group("Embalo")
@export var momentum_hold_time: float = 1.2 ## Segundos que a velocidade extra dura (se continuar andando).
@export var momentum_decay: float = 150.0   ## Depois disso, quanto da velocidade extra perde por segundo (só no chão).

@export_group("Ladeiras")
@export var slope_acceleration: float = 750.0   ## Força da ladeira puxando para baixo.
@export var crouch_slope_multiplier: float = 1.8 ## Multiplicador ao segurar S na ladeira.
@export var min_slope: float = 0.1               ## Inclinação mínima para contar como ladeira.
@export var ramp_launch_multiplier: float = 1.0  ## Força do lançamento ao sair do topo de uma rampa subindo (1 = na inclinação da rampa).
@export var ramp_jump_bonus: float = 0.6         ## Quanto da força da rampa soma ao pulo (rampa + W = pulo gigante).

@export_group("Slide")
@export var slide_boost: float = 200.0     ## Velocidade extra do slide (S correndo).
@export var slide_duration: float = 0.4    ## Segundos que o boost do slide dura.
@export var slide_cooldown: float = 1.5    ## Segundos até poder dar outro slide.
@export var slide_min_speed: float = 120.0 ## Precisa estar pelo menos nessa velocidade para dar slide.
@export var slide_end_decay: float = 500.0 ## Depois do boost, quão rápido a velocidade extra do slide some.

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
@export var dash_cooldown: float = 2.0 ## Segundos para o dash recarregar depois de usar.

@export_group("Dano")
@export var invulnerable_time: float = 1.0 ## Segundos piscando sem levar dano depois de um golpe.
@export var hurt_time: float = 0.3         ## Segundos sem controle durante o empurrão.

@export_group("Atropelar")
@export var knock_min_speed: float = 300.0 ## Acima dessa velocidade, atropela lata de lixo e caixa de correio.
@export var knock_speed_loss: float = 0.2  ## Fração da velocidade perdida ao atropelar (0.2 = perde 20%).

@export_group("Câmera")
@export var camera_lookahead: float = 0.25      ## Quanto a câmera olha à frente por pixel/s de velocidade.
@export var camera_lookahead_max: float = 170.0 ## Máximo que a câmera olha à frente (a tela tem 480 px).
@export var camera_lookahead_speed: float = 3.0 ## Quão rápido a câmera ajusta o "olhar à frente".

@export_group("Loop")
@export var loop_exit_hold: float = 1.0 ## Segundos que a velocidade fica travada depois de sair do loop (mesmo soltando A/D).

@export_group("Curvas (estilo Sonic)")
## Subindo uma curva que fica mais íngreme que o chão normal (~50°) pelo menos nessa velocidade,
## o boneco gruda nela (parede, teto, meio-loop). Mais devagar, ele bate e para como antes.
@export var stick_min_speed: float = 200.0
@export var ceiling_min_speed: float = 250.0 ## No teto (de cabeça para baixo), abaixo dessa velocidade ele descola e cai.
@export var surface_exit_angle: float = 40.0 ## Curva ficou mais suave que isso (graus) → volta para a física normal.
## Primeira linha das peças de loop no atlas dos tiles (tools/generate_tiles.gd): só nelas o boneco gruda.
const LOOP_ATLAS_FIRST_ROW := 12

@export_group("Outros")
@export var death_y: float = 1200.0 ## Se cair abaixo disso, morre (buraco).
@export var min_visual_scale: float = 0.6 ## Tamanho do boneco quase derretido (1 = normal).

var facing: int = 1
var boost_timer: float = 0.0
var is_crouching: bool = false
var is_dashing: bool = false
var ice_creams_collected: int = 0
## false durante cenas (cutscenes): o jogador não controla o boneco.
var controls_enabled: bool = true
## Onde o boneco renasce. Os checkpoints atualizam isso.
var spawn_position: Vector2
## Para que lado o boneco olha ao renascer (1 = direita, -1 = esquerda).
var spawn_facing: int = 1

## Quantos sorvetes tinha ao passar no último checkpoint (o contador volta para isso ao morrer).
var _ice_creams_at_checkpoint: int = 0
## Sugar Rush (latinha de Soda): quanto tempo ainda dura, quanto durava no começo e o que ele dá.
var _rush_timer: float = 0.0
var _rush_duration: float = 1.0
var _rush_acceleration: float = 1.0
var _rush_max_run_speed: float = 0.0
## Velocidade de corrida atual: sobe de base_speed até max_run_speed andando sem parar.
var _run_speed: float = 150.0

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _slide_timer: float = 0.0
var _slide_cooldown_timer: float = 0.0
var _slide_fade_timer: float = 0.0
## Velocidade que tinha antes do slide: o fim do slide só tira os +200 dele, não o embalo de antes.
var _pre_slide_speed: float = 0.0
var _was_on_floor: bool = false
## Velocidade para cima que a rampa daria agora (negativa = para cima; 0 fora de rampa).
var _ramp_lift: float = 0.0
## Lembra da rampa por um instante (na quina do topo o chão "parece" outro).
var _ramp_memory: float = 0.0
var _hurt_timer: float = 0.0
var _invulnerable_timer: float = 0.0
## Motivo da última morte (chave usada em DEATH_*: HOLE, MELTED, DOG, RAT, CIA, GRILL, CHECKPOINT).
## Lido pelo HUD (contagem por motivo) quando `died` é emitido.
var last_death_reason: String = ""
## Quem deu o último golpe (DOG, RAT, CIA, GRILL...) e há quanto tempo (s). Derreter logo depois
## de um golpe conta como morte por ele (`HIT_BLAME_TIME`).
var _last_hit_source: String = ""
var _last_hit_age: float = INF
var _death_label: Label ## Motivo da morte em cima da cabeça (criado na primeira morte).
var _death_tween: Tween
const DEATH_TEXT_TIME: float = 2.5 ## Segundos com o motivo da morte na tela (antes de sumir).
const HIT_BLAME_TIME: float = 3.0
var _stand_height: float = 0.0
var _crouch_height: float = 16.0
## true no frame em que atropelou um obstáculo (ignora o "bateu na parede").
var _knocked: bool = false
## Loop em que o boneco está dando a volta agora (null = fora de loop).
var _loop: SpeedLoop = null
var _loop_offset: float = 0.0
var _loop_speed: float = 0.0
var _loop_rotation: float = 0.0
## Depois de sair do loop: mantém a velocidade enquanto for > 0.
var _loop_exit_timer: float = 0.0
## Grudado numa curva íngreme (estilo Sonic): anda pela superfície, ignorando a física normal.
var _on_surface: bool = false
var _surface_speed: float = 0.0 ## Velocidade ao longo da superfície (sinal = sentido da tangente).
var _surface_normal: Vector2 = Vector2.UP
## Escadas rolantes encostando no boneco (avisadas pela própria escada) e a que está sob os pés agora.
var _escalators: Array[Conveyor] = []
var _escalator: Conveyor = null

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Node2D = $Visual
@onready var camera: Camera2D = $Camera2D
@onready var melt: Melt = $Melt


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	_run_speed = base_speed
	collision_shape.shape = collision_shape.shape.duplicate()
	_stand_height = (collision_shape.shape as CapsuleShape2D).height
	melt.melted.connect(die)


func _physics_process(delta: float) -> void:
	var input_dir: int = 0
	if controls_enabled:
		input_dir = int(signf(Input.get_axis("move_left", "move_right")))
	var on_floor: bool = is_on_floor()

	_update_timers(delta, on_floor)
	_escalator = _escalator_under_feet(on_floor)
	if input_dir != 0:
		facing = input_dir
	_update_loop_layers()

	if _loop:
		_process_loop(delta)
		_update_camera(delta)
		_update_visual(delta)
		return
	if _on_surface:
		_process_surface(delta)
		_update_camera(delta)
		_update_visual(delta)
		return

	# Dash: sempre na direção em que o boneco está olhando. Recarrega sozinho.
	if controls_enabled and Input.is_action_just_pressed("dash") and can_dash() and _hurt_timer <= 0.0:
		_start_dash(facing)

	# Slide: apertar S correndo.
	if controls_enabled and Input.is_action_just_pressed("crouch") and can_slide() and not is_dashing and _hurt_timer <= 0.0:
		_start_slide()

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

	var speed_before: float = velocity.x
	_move_with_escalator(on_floor)
	if _try_stick_to_curve(speed_before, on_floor):
		_update_camera(delta)
		_update_visual(delta)
		return
	_update_ramp_launch(delta)
	_knocked = _try_knock_over(speed_before)

	# Bateu num obstáculo andando: perde a velocidade de corrida acumulada.
	if not _knocked and is_on_wall() and input_dir != 0 and signf(get_wall_normal().x) == -input_dir:
		_run_speed = base_speed

	if global_position.y > death_y:
		die("HOLE")

	_update_camera(delta)
	_update_visual(delta)


# --- API pública (usada por coletáveis, inimigos, checkpoints etc.) ---

func can_dash() -> bool:
	return not is_dashing and _dash_cooldown_timer <= 0.0


## Recarga do dash: 1.0 = pronto, 0.0 = acabou de usar.
func dash_ready_ratio() -> float:
	if dash_cooldown <= 0.0:
		return 1.0
	return 1.0 - clampf(_dash_cooldown_timer / dash_cooldown, 0.0, 1.0)


## Deixa o dash pronto na hora (checkpoint, renascer).
func refill_dash() -> void:
	_dash_cooldown_timer = 0.0


## Slide só no chão plano: na ladeira, S continua sendo "descer mais rápido" (sem custo).
func can_slide() -> bool:
	if not is_on_floor() or _slide_cooldown_timer > 0.0 or absf(velocity.x) < slide_min_speed:
		return false
	return absf(get_floor_normal().x) < min_slope


func is_sliding() -> bool:
	return _slide_timer > 0.0


func add_ice_cream() -> void:
	ice_creams_collected += 1
	ice_creams_changed.emit(ice_creams_collected)


## Salva o checkpoint: onde renascer e quantos sorvetes tinha neste momento.
func set_checkpoint(pos: Vector2) -> void:
	spawn_position = pos
	# Renasce olhando para o lado em que estava indo (o mapa faz zigue-zague).
	spawn_facing = facing
	_ice_creams_at_checkpoint = ice_creams_collected
	checkpoint_reached.emit()


## Dá velocidade extra por um tempo (ex.: latinha de Soda, gelo).
func apply_speed_boost(extra_speed: float, duration: float) -> void:
	var new_speed: float = _cap(maxf(absf(velocity.x), _run_speed) + extra_speed)
	velocity.x = facing * new_speed
	boost_timer = maxf(boost_timer, duration)


## Sugar Rush (latinha de Soda). `multiplier` 4.0 = +300% de aceleração (no chão, no ar e na subida
## da velocidade de corrida). A corrida pode subir até `top_run_speed`, e golpes tiram vida mas não empurram.
func start_sugar_rush(multiplier: float, duration: float, top_run_speed: float) -> void:
	_rush_acceleration = multiplier
	_rush_max_run_speed = top_run_speed
	_rush_duration = duration
	_rush_timer = duration


func is_sugar_rushing() -> bool:
	return _rush_timer > 0.0


## Quanto falta do Sugar Rush: 1.0 = acabou de começar, 0.0 = acabou.
func sugar_rush_ratio() -> float:
	return clampf(_rush_timer / _rush_duration, 0.0, 1.0)


## Multiplicador de aceleração valendo agora (1 = normal).
func acceleration_multiplier() -> float:
	return _rush_acceleration if is_sugar_rushing() else 1.0


## Até onde a velocidade de corrida pode subir agora.
func top_run_speed() -> float:
	return maxf(max_run_speed, _rush_max_run_speed) if is_sugar_rushing() else max_run_speed


## Chamados pela escada rolante quando o boneco encosta / sai dela.
func enter_escalator(escalator: Conveyor) -> void:
	if not _escalators.has(escalator):
		_escalators.append(escalator)


func exit_escalator(escalator: Conveyor) -> void:
	_escalators.erase(escalator)


func is_on_escalator() -> bool:
	return _escalator != null


## Multidão (fase 2): não deixa passar de `max_speed` e a velocidade de corrida volta ao começo.
## Chamado a cada quadro enquanto o boneco está no meio do povo. O dash e o Sugar Rush (latinha de Soda) passam.
func limit_speed(max_speed: float) -> void:
	if is_dashing or is_sugar_rushing():
		return
	if absf(velocity.x) > max_speed:
		velocity.x = signf(velocity.x) * max_speed
	_run_speed = base_speed
	boost_timer = 0.0


## Leva um golpe: perde vida, é empurrado para longe de `from_x` e fica
## invulnerável por um tempo. No Sugar Rush perde vida, mas não é empurrado nem perde a velocidade.
## `source` = quem bateu (DOG, RAT, CIA, GRILL...), para o motivo da morte. Retorna false se estava invulnerável.
func take_hit(damage: float, from_x: float, knockback: Vector2, source: String = "") -> bool:
	# Durante cenas (cutscenes) nada machuca nem empurra o boneco (ex.: cachorro chegando no final).
	if _invulnerable_timer > 0.0 or melt.is_melted or not controls_enabled:
		return false
	if not is_sugar_rushing():
		var dir: float = signf(global_position.x - from_x)
		if dir == 0.0:
			dir = -facing
		is_dashing = false
		_slide_timer = 0.0
		_run_speed = base_speed
		velocity = Vector2(dir * knockback.x, -knockback.y)
		_hurt_timer = hurt_time
	_invulnerable_timer = invulnerable_time
	_last_hit_source = source
	_last_hit_age = 0.0
	hurt.emit()
	melt.spend(damage)
	return true


## Preso (ex.: bote do agente): fica parado e sem controle por `seconds`.
func hold(seconds: float) -> void:
	velocity.x = 0.0
	_hurt_timer = maxf(_hurt_timer, seconds)


func is_invulnerable() -> bool:
	return _invulnerable_timer > 0.0


## Liga/desliga o modo cena: sem controle do jogador e sem derreter.
func set_cutscene_mode(on: bool) -> void:
	controls_enabled = not on
	melt.frozen = on
	if on:
		is_dashing = false
		_slide_timer = 0.0
		_jump_buffer_timer = 0.0


## Morreu: volta para o último checkpoint com a vida cheia. `reason` = motivo (HOLE, CHECKPOINT...);
## vazio = derreteu (vira DOG/RAT/CIA/GRILL se foi logo depois de um golpe deles, senão MELTED).
## Renasce na hora e o motivo aparece em cima da cabeça (não aparece no CHECKPOINT = R / menu).
func die(reason: String = "") -> void:
	if reason == "":
		reason = _last_hit_source if _last_hit_source != "" and _last_hit_age <= HIT_BLAME_TIME else "MELTED"
	last_death_reason = reason
	_last_hit_source = ""
	_last_hit_age = INF
	died.emit()
	respawn()
	if reason != "CHECKPOINT":
		_show_death_reason(reason)


## Texto do motivo da morte em cima da cabeça (DEATH_<motivo>): fica um tempo e some.
func _show_death_reason(reason: String) -> void:
	if _death_label == null:
		_death_label = Label.new()
		_death_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_death_label.size = Vector2(240, 12)
		_death_label.position = Vector2(-120, -52)
		_death_label.z_index = 20
		_death_label.add_theme_font_size_override("font_size", 8)
		_death_label.add_theme_color_override("font_color", Color("ffd0c4"))
		_death_label.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.05))
		_death_label.add_theme_constant_override("outline_size", 4)
		add_child(_death_label)
	_death_label.text = tr("DEATH_" + reason)
	_death_label.modulate.a = 1.0
	_death_label.visible = true
	if _death_tween:
		_death_tween.kill()
	_death_tween = create_tween()
	_death_tween.tween_interval(DEATH_TEXT_TIME)
	_death_tween.tween_property(_death_label, "modulate:a", 0.0, 0.4)
	_death_tween.tween_callback(_death_label.hide)


func respawn() -> void:
	global_position = spawn_position
	facing = spawn_facing
	velocity = Vector2.ZERO
	boost_timer = 0.0
	_rush_timer = 0.0
	is_dashing = false
	_run_speed = base_speed
	_slide_timer = 0.0
	_slide_fade_timer = 0.0
	_slide_cooldown_timer = 0.0
	_hurt_timer = 0.0
	_invulnerable_timer = 0.0
	_ramp_lift = 0.0
	_loop = null
	_loop_exit_timer = 0.0
	_on_surface = false
	_set_crouch(false)
	melt.reset()
	refill_dash() # Renasce com o dash pronto.
	# Os sorvetes pegos depois do checkpoint voltam para o mapa, então saem do contador.
	ice_creams_collected = _ice_creams_at_checkpoint
	ice_creams_changed.emit(ice_creams_collected)
	camera.offset.x = 0.0
	camera.reset_smoothing()


## Começa a dar a volta num loop (chamado pelo SpeedLoop). Mantém a velocidade de entrada.
func start_loop(loop: SpeedLoop, offset: float, speed: float) -> void:
	_loop = loop
	_loop_offset = offset
	_loop_speed = speed
	_on_surface = false
	is_dashing = false
	_slide_timer = 0.0
	_set_crouch(false)


## Loop de tiles (troca de camada estilo Sonic): os quartos de BAIXO do loop ficam nas camadas 5
## (baixo-esquerda) e 6 (baixo-direita). O boneco só bate no quarto do lado para onde está indo
## (sobe por ele) e atravessa o outro (é por ali que ele entra no loop).
func _update_loop_layers() -> void:
	set_collision_mask_value(5, facing < 0)
	set_collision_mask_value(6, facing > 0)


func is_on_loop() -> bool:
	return _loop != null


## Grudado numa curva íngreme (parede/teto) com a física estilo Sonic.
func is_on_surface() -> bool:
	return _on_surface


# --- Internos ---

## Estava no chão subindo rápido e a curva ficou íngreme demais para a física normal (virou "parede"):
## gruda nela. Retorna true se grudou.
func _try_stick_to_curve(speed_before: float, was_on_floor: bool) -> bool:
	if not was_on_floor or absf(speed_before) < stick_min_speed:
		return false
	for i in get_slide_collision_count():
		var col: KinematicCollision2D = get_slide_collision(i)
		var n: Vector2 = col.get_normal()
		# Só curvas do terreno, ainda viradas um pouco para cima (parede reta não conta), contra o movimento.
		var tiles := col.get_collider() as TileMapLayer
		if tiles == null:
			continue
		# Só as peças de loop (linha 12+ do atlas) têm curva mais íngreme que 45°. Quinas de degrau/buraco não contam.
		var cell: Vector2i = tiles.local_to_map(tiles.to_local(col.get_position() - n * 2.0)) # um pouco para dentro do sólido
		if tiles.get_cell_atlas_coords(cell).y < LOOP_ATLAS_FIRST_ROW:
			continue
		if n.y > -0.05 or n.y < -0.7 or signf(n.x) != -signf(speed_before):
			continue
		# Confirma que embaixo dos pés é mesmo uma curva íngreme (e não a quina de um degrau ou buraco).
		var hit: Dictionary = _probe_surface(global_position, n)
		if hit.is_empty() or hit.normal.y < -0.7 or hit.normal.y > -0.05:
			continue
		n = hit.normal
		var t := Vector2(-n.y, n.x)
		_on_surface = true
		_surface_normal = n
		_surface_speed = absf(speed_before) * signf(t.x * speed_before)
		is_dashing = false
		_slide_timer = 0.0
		_set_crouch(false)
		global_position = hit.position
		velocity = Vector2(-_surface_normal.y, _surface_normal.x) * _surface_speed
		_loop_rotation = _surface_normal.angle() + PI / 2.0
		return true
	return false


## Anda pela superfície: a gravidade freia subindo e acelera descendo. Solta quando a curva acaba,
## quando fica devagar no teto, ou quando a curva volta a ser um chão normal.
func _process_surface(delta: float) -> void:
	var n: Vector2 = _surface_normal
	var t := Vector2(-n.y, n.x)
	_surface_speed += gravity * t.y * delta
	# Pulo: sai da superfície para "fora" dela (no teto, pula para baixo).
	if controls_enabled and Input.is_action_just_pressed("jump"):
		_leave_surface(t * _surface_speed - n * jump_velocity)
		return
	var p: Vector2 = global_position + t * _surface_speed * delta
	var hit: Dictionary = _probe_surface(p, n)
	if hit.is_empty():
		# A curva acabou (ex.: borda de um half-pipe): voa na direção em que estava indo.
		global_position = p
		_leave_surface(t * _surface_speed)
		return
	global_position = hit.position
	n = hit.normal
	_surface_normal = n
	t = Vector2(-n.y, n.x)
	velocity = t * _surface_speed
	_loop_rotation = n.angle() + PI / 2.0
	if n.y > 0.3 and absf(_surface_speed) < ceiling_min_speed:
		_leave_surface(velocity) # devagar demais no teto: descola e cai
	elif n.y < -cos(deg_to_rad(surface_exit_angle)):
		_leave_surface(velocity) # de volta a um chão normal


func _leave_surface(new_velocity: Vector2) -> void:
	_on_surface = false
	# Grudado, só os pés encostam; o corpo (em pé) entra na parede/teto. Afasta para o lado aberto,
	# senão a física empurra o boneco para o lado errado (para fora do loop).
	var n: Vector2 = _surface_normal
	var capsule := collision_shape.shape as CapsuleShape2D
	var r: float = capsule.radius
	var reach: float = r + maxf(r * n.y, (capsule.height - r) * n.y) # quanto o corpo passa da superfície
	global_position += n * (reach + 1.0)
	velocity = new_velocity
	_was_on_floor = false # não conta como "saiu do topo da rampa"
	_ramp_lift = 0.0
	boost_timer = maxf(boost_timer, momentum_hold_time)


## Procura a superfície embaixo dos pés (na direção contrária à normal), com dois raios
## lado a lado para a inclinação sair suave. Vazio = não tem superfície ali.
func _probe_surface(p: Vector2, n: Vector2) -> Dictionary:
	var t := Vector2(-n.y, n.x)
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var hits: Array[Dictionary] = []
	for side in [-3.0, 3.0]:
		var o: Vector2 = p + t * side
		var query := PhysicsRayQueryParameters2D.create(o + n * 16.0, o - n * 20.0, collision_mask, [get_rid()])
		var h: Dictionary = space.intersect_ray(query)
		if not h.is_empty():
			hits.append(h)
	if hits.size() == 2:
		var dir: Vector2 = (hits[1].position - hits[0].position).normalized()
		return {"position": (hits[0].position + hits[1].position) / 2.0, "normal": Vector2(dir.y, -dir.x)}
	if hits.size() == 1:
		return {"position": hits[0].position, "normal": hits[0].normal}
	return {}

## Segue o caminho do loop sozinho; no fim, solta o boneco com a mesma velocidade.
func _process_loop(delta: float) -> void:
	_loop_offset += _loop_speed * delta
	var tangent: Vector2 = _loop.tangent_at(_loop_offset)
	velocity = tangent * _loop_speed
	if _loop_offset >= _loop.length():
		global_position = _loop.point_at(_loop.length())
		facing = _loop.exit_direction()
		_loop_exit_timer = loop_exit_hold
		boost_timer = maxf(boost_timer, loop_exit_hold + momentum_hold_time)
		_loop = null
		return
	global_position = _loop.point_at(_loop_offset)
	# Pés no trilho, cabeça para o "para cima" do trilho (no loop: para o centro).
	_loop_rotation = _loop.up_at(_loop_offset).angle() + PI / 2.0


## A escada rolante em que o boneco está pisando (o chão tem a mesma inclinação dela), ou null.
func _escalator_under_feet(on_floor: bool) -> Conveyor:
	return Conveyor.under_feet(self, _escalators) if on_floor else null


## move_and_slide() + a escada rolante levando o boneco (parado = só a escada leva).
## Pulando da escada, leva junto o empurrão dela para o lado.
func _move_with_escalator(on_floor: bool) -> void:
	if _escalator == null or not on_floor or is_dashing:
		move_and_slide()
		return
	if velocity.y < 0.0 and _jump_buffer_timer <= 0.0 and _coyote_timer <= 0.0:
		# Acabou de pular: o empurrão da escada vira parte do pulo.
		velocity.x += _escalator.carry_velocity().x
		move_and_slide()
		return
	move_and_slide()
	_escalator.carry(self, get_physics_process_delta_time())


## Correndo rápido contra um obstáculo pequeno (lata de lixo, caixa de correio):
## derruba ele e perde só um pouco de velocidade. Devagar, ele bloqueia normalmente.
func _try_knock_over(speed_before: float) -> bool:
	if absf(speed_before) < knock_min_speed:
		return false
	var knocked: bool = false
	for i in get_slide_collision_count():
		var obstacle := get_slide_collision(i).get_collider() as Obstacle
		if obstacle and obstacle.can_be_knocked() and signf(obstacle.global_position.x - global_position.x) == signf(speed_before):
			obstacle.knock_over(signf(speed_before))
			knocked = true
	if knocked:
		velocity.x = speed_before * (1.0 - knock_speed_loss)
	return knocked


func _update_timers(delta: float, on_floor: bool) -> void:
	if on_floor:
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)
	if controls_enabled and Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time

	boost_timer = maxf(boost_timer - delta, 0.0)
	_rush_timer = maxf(_rush_timer - delta, 0.0)
	# O Sugar Rush acabou: a corrida volta ao limite normal (o embalo cai aos poucos no chão).
	_run_speed = minf(_run_speed, top_run_speed())
	_hurt_timer = maxf(_hurt_timer - delta, 0.0)
	_invulnerable_timer = maxf(_invulnerable_timer - delta, 0.0)
	_last_hit_age += delta
	_dash_cooldown_timer = maxf(_dash_cooldown_timer - delta, 0.0)
	_slide_timer = maxf(_slide_timer - delta, 0.0)
	_slide_cooldown_timer = maxf(_slide_cooldown_timer - delta, 0.0)
	_slide_fade_timer = maxf(_slide_fade_timer - delta, 0.0)
	_loop_exit_timer = maxf(_loop_exit_timer - delta, 0.0)


func _apply_horizontal(delta: float, input_dir: int, on_floor: bool) -> void:
	# Acabou de sair do loop: mantém a velocidade (só freia se o jogador apertar para o outro lado).
	if _loop_exit_timer > 0.0 and input_dir != -int(signf(velocity.x)):
		return

	var floor_normal: Vector2 = get_floor_normal() if on_floor else Vector2.UP
	# Na escada rolante a ladeira não puxa: ela é tratada como chão plano (quem leva é a escada).
	var on_slope: bool = on_floor and absf(floor_normal.x) >= min_slope and _escalator == null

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
		var target: float = input_dir * _run_speed
		if moving_dir != 0 and input_dir != moving_dir:
			# Invertendo a direção: freia forte e perde a velocidade de corrida.
			_run_speed = base_speed
			velocity.x = move_toward(velocity.x, input_dir * base_speed, turn_acceleration * delta)
		elif absf(velocity.x) < _run_speed:
			var accel: float = ground_acceleration if on_floor else air_acceleration
			accel *= acceleration_multiplier()
			velocity.x = move_toward(velocity.x, target, accel * delta)
		elif boost_timer <= 0.0 and on_floor:
			# Acima da velocidade de corrida: mantém o embalo e, no chão, vai perdendo aos poucos.
			velocity.x = move_toward(velocity.x, target, momentum_decay * delta)
		# Correndo sem parar para o mesmo lado: a velocidade de corrida vai subindo.
		if on_floor and absf(velocity.x) >= _run_speed - 5.0:
			_run_speed = minf(_run_speed + run_speed_gain * acceleration_multiplier() * delta, top_run_speed())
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
		if input_dir == 0 and absf(velocity.x) < base_speed:
			_run_speed = base_speed # Parou: volta para a velocidade inicial.

	# Fim do slide: os +200 dele somem rápido (o boost "dura pouquinho"),
	# mas o embalo que já tinha antes (ex.: da ladeira) continua.
	var slide_floor: float = maxf(_pre_slide_speed, _run_speed)
	if _slide_timer <= 0.0 and _slide_fade_timer > 0.0 and not on_slope and absf(velocity.x) > slide_floor:
		velocity.x = move_toward(velocity.x, signf(velocity.x) * slide_floor, slide_end_decay * delta)

	velocity.x = signf(velocity.x) * _cap(absf(velocity.x))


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
	if _escalator:
		# Escada rolante não é rampa: chegar no topo dela não lança o boneco.
		_ramp_lift = 0.0
		_ramp_memory = 0.0
	elif on_floor_now:
		var n: Vector2 = get_floor_normal()
		var going_uphill: bool = absf(n.x) >= min_slope and n.y < -0.5 and signf(velocity.x) == -signf(n.x)
		if going_uphill:
			var lift: float = -absf(velocity.x) * absf(n.x / n.y)
			# Na quina do topo o chão "parece" quase plano: não deixa isso enfraquecer o lançamento.
			if _ramp_memory > 0.0 and lift > _ramp_lift:
				_ramp_memory -= delta
			else:
				_ramp_lift = lift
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
	_dash_cooldown_timer = dash_cooldown
	var speed: float = dash_speed
	if int(signf(velocity.x)) == dir:
		speed = maxf(speed, absf(velocity.x))
	velocity = Vector2(dir * _cap(speed), 0.0)
	melt.spend(melt.dash_cost)
	dashed.emit()


func _process_dash(delta: float) -> void:
	_dash_timer -= delta
	velocity.y = 0.0
	if _dash_timer <= 0.0 or (is_on_wall() and not _knocked):
		is_dashing = false
		boost_timer = momentum_hold_time


## Slide (estilo Apex): boost forte e curtinho na direção em que está correndo.
func _start_slide() -> void:
	var dir: float = signf(velocity.x)
	_pre_slide_speed = absf(velocity.x)
	velocity.x = dir * _cap(absf(velocity.x) + slide_boost)
	melt.spend(melt.slide_cost)
	_slide_timer = slide_duration
	_slide_fade_timer = slide_duration + 0.6
	_slide_cooldown_timer = slide_cooldown
	boost_timer = maxf(boost_timer, slide_duration)
	_set_crouch(true)
	slid.emit()


## Aplica o limite de velocidade (se max_speed for 0, não tem limite).
func _cap(speed: float) -> float:
	return minf(speed, max_speed) if max_speed > 0.0 else speed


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
	# Câmera olha à frente na direção do movimento: quanto mais rápido, mais longe (estilo Sonic).
	# No loop, continua olhando para onde o loop leva (senão a câmera balança no topo da volta).
	var speed_x: float = _loop_speed * _loop.exit_direction() if _loop else velocity.x
	var target: float = clampf(speed_x * camera_lookahead, -camera_lookahead_max, camera_lookahead_max)
	# A suavização deixa a câmera "atrasada" atrás do boneco em alta velocidade
	# (atraso ≈ velocidade / smoothing). Compensa isso para o olhar à frente valer de verdade.
	if not _loop and camera.position_smoothing_enabled and camera.position_smoothing_speed > 0.0:
		target += velocity.x / camera.position_smoothing_speed
	camera.offset.x = lerpf(camera.offset.x, target, 1.0 - exp(-camera_lookahead_speed * delta))


func _update_visual(delta: float) -> void:
	var sx: float = 1.0
	var sy: float = 1.0
	if is_dashing:
		sx = 1.3
		sy = 0.8
	elif is_sliding():
		sx = 1.25
		sy = 0.55
	elif is_crouching:
		sy = 0.6
	# Encolhe conforme derrete (só visual, a colisão não muda).
	var size: float = lerpf(min_visual_scale, 1.0, melt.ratio())
	visual.scale = Vector2(facing * sx, sy) * size

	# Pisca enquanto está invulnerável.
	var blink: bool = _invulnerable_timer > 0.0 and fmod(_invulnerable_timer, 0.12) < 0.06
	visual.modulate.a = 0.25 if blink else 1.0

	# Inclina o boneco junto com a ladeira.
	if _loop or _on_surface:
		# Gira rápido (mas não instantâneo): na descida com curva o boneco dá uma cambalhota.
		visual.rotation = lerp_angle(visual.rotation, _loop_rotation, 1.0 - exp(-30.0 * delta))
		return
	var target_rot: float = 0.0
	if is_on_floor():
		target_rot = get_floor_normal().angle() + PI / 2.0
	visual.rotation = lerp_angle(visual.rotation, target_rot, 1.0 - exp(-15.0 * delta))
