@tool
class_name Walkway
extends Area2D
## Esteira rolante do aeroporto (fase 2): leva o boneco junto enquanto ele está em cima.
## `speed` positivo = leva para a direita; negativo = para a esquerda.
## A favor = anda mais rápido; contra = anda mais devagar.
## Fica deitada no chão: a origem é no chão, no começo (esquerda) da esteira.

@export var width: float = 320.0:
	set(value):
		width = maxf(value, 16.0)
		_update_shape()
		queue_redraw()
@export var speed: float = 140.0:
	set(value):
		speed = value
		queue_redraw()

var _time: float = 0.0
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_update_shape()


func _update_shape() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.shape = RectangleShape2D.new()
		add_child(_shape)
	(_shape.shape as RectangleShape2D).size = Vector2(width, 8)
	_shape.position = Vector2(width / 2.0, -4)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for body in get_overlapping_bodies():
		var player := body as Player
		if player and player.is_on_floor() and not player.is_on_loop():
			player.move_and_collide(Vector2(speed * delta, 0.0))


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, -4, width, 4), Color("2f3540"))
	draw_rect(Rect2(0, -5, width, 1), Color("9aa3a8"))
	# Setinhas andando no sentido da esteira.
	var dir: float = signf(speed) if speed != 0.0 else 1.0
	var gap: float = 16.0
	var shift: float = fposmod(_time * speed, gap)
	var x: float = shift
	while x < width - 4.0:
		draw_line(Vector2(x, -3), Vector2(x + 3 * dir, -2), Color("ffd34d"), 1.0)
		draw_line(Vector2(x + 3 * dir, -2), Vector2(x, -1), Color("ffd34d"), 1.0)
		x += gap
	# Pontas (corrimão baixo)
	draw_rect(Rect2(-3, -8, 3, 8), Color("5b6478"))
	draw_rect(Rect2(width, -8, 3, 8), Color("5b6478"))
