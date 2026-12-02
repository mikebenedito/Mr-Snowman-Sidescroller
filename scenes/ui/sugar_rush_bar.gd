@tool
extends Control
## Barrinha do Sugar Rush no HUD: esvazia com o tempo e some quando acaba.
## Desenho provisório (Fase 6 troca por pixel art).

const OUTLINE := Color("1e2430")
const EMPTY := Color("4a2a2e")
const FILL := Color("ff4b3a")

## Quanto falta: 1.0 = cheio, 0.0 = acabou.
@export_range(0.0, 1.0) var ratio: float = 1.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		visible = ratio > 0.0
		queue_redraw()


func _draw() -> void:
	var bar := Rect2(12, 3, size.x - 12, 6)
	draw_rect(bar.grow(1.0), OUTLINE)
	draw_rect(bar, EMPTY)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), FILL)
