@tool
extends Npc
## Desenho do agente que persegue: o mesmo do Npc, com as propriedades que o Dog usa.

## Correndo (o Dog liga quando ele se move).
var running: bool = false:
	set(value):
		running = value
		walking = value
		queue_redraw()
## O Dog liga enquanto espera; o agente fica só parado em pé.
var sitting: bool = false
