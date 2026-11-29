extends Node2D
## Fase 1 — A Rua (tutorial). Roteiro em docs/roteiro_fase1.md.
## Controla as cenas: abertura (poça da Ms Snowman), primeiro sorvete e o
## final (ônibus vai embora e os agentes da CIA ligam para o chefe).
## As outras conversas são DialogueTriggers espalhados pela fase.

const DEATH_Y := 1700.0

var _ending: bool = false
var _first_ice_cream_done: bool = false

@onready var player: Player = $Player
@onready var bus: Node2D = $Props/Bus
@onready var end_agents: Node2D = $EndAgents
@onready var bus_stop_trigger: Area2D = $BusStopTrigger
@onready var end_screen: CanvasLayer = $EndScreen


func _ready() -> void:
	player.death_y = DEATH_Y
	player.camera.limit_left = 0
	player.camera.limit_right = 16520
	player.camera.limit_bottom = 1450
	for dog: Dog in [$Dog1, $Dog2]:
		dog.death_y = DEATH_Y
	player.ice_creams_changed.connect(_on_ice_creams_changed)
	bus_stop_trigger.body_entered.connect(_on_bus_stop_entered)
	end_agents.visible = false
	_play_intro.call_deferred()


func _play_intro() -> void:
	player.set_cutscene_mode(true)
	player.facing = -1 # Olhando para a poça da Ms Snowman.
	await get_tree().create_timer(1.2).timeout
	await Dialogue.play("intro")
	player.set_cutscene_mode(false)


func _on_ice_creams_changed(count: int) -> void:
	if count >= 1 and not _first_ice_cream_done:
		_first_ice_cream_done = true
		await get_tree().create_timer(0.4).timeout
		Dialogue.play("first_ice_cream")


func _on_bus_stop_entered(body: Node2D) -> void:
	if _ending or not body is Player:
		return
	_ending = true
	player.set_cutscene_mode(true)
	await Dialogue.play("bus")

	# Mr Snowman entra no ônibus e o ônibus vai embora.
	player.visual.visible = false
	var bus_tween: Tween = create_tween()
	bus_tween.tween_property(bus, "position:x", bus.position.x + 600.0, 3.0) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await bus_tween.finished

	# Os agentes da CIA chegam atrasados.
	end_agents.visible = true
	for agent: Npc in end_agents.get_children():
		agent.walking = true
	var agents_tween: Tween = create_tween()
	agents_tween.tween_property(end_agents, "position:x", end_agents.position.x + 230.0, 2.5)
	await agents_tween.finished
	for agent: Npc in end_agents.get_children():
		agent.walking = false
	await get_tree().create_timer(0.5).timeout
	await Dialogue.play("cia_call")

	end_screen.show_screen()
	get_tree().paused = true
