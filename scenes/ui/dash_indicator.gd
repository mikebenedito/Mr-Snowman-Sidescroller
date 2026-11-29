@tool
extends Control
## Indicador de dash do HUD: floco de neve aceso (pulsando) quando o dash está
## disponível; apagado/cinza depois de usar (precisa pegar outro sorvete).
## Desenho provisório (Fase 6 troca por pixel art).

const OUTLINE := Color("1e2430")
const READY_COLOR := Color("7fe7ff")
const USED_COLOR := Color("4a5563")

@export var available: bool = true:
	set(value):
		if value and not available:
			_pop = 1.0 # Animação ao ganhar a carga.
		available = value
		queue_redraw()

var _time: float = 0.0
var _pop: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	_pop = maxf(_pop - delta * 4.0, 0.0)
	if available:
		queue_redraw()


func _draw() -> void:
	var center: Vector2 = size / 2.0
	var radius: float = 7.0 + _pop * 3.0
	var color: Color = USED_COLOR
	if available:
		color = READY_COLOR.lerp(Color.WHITE, (sin(_time * 5.0) + 1.0) * 0.2)

	draw_circle(center, radius + 3.0, OUTLINE)
	# Floco de neve: 3 traços cruzados com pontinhas.
	for i in 3:
		var dir: Vector2 = Vector2.from_angle(PI / 2.0 + i * PI / 3.0)
		draw_line(center - dir * radius, center + dir * radius, color, 1.0)
		for s in [-1.0, 1.0]:
			var tip: Vector2 = center + dir * radius * s * 0.65
			var side: Vector2 = dir.orthogonal() * 2.0
			draw_line(tip, tip + dir * s * 2.0 + side, color, 1.0)
			draw_line(tip, tip + dir * s * 2.0 - side, color, 1.0)
