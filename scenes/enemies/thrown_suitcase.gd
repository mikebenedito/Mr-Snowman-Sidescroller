class_name ThrownSuitcase
extends Area2D
## Mala jogada por um agente (fase 2). Voa em arco girando; acertando o boneco tira um pouco de
## vida e EMPURRA na direção em que a mala ia. Bateu no chão/parede: abre e some.
## Criada pelo Agent com `ThrownSuitcase.create(...)` (não tem cena).

const SIZE := Vector2(12, 9)
const LIFETIME: float = 3.0
const COLORS: Array[Color] = [Color("7a4a2a"), Color("2c5aa0"), Color("8e2d2d"), Color("2e7d4f"), Color("6b6f78")]

var velocity: Vector2 = Vector2.ZERO
var fall_gravity: float = 1000.0
var damage: float = 5.0
var knockback: Vector2 = Vector2(240, 170)

var _age: float = 0.0
var _color: Color
var _broken: bool = false


## Mala saindo de `from` e caindo em `target` depois de `flight_time` segundos.
static func create(from: Vector2, target: Vector2, flight_time: float, grav: float,
		dmg: float, push: Vector2) -> ThrownSuitcase:
	var s := ThrownSuitcase.new()
	s.position = from
	s.fall_gravity = grav
	s.damage = dmg
	s.knockback = push
	var t: float = maxf(flight_time, 0.15)
	# Arco: anda dx em t segundos e cai dy, com a gravidade puxando.
	s.velocity = Vector2((target.x - from.x) / t, (target.y - from.y - 0.5 * grav * t * t) / t)
	return s


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 2 # mundo + Player
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = SIZE
	shape.shape = rect
	add_child(shape)
	_color = COLORS[randi() % COLORS.size()]
	z_index = 2
	body_entered.connect(_on_body_entered)
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.died.connect(queue_free) # morreu/renasceu: some com as malas no ar


func _physics_process(delta: float) -> void:
	if _broken:
		return
	_age += delta
	if _age > LIFETIME:
		queue_free()
		return
	velocity.y += fall_gravity * delta
	position += velocity * delta
	rotation += signf(velocity.x) * 9.0 * delta


func _on_body_entered(body: Node2D) -> void:
	if _broken:
		return
	var player := body as Player
	if player:
		# Empurra para onde a mala estava indo (o "de onde veio" fica atrás dela).
		player.take_hit(damage, global_position.x - signf(velocity.x) * 10.0, knockback, "CIA")
	_break()


## Bateu: a mala abre (as duas metades se afastam) e some.
func _break() -> void:
	_broken = true
	set_deferred("monitoring", false)
	queue_redraw()
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.tween_callback(queue_free)


func _process(_delta: float) -> void:
	if _broken:
		queue_redraw()


func _draw() -> void:
	var h: Vector2 = SIZE / 2.0
	var outline := Color("1e2430")
	if _broken:
		# Aberta: tampa e fundo se separando.
		var gap: float = 2.0 + (1.0 - modulate.a) * 6.0
		draw_rect(Rect2(-h.x, -h.y - gap, SIZE.x, h.y), _color)
		draw_rect(Rect2(-h.x, gap, SIZE.x, h.y), _color.darkened(0.2))
		return
	draw_rect(Rect2(-h - Vector2.ONE, SIZE + Vector2(2, 2)), outline)
	draw_rect(Rect2(-h, SIZE), _color)
	draw_rect(Rect2(-h.x, -1, SIZE.x, 1), _color.darkened(0.3)) # zíper
	draw_rect(Rect2(-3, -h.y - 3, 6, 2), outline) # alça
	draw_rect(Rect2(-h.x + 2, -h.y + 1, 2, SIZE.y - 2), Color(1, 1, 1, 0.25)) # brilho
