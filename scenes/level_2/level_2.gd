extends Node2D
## Fase 2 — O Aeroporto. Roteiro em docs/roteiro_fase2.md (esboço: docs/mapa_fase2_esboco.png).
## Zigue-zague descendo 3 andares: saguão (→), área de espera (←), bagagens e portões (→).
##
## Cenas desta fase (todas pelos nós da cena, dá para mover no editor):
## - Abertura: o ônibus (Props/Bus) vai embora.
## - Triggers/Info (DialogueTrigger): conversa com a atendente; no fim os agentes do saguão
##   (Enemies/AgentsHall) aparecem, falam e começam a perseguir.
## - `give_up_area` (padrão: a multidão CrowdCheckIn5): os agentes do saguão correm até essa área
##   (o meio dela + `give_up_offset`) e ficam lá de vez pegando fôlego. Só voltam a perseguir se o
##   boneco morrer antes do próximo checkpoint.
## - `window_area` (padrão: o quiosque Kiosk2): o boneco anda até a janela (`window_x`), olha os aviões
##   e comenta (uma vez só). Depois disso a `window_opens_escalator` (Escalator2) vira só desenho:
##   o boneco atravessa ela para o outro lado (antes ela é sólida, é por onde ele desce).
## - `corner_door` (padrão: a porta Door): chegando perto dela, os agentes (Enemies/AgentsCorner, criados
##   pelo script se não existirem; só aparecem nesta cena) encurralam o boneco e atiram (é só piada).
##   O zelador com a vassoura abre a porta e reclama do barulho; o boneco foge descendo as ladeiras
##   e os agentes perseguem (somem no próximo checkpoint).
## - Triggers/Boarding: entra no avião do portão 8 (Cairo); os agentes (Enemies/AgentsBaggage) chegam atrasados.

const FALL_MARGIN := 300.0

## Ligado: a câmera segue o boneco para qualquer lugar. Desligado: para nas bordas do mapa pintado.
@export var camera_follow_everywhere: bool = true

@export_group("Eventos")
## Área (Area2D) onde os agentes do saguão desistem: param, pegam fôlego e somem.
@export_node_path("Area2D") var give_up_area: NodePath = ^"Obstacles/CrowdCheckIn5"
## Os agentes param de vez no meio da `give_up_area` + isso (x); o segundo fica `give_up_spacing` px atrás.
@export var give_up_offset: float = 0.0
@export var give_up_spacing: float = 24.0
## Área (Area2D) que dispara a cena da janela (o boneco olha os aviões).
@export_node_path("Area2D") var window_area: NodePath = ^"Checkpoints/Kiosk2"
@export var window_x: float = 3612.0 ## Posição x onde o boneco para, de frente para a janela.
@export var window_facing: int = 1 ## Para que lado fica a janela (1 = direita, -1 = esquerda).
@export var window_walk_speed: float = 110.0
## Escada rolante que dá para atravessar depois da cena da janela.
@export_node_path("Escalator") var window_opens_escalator: NodePath = ^"Obstacles/Escalator2"
@export_group("Beco (cena do tiro)")
## Porta onde o boneco é encurralado. Chegando perto dela começa a cena: os agentes aparecem atrás
## dele e atiram, o zelador abre a porta e reclama do barulho, e o boneco foge pelas ladeiras
## com os agentes atrás (seguem as pegadas dele; somem no próximo checkpoint).
@export_node_path("Prop") var corner_door: NodePath = ^"Door"
@export var corner_trigger_distance: float = 40.0 ## A cena começa com o boneco a essa distância (x) da porta.
## Onde os agentes param (px do boneco, do lado contrário ao da porta). Um por agente.
@export var corner_agent_offsets: Array[float] = [70.0, 96.0]
## Velocidade com que os agentes entram andando na cena do beco (px/s).
@export var corner_walk_speed: float = 80.0
## Grupo de agentes (em Enemies) que persegue o boneco até a porta; some quando ele chega nela.
@export var corner_chasers: String = "AgentsCorridor"
## Morrendo depois do beco (checkpoint novo), os agentes do beco aparecem a essa distância atrás dele (fora da tela).
@export var corner_offscreen_distance: float = 300.0
@export_group("")

const AGENT_SCENE := preload("res://scenes/level_2/enemies/agent.tscn")
const JANITOR_BROOM_SCENE := preload("res://scenes/level_2/parts/janitor_broom.tscn")

var _corner_done: bool = false
var _corner_busy: bool = false
var _corner_janitor: Janitor
var _corner_spawn: Vector2 ## Checkpoint do boneco na hora da cena do beco.
var _chaser_starts: Array[Vector2] = [] ## Onde estavam os agentes do corredor quando o boneco chegou na porta.
var _agents_gave_up: bool = false
var _give_up_spawn: Vector2 ## Checkpoint do boneco na hora em que os agentes desistiram.
var _window_done: bool = false
var _ending: bool = false

@onready var player: Player = $Player
@onready var terrain: TileMapLayer = $Terrain
@onready var hud: Hud = $HUD
@onready var end_screen: CanvasLayer = $EndScreen


func _ready() -> void:
	_setup_corner()
	_fit_to_map()
	SpeedLoop.spawn_from_terrain(terrain, $Rails)
	var info := get_node_or_null("Triggers/Info") as DialogueTrigger
	if info:
		info.finished.connect(_on_info_finished)
	var boarding := get_node_or_null("Triggers/Boarding") as Area2D
	if boarding:
		boarding.body_entered.connect(_on_boarding_entered)
	var chute_hint := get_node_or_null("Hints/HintChute") as CanvasItem
	if chute_hint:
		chute_hint.visible = false
	var give_up := get_node_or_null(give_up_area) as Area2D
	if give_up:
		give_up.body_entered.connect(_on_give_up_entered)
	var window := get_node_or_null(window_area) as Area2D
	if window:
		window.body_entered.connect(_on_window_entered)
	player.died.connect(_on_player_died)
	if GameSettings.cutscenes_enabled:
		_play_intro.call_deferred()


func _fit_to_map() -> void:
	var used: Rect2i = terrain.get_used_rect()
	var tile: Vector2i = terrain.tile_set.tile_size
	var bottom: float = used.end.y * tile.y
	if not camera_follow_everywhere:
		player.camera.limit_left = used.position.x * tile.x
		player.camera.limit_right = used.end.x * tile.x
		player.camera.limit_bottom = int(bottom)
	player.death_y = bottom + FALL_MARGIN
	for child in find_children("*", "", true, false):
		if child is Chaser:
			(child as Chaser).death_y = bottom + FALL_MARGIN


func _agents(group: String) -> Array[Agent]:
	var list: Array[Agent] = []
	var holder: Node = get_node_or_null("Enemies/" + group)
	if holder:
		for child in holder.get_children():
			if child is Agent:
				list.append(child)
	return list


## Abertura: o ônibus deixa o Mr Snowman na entrada do aeroporto e vai embora.
func _play_intro() -> void:
	hud.stop_timer()
	player.set_cutscene_mode(true)
	var bus := get_node_or_null("Props/Bus") as Node2D
	await get_tree().create_timer(0.8).timeout
	if bus:
		var tween: Tween = create_tween()
		tween.tween_property(bus, "position:x", bus.position.x - 500.0, 2.0) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(bus, "modulate:a", 0.0, 0.6).set_delay(1.4)
		await get_tree().create_timer(0.8).timeout
	player.set_cutscene_mode(false)
	hud.start_timer()


## Depois da atendente: os agentes aparecem atrás dele e a perseguição começa.
func _on_info_finished() -> void:
	var agents: Array[Agent] = _agents("AgentsHall")
	player.set_cutscene_mode(true)
	player.velocity = Vector2.ZERO
	player.facing = -1 # Vira para ver os agentes.
	# Entram correndo pela esquerda até onde ficam esperando.
	var targets: Array[Vector2] = []
	for agent in agents:
		agent.hidden_until_start = false
		targets.append(agent._start_position)
	if GameSettings.cutscenes_enabled:
		await _agents_run_in(agents, targets, -1.0)
	for agent in agents:
		agent.reset() # esperando de novo (perseguem ao passar do gatilho)
	await Dialogue.play("airport_agents")
	player.facing = 1
	player.set_cutscene_mode(false)


## Os agentes do saguão cansam de vez: correm até a `give_up_area` e ficam lá pegando fôlego.
func _on_give_up_entered(body: Node2D) -> void:
	if _agents_gave_up or not body is Player:
		return
	_agents_gave_up = true
	_give_up_spawn = player.spawn_position
	var agents: Array[Agent] = _agents("AgentsHall")
	var stop_x: float = (get_node(give_up_area) as Node2D).global_position.x + give_up_offset
	# Quem está mais perto do ponto fica na frente.
	agents.sort_custom(func(a: Agent, b: Agent) -> bool:
		return absf(a.global_position.x - stop_x) < absf(b.global_position.x - stop_x))
	var back: float = -signf(stop_x - agents[0].global_position.x) if agents.size() > 0 else -1.0
	for i in agents.size():
		agents[i].give_up(stop_x + back * give_up_spacing * i)


func _on_player_died() -> void:
	# Morreu antes de chegar num checkpoint novo: volta para antes do evento, os agentes também.
	if _agents_gave_up and player.spawn_position == _give_up_spawn:
		_agents_gave_up = false
		for agent in _agents("AgentsHall"):
			agent.come_back()
	# Morreu depois de pegar um checkpoint depois do beco (ex.: Kiosk4): os agentes do beco
	# vêm correndo de fora da tela, por trás dele, e perseguem até o fim da fase.
	if _corner_done and player.spawn_position != _corner_spawn and not _ending:
		await get_tree().create_timer(0.3).timeout # espera ele renascer e os agentes resetarem
		var behind: float = -float(player.spawn_facing)
		var agents: Array[Agent] = _agents("AgentsCorner")
		for i in agents.size():
			agents[i].global_position = player.global_position \
					+ Vector2(behind * (corner_offscreen_distance + i * 26.0), 0.0)
			agents[i].start_chase()


## Chegou no quiosque: anda até a janela, olha os aviões e comenta. Depois a escada rolante abre passagem.
func _on_window_entered(body: Node2D) -> void:
	if _window_done or not body is Player:
		return
	_window_done = true
	if GameSettings.cutscenes_enabled:
		await _play_window_scene()
	var escalator := get_node_or_null(window_opens_escalator) as Escalator
	if escalator:
		escalator.set_solid(false)


func _play_window_scene() -> void:
	player.set_cutscene_mode(true)
	player.velocity = Vector2.ZERO
	var dx: float = window_x - player.global_position.x
	if absf(dx) > 2.0:
		player.facing = int(signf(dx))
		await create_tween().tween_property(player, "global_position:x", window_x,
				absf(dx) / window_walk_speed).finished
	player.velocity = Vector2.ZERO
	player.facing = window_facing
	await get_tree().create_timer(1.0).timeout # olhando os aviões...
	await Dialogue.play("airport_window")
	player.set_cutscene_mode(false)


## Cria (se a cena não tiver) os agentes que só aparecem no beco e o zelador da vassoura, escondidos.
func _setup_corner() -> void:
	var door := get_node_or_null(corner_door) as Prop
	if door == null:
		return
	var enemies: Node = get_node("Enemies")
	if not enemies.has_node("AgentsCorner"):
		var group := Node2D.new()
		group.name = "AgentsCorner"
		enemies.add_child(group)
		for who in 2:
			var agent: Agent = AGENT_SCENE.instantiate()
			agent.name = "Jones" if who == 0 else "Brown"
			agent.who = who
			agent.scripted_only = true # nunca persegue sozinho
			agent.hidden_until_start = true
			agent.follow_path = true # desce as ladeiras atrás dele
			agent.vanish_at_checkpoint = false # perseguem até o fim da fase
			agent.give_up_height = INF # nunca desistem por altura
			agent.max_lag_distance = 600.0 # ficou muito para trás: reaparece logo atrás dele
			agent.position = door.global_position
			group.add_child(agent)
	_corner_janitor = JANITOR_BROOM_SCENE.instantiate()
	_corner_janitor.working = false
	_corner_janitor.visible = false
	add_child(_corner_janitor)
	_corner_janitor.global_position = door.global_position


func _physics_process(_delta: float) -> void:
	_check_corner_door()


## Chegou na porta do beco: a primeira vez, a cena. Se ele morrer depois e voltar (sem checkpoint
## novo), os agentes aparecem de novo atrás dele e voltam a perseguir, sem as falas.
func _check_corner_door() -> void:
	if _corner_busy or not player.controls_enabled:
		return
	var door := get_node_or_null(corner_door) as Prop
	if door == null:
		return
	var d: Vector2 = player.global_position - door.global_position
	if absf(d.y) > 40.0 or absf(d.x) > corner_trigger_distance:
		return
	# Os agentes que vinham perseguindo pelo corredor dão lugar aos da cena (somem até ele morrer).
	# Quem estava na tela passa a vez para o agente da cena de mesmo nome, que começa ali mesmo
	# (sem sumir/aparecer na frente do jogador); quem estava fora da tela entra pela borda.
	_chaser_starts.clear()
	var view_rect := Rect2(player.camera.get_screen_center_position() - Vector2(_half_view_width(), 150.0),
			Vector2(_half_view_width() * 2.0, 300.0))
	for scene_agent in _agents("AgentsCorner"):
		var start := Vector2(NAN, NAN)
		var chaser := get_node_or_null("Enemies/%s/%s" % [corner_chasers, scene_agent.name]) as Agent
		if chaser and chaser.visible and view_rect.has_point(chaser.global_position):
			start = chaser.global_position
		_chaser_starts.append(start)
	for agent in _agents(corner_chasers):
		if agent.visible:
			agent.vanish()
	if not _corner_done:
		_play_corner_scene(door)
	elif player.spawn_position == _corner_spawn and _corner_agents_waiting():
		_place_corner_agents(door, false)
		for agent in _agents("AgentsCorner"):
			agent.start_chase()


func _corner_agents_waiting() -> bool:
	for agent in _agents("AgentsCorner"):
		if agent.state != Agent.State.WAITING:
			return false
	return true


## Traz os agentes do beco pelo lado contrário ao da porta. `run_in` (cena): entram correndo na tela e
## param a `corner_agent_offsets` px do boneco. Senão: só aparecem fora da tela (quem chama manda perseguir).
## Se os agentes do corredor vinham logo atrás, os do beco começam de onde eles estavam (parece a mesma dupla).
func _place_corner_agents(door: Prop, run_in: bool) -> float:
	var away: float = signf(player.global_position.x - door.global_position.x)
	if away == 0.0:
		away = 1.0
	var agents: Array[Agent] = _agents("AgentsCorner")
	var y: float = player.global_position.y
	if run_in:
		var targets: Array[Vector2] = []
		for i in agents.size():
			var offset: float = corner_agent_offsets[i % corner_agent_offsets.size()] if not corner_agent_offsets.is_empty() else 70.0 + i * 26.0
			targets.append(Vector2(player.global_position.x + away * offset, y))
		await _agents_run_in(agents, targets, away, _chaser_starts, corner_walk_speed)
	else:
		var edge_x: float = player.camera.get_screen_center_position().x + away * (_half_view_width() + 24.0)
		for i in agents.size():
			agents[i].global_position = Vector2(edge_x + away * i * 24.0, y)
			agents[i].stand_still()
	_chaser_starts.clear()
	return away


## Encurralado: os agentes atiram (é só piada) e o zelador abre a porta e reclama do barulho.
## Depois disso o boneco foge descendo as ladeiras e os agentes vão atrás dele.
func _play_corner_scene(door: Prop) -> void:
	_corner_done = true
	_corner_busy = true
	_corner_spawn = player.spawn_position
	if GameSettings.cutscenes_enabled:
		player.set_cutscene_mode(true)
		player.velocity = Vector2.ZERO
		player.facing = 1 if player.global_position.x >= door.global_position.x else -1 # olha de onde eles vêm
		var away: float = await _place_corner_agents(door, true)
		player.facing = int(away)
		await get_tree().create_timer(0.5).timeout
		await Dialogue.play("corner_threat")

		# Ele tenta fugir para a porta... BANG.
		player.facing = -int(away)
		await create_tween().tween_property(player, "global_position:x", player.global_position.x - away * 16.0, 0.2).finished
		_bang()
		player.visual.set("wounded", true)
		await get_tree().create_timer(0.4).timeout
		player.facing = int(away) # Olha para o ferimento...
		await get_tree().create_timer(1.6).timeout
		await Dialogue.play("corner_shot")
		player.visual.set("wounded", false)

		# A porta abre: o zelador reclama do barulho.
		door.door_open = true
		_corner_janitor.global_position = door.global_position
		_corner_janitor.facing = int(away)
		_corner_janitor.visible = true
		await get_tree().create_timer(0.5).timeout
		await Dialogue.play("corner_janitor")
		player.set_cutscene_mode(false)
	else:
		_place_corner_agents(door, false)
	# Foge! Os agentes vão atrás (seguindo as pegadas dele pelas ladeiras).
	for agent in _agents("AgentsCorner"):
		agent.start_chase()
	_corner_busy = false
	# O zelador fica olhando um pouco e volta para dentro.
	await get_tree().create_timer(2.5).timeout
	_corner_janitor.visible = false
	door.door_open = false


## Clarão + "BANG!" em cima do boneco.
func _bang() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	var flash := ColorRect.new()
	flash.color = Color(1, 1, 1, 0.8)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(flash)
	add_child(layer)
	var tween: Tween = create_tween()
	tween.tween_property(flash, "color:a", 0.0, 0.35)
	tween.tween_callback(layer.queue_free)

	var label := Label.new()
	label.text = "SHOT_BANG"
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color("ffd34d"))
	label.add_theme_color_override("font_outline_color", Color("1e2430"))
	label.add_theme_constant_override("outline_size", 4)
	label.position = player.global_position + Vector2(10, -50)
	add_child(label)
	var rise: Tween = label.create_tween().set_parallel()
	rise.tween_property(label, "position:y", label.position.y - 20.0, 1.2)
	rise.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.6)
	rise.chain().tween_callback(label.queue_free)


## Fim: entra no avião do portão 8 (achando que vai para o Polo Norte). Os agentes chegam atrasados.
func _on_boarding_entered(body: Node2D) -> void:
	if _ending or not body is Player:
		return
	_ending = true
	# Os agentes que vinham perseguindo dão lugar aos do final (que chegam atrasados).
	for agent in _agents("AgentsCorner"):
		agent.vanish()
	hud.stop_timer()
	if not GameSettings.cutscenes_enabled:
		_show_end_screen()
		return
	player.set_cutscene_mode(true)
	player.velocity = Vector2.ZERO
	player.facing = 1
	await Dialogue.play("board")

	# Corre pela ponte de embarque e some na porta do avião.
	var plane := get_node_or_null("Props/Plane") as Node2D
	var door_x: float = plane.global_position.x + 12.0 if plane else player.global_position.x + 80.0
	var run_time: float = absf(door_x - player.global_position.x) / 220.0
	await create_tween().tween_property(player, "global_position:x", door_x, run_time).finished
	player.visual.visible = false
	await get_tree().create_timer(0.6).timeout
	if plane:
		var tween: Tween = create_tween()
		tween.tween_property(plane, "position:x", plane.position.x + 600.0, 3.0) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(plane, "modulate:a", 0.0, 1.0).set_delay(2.0)

	# Os agentes chegam correndo, mas o avião já foi.
	var agents: Array[Agent] = _agents("AgentsBaggage")
	var gate := get_node_or_null("Props/Gate8") as Node2D
	var stand_x: float = gate.global_position.x - 40.0 if gate else player.global_position.x - 120.0
	var targets: Array[Vector2] = []
	for i in agents.size():
		targets.append(Vector2(stand_x - i * 24.0, agents[i].global_position.y))
	for agent in agents:
		agent.z_index = 3 # na frente dos balcões e do resto do cenário
	var takeoff := get_tree().create_timer(2.6) # o avião termina de decolar antes da fala
	await _agents_run_in(agents, targets, -1.0)
	if takeoff.time_left > 0.0:
		await takeoff.timeout
	await get_tree().create_timer(0.4).timeout
	await Dialogue.play("airport_end")
	_show_end_screen()


func _show_end_screen() -> void:
	end_screen.show_screen(hud.elapsed_time, hud.deaths, player.ice_creams_collected, hud.ice_cream_total)
	get_tree().paused = true


## Metade da largura da tela, em px do mundo.
func _half_view_width() -> float:
	return get_viewport().get_visible_rect().size.x * 0.5 / player.camera.zoom.x


## Cenas: os agentes entram correndo na tela, vindo de fora dela pelo lado `from_side` (-1 = esquerda),
## (ou de `starts`, se estiverem atrás) até os pontos `targets`. Espera todos chegarem (no máximo 8 s; quem não chegar é posto no lugar).
func _agents_run_in(agents: Array[Agent], targets: Array[Vector2], from_side: float,
		starts: Array[Vector2] = [], speed: float = 0.0) -> void:
	var edge_x: float = player.camera.get_screen_center_position().x + from_side * (_half_view_width() + 24.0)
	for i in agents.size():
		# Quem vai mais longe entra na frente (não se cruzam).
		var rank: int = 0
		for j in targets.size():
			if targets[j].x * from_side < targets[i].x * from_side:
				rank += 1
		var start_x: float = edge_x + from_side * rank * 24.0
		# Se o ponto já está fora da tela, começa de lá mesmo.
		if (targets[i].x - start_x) * from_side > 0.0:
			start_x = targets[i].x
		# Quem já estava na tela (ex.: vinha perseguindo) começa de onde estava (x = NAN: ninguém).
		if i < starts.size() and not is_nan(starts[i].x):
			start_x = starts[i].x
		agents[i].global_position = Vector2(start_x, targets[i].y)
		agents[i].run_in_to(targets[i].x, speed)
	var time: float = 0.0
	while time < 8.0:
		var done := true
		for agent in agents:
			if not is_nan(agent.enter_x):
				done = false
		if done:
			return
		await get_tree().physics_frame
		time += get_physics_process_delta_time()
	for i in agents.size():
		agents[i].global_position.x = targets[i].x
		agents[i].stand_still()
