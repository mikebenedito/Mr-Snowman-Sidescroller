@tool
class_name SpeedLoop
extends Node2D
## Loop estilo "trilho" (360°, estilo Sonic).
## Se o boneco chega na entrada rápido o bastante, ele segue a curva sozinho, sem perder
## velocidade, e sai do outro lado. Devagar, ele sobe só um pedaço da curva e escorrega de volta.
##
## Origem (0, 0) = no chão, na entrada do loop. O chão embaixo do loop é da fase (Terrain).
## direction = 1: entra indo para a direita. -1: entra indo para a esquerda.

@export var radius: float = 80.0:
	set(value):
		radius = maxf(value, 30.0)
		_rebuild()
@export_enum("Direita:1", "Esquerda:-1") var direction: int = 1:
	set(value):
		direction = value
		_rebuild()
@export var min_speed: float = 380.0 ## Velocidade mínima para conseguir dar a volta.
@export var lead_in: float = 24.0    ## Trecho reto antes da curva (onde o loop "pega" o boneco).
@export var exit_shift: float = 24.0 ## Quanto a saída fica deslocada para frente da entrada.
@export var block_angle: float = 60.0 ## Quanto da curva de entrada é sólida (graus), para o boneco lento escorregar.
@export var slide_back_speed: float = 220.0 ## Velocidade com que o boneco lento escorrega de volta.
@export var track_color: Color = Color("8a96a3"):
	set(value):
		track_color = value
		queue_redraw()

## Caminho que os pés do boneco seguem (coordenadas locais).
var _curve: Curve2D = Curve2D.new()
var _length: float = 0.0
var _blocker: StaticBody2D
var _blocker_shape: CollisionPolygon2D
var _player: Player


func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		return
	_blocker = StaticBody2D.new()
	_blocker.collision_layer = 1
	_blocker.collision_mask = 0
	_blocker_shape = CollisionPolygon2D.new()
	_blocker_shape.polygon = _blocker_polygon()
	_blocker.add_child(_blocker_shape)
	add_child(_blocker)
	_find_player.call_deferred()


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or _player == null or _player.is_on_loop():
		return
	# Boneco na entrada, indo na direção do loop e rápido o bastante → começa a volta.
	var local: Vector2 = to_local(_player.global_position)
	var along: float = local.x * direction
	var speed: float = _player.velocity.x * direction
	if along > -30.0 and along < lead_in + 4.0 and absf(local.y) < 20.0 and speed >= min_speed:
		_player.start_loop(self, clampf(along, 0.0, lead_in), speed)
	# Lento demais: subiu um pedaço da curva e perdeu força → escorrega de volta.
	elif along > lead_in and along < lead_in + radius and local.y < -6.0 and speed < 60.0:
		_player.velocity.x = -direction * slide_back_speed


## Comprimento total do caminho.
func length() -> float:
	return _length


## Posição global dos pés do boneco no caminho.
func point_at(offset: float) -> Vector2:
	return to_global(_curve.sample_baked(clampf(offset, 0.0, _length)))


## Direção do movimento (normalizada, global) no caminho.
func tangent_at(offset: float) -> Vector2:
	# Limita antes de medir: passando do fim, a direção seria zero.
	offset = clampf(offset, 2.0, _length - 2.0)
	var a: Vector2 = _curve.sample_baked(offset - 2.0)
	var b: Vector2 = _curve.sample_baked(offset + 2.0)
	return global_transform.basis_xform(b - a).normalized()


func _rebuild() -> void:
	_curve = Curve2D.new()
	_curve.bake_interval = 2.0
	for p in _path_points():
		_curve.add_point(p)
	_length = _curve.get_baked_length()
	if _blocker_shape:
		_blocker_shape.polygon = _blocker_polygon()
	queue_redraw()


func _center() -> Vector2:
	return Vector2(lead_in * direction, -radius)


## Pontos da volta: entra reto, dá a volta subindo pela frente e sai reto do outro lado.
func _path_points() -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.append(Vector2.ZERO)
	var c: Vector2 = _center()
	var steps: int = 72
	for i in range(steps + 1):
		var t: float = float(i) / steps
		var a: float = PI / 2.0 - TAU * t # começa embaixo e sobe pela frente
		var p := Vector2(cos(a) * radius + exit_shift * t, sin(a) * radius)
		pts.append(c + Vector2(p.x * direction, p.y))
	# Saída reta: vai além da parte sólida da entrada antes de soltar o boneco.
	var exit_len: float = radius + 40.0
	pts.append(c + Vector2((exit_shift + exit_len) * direction, radius))
	return pts


## Parte sólida da entrada da curva (o boneco lento sobe um pouco e escorrega de volta).
func _blocker_polygon() -> PackedVector2Array:
	var c: Vector2 = _center()
	var poly := PackedVector2Array()
	var steps: int = 12
	for i in range(steps + 1):
		var a: float = PI / 2.0 - deg_to_rad(block_angle) * float(i) / steps
		poly.append(c + Vector2(cos(a) * radius * direction, sin(a) * radius))
	var top: Vector2 = poly[poly.size() - 1]
	var outer_x: float = c.x + (radius + 10.0) * direction
	poly.append(Vector2(outer_x, top.y))
	poly.append(Vector2(outer_x, 4.0))
	poly.append(Vector2(c.x, 4.0))
	if direction < 0:
		poly.reverse()
	return poly


func _draw() -> void:
	var c: Vector2 = _center()
	# Pista do loop (por fora do caminho dos pés), com o deslocamento da saída.
	var track := PackedVector2Array()
	var steps: int = 72
	for i in range(steps + 1):
		var t: float = float(i) / steps
		var a: float = PI / 2.0 - TAU * t
		var r: float = radius + 4.0
		track.append(c + Vector2((cos(a) * r + exit_shift * t) * direction, sin(a) * r))
	draw_polyline(track, track_color, 8.0)
	draw_polyline(track, Color.WHITE, 2.0)
	# Parte sólida da entrada.
	draw_colored_polygon(_blocker_polygon(), track_color.darkened(0.2))
	if Engine.is_editor_hint():
		draw_circle(Vector2.ZERO, 4.0, Color.YELLOW) # entrada
