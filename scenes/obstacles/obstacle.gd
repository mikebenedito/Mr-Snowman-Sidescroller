@tool
class_name Obstacle
extends StaticBody2D
## Obstáculo da rua (estilo norte-americano). Desenho provisório até a Fase 6.
## A colisão fica no CollisionShape2D/CollisionPolygon2D de cada cena.
## Origem (0, 0) = no chão, no meio do objeto.

enum Kind { TRASH_CAN, MAILBOX, CAR, GRILL }

@export var kind: Kind = Kind.TRASH_CAN:
	set(value):
		kind = value
		queue_redraw()
@export var car_color: Color = Color("c0392b"):
	set(value):
		car_color = value
		queue_redraw()

## Lata de lixo e caixa de correio podem ser atropeladas pelo boneco em alta velocidade.
@export var knockable: bool = true

var _time: float = 0.0
var _knocked: bool = false
var _home_position: Vector2
var _home_layer: int = 1
var _tween: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_home_position = position
	_home_layer = collision_layer
	# Se o boneco morrer, os obstáculos derrubados voltam para o lugar.
	_connect_player.call_deferred()


func _connect_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.died.connect(_restore)


func can_be_knocked() -> bool:
	return knockable and not _knocked and (kind == Kind.TRASH_CAN or kind == Kind.MAILBOX)


## Derrubado pelo boneco: para de bloquear e sai voando girando para frente.
func knock_over(dir: float) -> void:
	_knocked = true
	set_deferred("collision_layer", 0)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "position:x", position.x + dir * 90.0, 0.6)
	_tween.tween_property(self, "position:y", position.y - 30.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_tween.tween_property(self, "position:y", position.y + 40.0, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(0.25)
	_tween.tween_property(self, "rotation", dir * TAU * 1.25, 0.6)
	_tween.tween_property(self, "modulate:a", 0.0, 0.3).set_delay(0.3)


func _restore() -> void:
	if not _knocked:
		return
	if _tween:
		_tween.kill()
	_knocked = false
	position = _home_position
	rotation = 0.0
	modulate.a = 1.0
	set_deferred("collision_layer", _home_layer)


func _process(delta: float) -> void:
	if kind == Kind.GRILL:
		_time += delta
		queue_redraw()


func _draw() -> void:
	match kind:
		Kind.TRASH_CAN:
			_draw_trash_can()
		Kind.MAILBOX:
			_draw_mailbox()
		Kind.CAR:
			_draw_car()
		Kind.GRILL:
			_draw_grill()


func _draw_trash_can() -> void:
	var metal := Color("8c979a")
	draw_rect(Rect2(-7, -20, 14, 20), metal)
	for x in [-4, 0, 4]:
		draw_rect(Rect2(x, -18, 1, 16), metal.darkened(0.25))
	draw_rect(Rect2(-8, -23, 16, 3), metal.lightened(0.15))
	draw_rect(Rect2(-2, -25, 4, 2), metal.darkened(0.3))


func _draw_mailbox() -> void:
	draw_rect(Rect2(-1, -14, 3, 14), Color("6b4a2b"))
	var box := Color("2c5aa0")
	draw_rect(Rect2(-6, -22, 12, 8), box)
	draw_rect(Rect2(-5, -24, 10, 2), box)
	draw_rect(Rect2(-6, -21, 1, 6), box.darkened(0.3))
	# Bandeirinha vermelha
	draw_rect(Rect2(6, -24, 1, 7), Color("d23c3c"))
	draw_rect(Rect2(6, -24, 3, 2), Color("d23c3c"))


func _draw_car() -> void:
	var glass := Color("a9d6ef")
	# Cabine e janelas
	draw_colored_polygon(PackedVector2Array([Vector2(-24, -16), Vector2(-18, -28), Vector2(10, -28), Vector2(16, -16)]), car_color.darkened(0.1))
	draw_colored_polygon(PackedVector2Array([Vector2(-21, -17), Vector2(-16, -26), Vector2(-5, -26), Vector2(-5, -17)]), glass)
	draw_colored_polygon(PackedVector2Array([Vector2(-3, -17), Vector2(-3, -26), Vector2(8, -26), Vector2(13, -17)]), glass)
	# Lataria
	draw_rect(Rect2(-32, -16, 64, 11), car_color)
	draw_rect(Rect2(-32, -7, 64, 2), Color("3a3a3a"))
	# Faróis
	draw_rect(Rect2(30, -14, 2, 3), Color("ffe680"))
	draw_rect(Rect2(-32, -14, 2, 3), Color("ff4b3a"))
	# Rodas
	for x in [-20, 20]:
		draw_circle(Vector2(x, -5), 5.0, Color("222222"))
		draw_circle(Vector2(x, -5), 2.0, Color("9aa3a8"))


func _draw_grill() -> void:
	var black := Color("2b2b2b")
	# Pés
	draw_line(Vector2(-5, -8), Vector2(-8, 0), black, 1.0)
	draw_line(Vector2(5, -8), Vector2(8, 0), black, 1.0)
	draw_line(Vector2(0, -8), Vector2(0, 0), black, 1.0)
	# Bacia (meia-lua)
	var bowl := PackedVector2Array()
	for i in 9:
		var a: float = PI * i / 8.0
		bowl.append(Vector2(cos(a) * 9.0, -14.0 + sin(a) * 7.0))
	draw_colored_polygon(bowl, black)
	# Carvão em brasa (pulsando)
	var glow: Color = Color("ff6a1a").lerp(Color("ffd34d"), (sin(_time * 6.0) + 1.0) * 0.5)
	draw_rect(Rect2(-7, -15, 14, 2), glow)
	draw_rect(Rect2(-9, -16, 18, 1), Color("9aa3a8")) # grelha
	# Ondinhas de calor subindo
	for i in 3:
		var t: float = fmod(_time * 0.8 + i / 3.0, 1.0)
		var y: float = -18.0 - t * 10.0
		var x: float = -4.0 + i * 4.0 + round(sin(_time * 5.0 + i) * 1.0)
		draw_rect(Rect2(x, y, 1, 2), Color(1, 0.6, 0.3, 1.0 - t))
