@tool
class_name IceCreamVisual
extends Node2D
## Desenho provisório de um sorvete de casquinha (Fase 6 troca por pixel art).
## Usado pelo sorvete coletável e pelo ícone do HUD.

enum Flavor { CHOCOLATE, STRAWBERRY }

const CONE := Color("d9a35b")
const CONE_DARK := Color("a8743a")
const SCOOP_COLORS := {
	Flavor.CHOCOLATE: Color("6b3f26"),
	Flavor.STRAWBERRY: Color("ff8fb1"),
}

@export var flavor: Flavor = Flavor.CHOCOLATE:
	set(value):
		flavor = value
		queue_redraw()
@export var bob: bool = true ## Flutua para cima e para baixo.

var _time: float = 0.0


func _process(delta: float) -> void:
	if bob:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var o: Vector2 = Vector2(0, round(sin(_time * 3.0) * 1.5)) if bob else Vector2.ZERO
	var scoop: Color = SCOOP_COLORS[flavor]
	# Casquinha
	draw_colored_polygon(PackedVector2Array([Vector2(-4, -1) + o, Vector2(4, -1) + o, Vector2(0, 8) + o]), CONE)
	draw_line(Vector2(-2, 1) + o, Vector2(1, 5) + o, CONE_DARK, 1.0)
	draw_line(Vector2(2, 1) + o, Vector2(-1, 5) + o, CONE_DARK, 1.0)
	# Bola
	draw_circle(Vector2(0, -4) + o, 5.0, scoop)
	draw_rect(Rect2(Vector2(-5, -3) + o, Vector2(10, 2)), scoop)
	# Brilho
	draw_rect(Rect2(Vector2(-2, -7) + o, Vector2(1, 1)), scoop.lightened(0.5))
