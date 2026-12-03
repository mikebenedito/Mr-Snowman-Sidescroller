@tool
extends Npc
## Desenho do agente que persegue: o mesmo do Npc, mais o cansaço e a mala na mão.
## Quem liga as propriedades é o Agent.

## Correndo (o Agent liga quando ele se move).
var running: bool = false:
	set(value):
		running = value
		walking = value
		queue_redraw()
## Parado esperando: o agente fica só em pé (propriedade mantida por compatibilidade).
var sitting: bool = false
## Descansando: gotas de suor pulando da cabeça.
var tired: bool = false:
	set(value):
		tired = value
		queue_redraw()
## Segurando uma mala em cima da cabeça (logo antes de jogar).
var holding_suitcase: bool = false:
	set(value):
		holding_suitcase = value
		queue_redraw()


func _process(delta: float) -> void:
	super(delta)
	if tired and not walking: # o Npc só anima andando; o suor anima parado
		_time += delta
		queue_redraw()


func _draw() -> void:
	super()
	if tired:
		# Duas gotas de suor subindo e caindo, alternadas.
		for i in 2:
			var t: float = fmod(_time * 1.6 + i * 0.5, 1.0)
			var side: float = -1.0 if i == 0 else 1.0
			var p := Vector2(side * (4.0 + t * 4.0), -27.0 - sin(t * PI) * 5.0 + t * 4.0)
			draw_rect(Rect2(p, Vector2(1, 2)), Color("8fd3ff"))
	if holding_suitcase:
		# Braços para cima e a mala em cima da cabeça.
		draw_rect(Rect2(-5, -31, 2, 12), Color("15171c"))
		draw_rect(Rect2(3, -31, 2, 12), Color("15171c"))
		draw_rect(Rect2(-7, -38, 14, 9), Color("1e2430"))
		draw_rect(Rect2(-6, -37, 12, 7), Color("7a4a2a"))
		draw_rect(Rect2(-6, -34, 12, 1), Color("5a3418"))
		draw_rect(Rect2(-2, -40, 4, 2), Color("1e2430"))
