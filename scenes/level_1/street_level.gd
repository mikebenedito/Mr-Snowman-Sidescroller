extends Node2D
## Fase 1 — A Rua (tutorial). Roteiro em docs/roteiro_fase1.md.
## O TERRENO é desenhado pelo usuário com tiles no nó "Terrain" (TileMapLayer).
## Guia de como montar: docs/como_montar_fase.md.
##
## Este script se adapta ao mapa:
## - limites da câmera e "morte por queda" saem do tamanho do que foi pintado no Terrain;
## - a abertura (poça), a fala do primeiro sorvete e o final (ônibus + agentes da CIA)
##   só acontecem se os nós existirem na cena (MsSnowmanPuddle, Bus, EndAgents, BusStopTrigger).

## Quanto abaixo do fim do mapa o boneco morre (se cair para fora).
const FALL_MARGIN := 300.0

## Ligado: a câmera segue o boneco para qualquer lugar, mesmo fora do que foi pintado (bom enquanto monta o mapa).
## Desligado: a câmera para nas bordas do mapa pintado (não mostra o "vazio" de fora). Desligar quando a fase estiver pronta.
@export var camera_follow_everywhere: bool = true
## Final: quanto os agentes da CIA andam até o ponto de ônibus (negativo = vêm da direita para a esquerda).
@export var end_agents_walk: float = 230.0
## A fala do 1º sorvete só acontece com o boneco à direita deste ponto (ex.: a cerca do 1º cachorro).
## Vazio = no primeiro sorvete que pegar.
@export var first_ice_cream_after: Node2D

var _ending: bool = false
var _first_ice_cream_done: bool = false

@onready var player: Player = $Player
@onready var terrain: TileMapLayer = $Terrain
@onready var end_screen: CanvasLayer = $EndScreen
@onready var hud: Hud = $HUD


func _ready() -> void:
	_fit_to_map()
	# Loops pintados com tiles ganham um SpeedLoop invisível em cima (é ele que faz o boneco dar a volta).
	var rails: Node = get_node_or_null("Rails")
	SpeedLoop.spawn_from_terrain(terrain, rails if rails else self)
	player.ice_creams_changed.connect(_on_ice_creams_changed)
	var bus_stop := get_node_or_null("BusStopTrigger") as Area2D
	if bus_stop:
		bus_stop.body_entered.connect(_on_bus_stop_entered)
	var end_agents := get_node_or_null("EndAgents") as Node2D
	if end_agents:
		end_agents.visible = false
	if GameSettings.cutscenes_enabled and get_node_or_null("Props/MsSnowmanPuddle"):
		_play_intro.call_deferred()


## Câmera e altura de morte a partir do terreno pintado.
func _fit_to_map() -> void:
	var used: Rect2i = terrain.get_used_rect()
	var tile: Vector2i = terrain.tile_set.tile_size
	var left: float = used.position.x * tile.x
	var right: float = used.end.x * tile.x
	var bottom: float = used.end.y * tile.y
	if not camera_follow_everywhere:
		player.camera.limit_left = int(left)
		player.camera.limit_right = int(right)
		player.camera.limit_bottom = int(bottom)
	player.death_y = bottom + FALL_MARGIN
	for child in find_children("*", "", true, false):
		if child is Chaser:
			(child as Chaser).death_y = bottom + FALL_MARGIN


func _play_intro() -> void:
	var move_hint := get_node_or_null("Hints/HintMove") as Hint
	if move_hint:
		move_hint.visible = false # A dica de andar só aparece depois da conversa.
	hud.stop_timer() # O tempo da fase só começa depois da conversa.
	player.set_cutscene_mode(true)
	player.facing = -1 # Olhando para a poça da Ms Snowman.
	await get_tree().create_timer(1.2).timeout
	await Dialogue.play("intro")
	player.set_cutscene_mode(false)
	hud.start_timer()
	if move_hint:
		move_hint.appear()


func _on_ice_creams_changed(count: int) -> void:
	# A fala do sorvete só toca no primeiro sorvete pego DEPOIS de fugir do 1º cachorro
	# (passar de `first_ice_cream_after`, a cerca dele). Pedido do usuário: poça → derretendo → cachorro → sorvete.
	var escaped: bool = first_ice_cream_after == null \
			or player.global_position.x >= first_ice_cream_after.global_position.x
	if count >= 1 and escaped and not _first_ice_cream_done:
		_first_ice_cream_done = true
		await get_tree().create_timer(0.4).timeout
		Dialogue.play("first_ice_cream")


func _on_bus_stop_entered(body: Node2D) -> void:
	if _ending or not body is Player:
		return
	_ending = true
	hud.stop_timer() # O tempo da fase para ao chegar no ponto de ônibus.
	if not GameSettings.cutscenes_enabled:
		# Cenas desligadas: vai direto para a tela de fim.
		end_screen.show_screen(hud.elapsed_time, hud.deaths, player.ice_creams_collected, hud.ice_cream_total)
		get_tree().paused = true
		return
	player.set_cutscene_mode(true)
	await Dialogue.play("bus")

	# Mr Snowman entra no ônibus e o ônibus vai embora.
	var bus := get_node_or_null("Props/Bus") as Node2D
	player.visual.visible = false
	if bus:
		var bus_tween: Tween = create_tween()
		bus_tween.tween_property(bus, "position:x", bus.position.x + 600.0, 3.0) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await bus_tween.finished

	# Os agentes da CIA chegam atrasados.
	var end_agents := get_node_or_null("EndAgents") as Node2D
	if end_agents:
		end_agents.visible = true
		end_agents.modulate.a = 0.0 # Aparecem suavemente (chegam do canto da plataforma).
		create_tween().tween_property(end_agents, "modulate:a", 1.0, 0.6)
		for agent: Npc in end_agents.get_children():
			agent.walking = true
		var agents_tween: Tween = create_tween()
		agents_tween.tween_property(end_agents, "position:x", end_agents.position.x + end_agents_walk, 2.5)
		await agents_tween.finished
		for agent: Npc in end_agents.get_children():
			agent.walking = false
		await get_tree().create_timer(0.5).timeout
		await Dialogue.play("cia_call")

	end_screen.show_screen(hud.elapsed_time, hud.deaths, player.ice_creams_collected, hud.ice_cream_total)
	get_tree().paused = true
