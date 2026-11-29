class_name DashTrail
extends Node
## Rastro do dash (estilo Celeste): enquanto o Mr Snowman está no dash ou no
## boost do slide, deixa cópias coloridas do boneco para trás, que vão sumindo.

@export var spawn_interval: float = 0.03 ## Segundos entre cada "fantasma".
@export var lifetime: float = 0.3        ## Quanto tempo cada fantasma leva para sumir.
@export var start_alpha: float = 0.8     ## Transparência inicial (1 = sólido).
@export var colors: Array[Color] = [Color("7fe7ff"), Color("5aa8ff"), Color("b38cff")] ## Cores em sequência.

var _timer: float = 0.0
var _color_index: int = 0

@onready var player: Player = owner as Player


func _ready() -> void:
	player.dashed.connect(_on_player_dashed)
	player.slid.connect(_on_player_dashed)


func _physics_process(delta: float) -> void:
	if not (player.is_dashing or player.is_sliding()):
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = spawn_interval
		_spawn_ghost()


func _on_player_dashed() -> void:
	_color_index = 0
	_timer = 0.0 # Primeiro fantasma sai logo no início do dash.


func _spawn_ghost() -> void:
	var ghost: Node2D = player.visual.duplicate() as Node2D
	ghost.set("flat_color", colors[_color_index % colors.size()])
	_color_index += 1
	ghost.modulate.a = start_alpha

	# Coloca o fantasma no mundo (não dentro do Player, senão ele seguiria o boneco),
	# logo atrás do Player na ordem de desenho.
	var world: Node = player.get_parent()
	world.add_child(ghost)
	world.move_child(ghost, player.get_index())
	ghost.global_transform = player.visual.global_transform

	var tween: Tween = ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, lifetime)
	tween.tween_callback(ghost.queue_free)
