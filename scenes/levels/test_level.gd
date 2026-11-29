extends Node2D
## Fase de teste do movimento (Fase 1 de desenvolvimento).
## Mostra no canto da tela um painel de debug para ajudar a ajustar os números.

@onready var player: Player = $Player
@onready var debug_label: Label = $DebugLayer/DebugLabel


func _ready() -> void:
	player.camera.limit_left = -320
	player.camera.limit_bottom = 560
	player.camera.limit_right = 2620


func _process(_delta: float) -> void:
	debug_label.text = "velocidade: %d\nembalo: %.1fs\ndash: %s" % [
		int(absf(player.velocity.x)),
		player.boost_timer,
		"pronto" if player.can_dash() else "--",
	]
