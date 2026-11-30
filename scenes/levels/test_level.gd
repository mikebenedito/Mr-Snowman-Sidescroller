extends Node2D
## Fase de teste das mecânicas (movimento, derretimento, sorvetes).
## Mostra no canto direito um painel de debug para ajudar a ajustar os números.

@onready var player: Player = $Player
@onready var debug_label: Label = $DebugLayer/DebugLabel


func _ready() -> void:
	player.camera.limit_left = -320
	player.camera.limit_bottom = 700
	player.camera.limit_right = 6020


func _process(_delta: float) -> void:
	debug_label.text = "vida: %.1f%%\nvelocidade: %d\nembalo: %.1fs\ndash: %s" % [
		player.melt.health,
		int(absf(player.velocity.x)),
		player.boost_timer,
		"pronto" if player.can_dash() else "--",
	]
