@tool
class_name Crowd
extends Area2D
## Multidão do aeroporto (fase 2): dá para passar no meio, mas o boneco anda devagar
## (perde a velocidade de corrida). Dá para pular por cima ou passar de dash.
## Desenho provisório até a Fase 6. Origem (0, 0) = no chão, no meio da multidão.

const HEIGHT := 28.0
const COLORS: Array[Color] = [Color("c0392b"), Color("2c5aa0"), Color("27ae60"), Color("8e44ad"), Color("d35400"), Color("7f8c8d")]
const SKINS: Array[Color] = [Color("f1c27d"), Color("8d5524"), Color("e0ac69"), Color("c68642")]

## Largura da multidão (px). Cabe mais ou menos uma pessoa a cada 9 px.
@export var width: float = 64.0:
	set(value):
		width = maxf(value, 16.0)
		_update_shape()
		queue_redraw()
## Velocidade máxima no meio do povo (a base do boneco é 150).
@export var max_speed: float = 90.0
## Sorteio das cores das pessoas (mude para trocar a "cara" da multidão).
@export var seed_value: int = 1:
	set(value):
		seed_value = value
		queue_redraw()

var _time: float = 0.0
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2 | 4 # Player + inimigos (os agentes também ficam lentos no meio do povo)
	_update_shape()


func _update_shape() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.shape = RectangleShape2D.new()
		add_child(_shape)
	(_shape.shape as RectangleShape2D).size = Vector2(width, HEIGHT)
	_shape.position = Vector2(0, -HEIGHT / 2.0)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for body in get_overlapping_bodies():
		if body is Player:
			(body as Player).limit_speed(max_speed)
		elif body is Chaser:
			(body as Chaser).limit_speed(max_speed)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var count: int = maxi(int(width / 9.0), 2)
	for i in count:
		var x: float = -width / 2.0 + 4.0 + (width - 8.0) * i / maxf(count - 1, 1)
		var shirt: Color = COLORS[rng.randi() % COLORS.size()]
		var skin: Color = SKINS[rng.randi() % SKINS.size()]
		var tall: float = rng.randf_range(0.0, 4.0)
		var phase: float = rng.randf() * TAU
		var step: float = round(sin(_time * 8.0 + phase) * 1.0)
		var bob: float = round(absf(sin(_time * 4.0 + phase)))
		var top: float = -26.0 - tall + bob
		draw_rect(Rect2(x - 3 + step, -9, 2, 9), Color("2b3a55"))
		draw_rect(Rect2(x + 1 - step, -9, 2, 9), Color("2b3a55"))
		draw_rect(Rect2(x - 4, top + 7, 8, -top - 16), shirt)
		draw_rect(Rect2(x - 3, top, 6, 7), skin)
		draw_rect(Rect2(x - 3, top - 1, 6, 2), Color("3a2a1a"))
		if i % 3 == 1:
			draw_rect(Rect2(x + 4, -12, 5, 7), Color("444b55")) # mala de mão
