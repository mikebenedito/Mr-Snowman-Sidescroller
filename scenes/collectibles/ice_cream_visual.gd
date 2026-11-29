@tool
class_name IceCreamVisual
extends Node2D
## Desenho provisório do sorvete de chocolate na casquinha (Fase 6 troca por pixel art).
## Usado pelo sorvete coletável e pelo ícone do HUD.

const CONE := Color("d9a35b")
const CONE_DARK := Color("a8743a")
const SCOOP := Color("6b3f26")

@export var bob: bool = true ## Flutua para cima e para baixo.

var _time: float = 0.0


func _process(delta: float) -> void:
	if bob:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var o: Vector2 = Vector2(0, round(sin(_time * 3.0) * 1.5)) if bob else Vector2.ZERO
	# Casquinha
	draw_colored_polygon(PackedVector2Array([Vector2(-4, -1) + o, Vector2(4, -1) + o, Vector2(0, 8) + o]), CONE)
	draw_line(Vector2(-2, 1) + o, Vector2(1, 5) + o, CONE_DARK, 1.0)
	draw_line(Vector2(2, 1) + o, Vector2(-1, 5) + o, CONE_DARK, 1.0)
	# Bola
	draw_circle(Vector2(0, -4) + o, 5.0, SCOOP)
	draw_rect(Rect2(Vector2(-5, -3) + o, Vector2(10, 2)), SCOOP)
	# Brilho
	draw_rect(Rect2(Vector2(-2, -7) + o, Vector2(1, 1)), SCOOP.lightened(0.5))
