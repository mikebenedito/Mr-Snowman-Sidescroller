@tool
extends Control
## Termômetro do HUD: mostra a vida do Mr Snowman como TEMPERATURA.
## Vida cheia = líquido embaixo, azul gelado; conforme derrete, sobe e fica vermelho. Pisca quando está quase derretendo.
## Desenho provisório (Fase 6 troca por pixel art).

const OUTLINE := Color("1e2430")
const GLASS := Color("dfe9f2")
const COLD := Color("6fd3ff")
const WARM := Color("ffd34d")
const HOT := Color("ff4b3a")
const TUBE_HEIGHT := 54.0

## Vida de 0.0 a 1.0 (o líquido mostra o contrário: 0.0 de vida = cheio até o topo).
@export_range(0.0, 1.0) var ratio: float = 1.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		queue_redraw()
@export var low_warning: float = 0.25 ## Abaixo disso, pisca.

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	if ratio < low_warning:
		queue_redraw()


func _draw() -> void:
	var fill: Color
	if ratio > 0.5:
		fill = WARM.lerp(COLD, (ratio - 0.5) * 2.0)
	else:
		fill = HOT.lerp(WARM, ratio * 2.0)
	if ratio < low_warning and sin(_time * 12.0) > 0.0:
		fill = fill.lightened(0.5)

	# Contorno
	draw_rect(Rect2(2, 0, 10, TUBE_HEIGHT + 4), OUTLINE)
	draw_circle(Vector2(7, TUBE_HEIGHT + 9), 8.0, OUTLINE)
	# Vidro
	draw_rect(Rect2(3, 1, 8, TUBE_HEIGHT + 3), GLASS)
	draw_circle(Vector2(7, TUBE_HEIGHT + 9), 7.0, GLASS)
	# Líquido: o bulbo está sempre cheio e o tubo sobe conforme esquenta.
	var h: float = round(TUBE_HEIGHT * (1.0 - ratio))
	draw_rect(Rect2(5, 2 + TUBE_HEIGHT - h, 4, h + 2), fill)
	draw_circle(Vector2(7, TUBE_HEIGHT + 9), 5.0, fill)
	# Marcações
	for i in range(1, 5):
		var y: float = round(2 + TUBE_HEIGHT * i / 5.0)
		draw_rect(Rect2(12, y, 2, 1), OUTLINE)
