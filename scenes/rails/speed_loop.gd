@tool
class_name SpeedLoop
extends Node2D
## Trilho de velocidade (estilo Sonic). Dois formatos:
## - LOOP: volta de 360°. Rápido o bastante (min_speed) → o boneco segue a curva sozinho
##   e sai do outro lado. Devagar → sobe só um pedaço da curva e escorrega de volta.
## - DROP_TURN: "descida com curva" que liga uma linha do mapa à de baixo, invertendo
##   a direção (desce pela parede e a curva de baixo solta o boneco indo para o outro lado).
##
## Origem (0, 0) = no chão, na entrada. O chão (antes e depois) é da fase (Terrain).
## direction = 1: entra indo para a direita. -1: entra indo para a esquerda.

enum Shape { LOOP, DROP_TURN }

@export var shape: Shape = Shape.LOOP:
	set(value):
		shape = value
		_rebuild()
@export var radius: float = 80.0:
	set(value):
		radius = maxf(value, 30.0)
		_rebuild()
@export_enum("Direita:1", "Esquerda:-1") var direction: int = 1:
	set(value):
		direction = value
		_rebuild()
@export var min_speed: float = 380.0 ## Velocidade mínima para o trilho "pegar" o boneco.
@export var ride_min_speed: float = 0.0 ## Velocidade mínima durante o trilho (DROP_TURN: garante o loop seguinte).
@export var lead_in: float = 24.0    ## LOOP: trecho reto antes da curva (onde o loop "pega" o boneco).
@export var exit_shift: float = 24.0 ## LOOP: quanto a saída fica deslocada para frente da entrada.
@export var block_angle: float = 60.0 ## LOOP: quanto da curva de entrada é sólida (graus), para o boneco lento escorregar.
@export var slide_back_speed: float = 220.0 ## LOOP: velocidade com que o boneco lento escorrega de volta.
## LOOP: cria a parte sólida invisível da entrada. Desligado nos loops de tile (a colisão é dos tiles).
@export var solid_entry: bool = true
@export var drop_height: float = 700.0:  ## DROP_TURN: altura da descida (da linha de cima até a de baixo).
	set(value):
		drop_height = maxf(value, 120.0)
		_rebuild()
@export var turn_radius: float = 40.0:   ## DROP_TURN: raio das curvas de cima e de baixo.
	set(value):
		turn_radius = maxf(value, 20.0)
		_rebuild()
## Desligue para usar um loop desenhado com tiles: o trilho continua funcionando, só não desenha a pista
## (no editor aparece só uma linha fina de guia, para encaixar nos tiles).
@export var show_track: bool = true:
	set(value):
		show_track = value
		queue_redraw()
@export var track_color: Color = Color("8a96a3"):
	set(value):
		track_color = value
		queue_redraw()

## Caminho que os pés do boneco seguem (coordenadas locais), com o "para cima" do boneco em cada ponto.
var _points := PackedVector2Array()
var _ups := PackedVector2Array()
var _dist := PackedFloat32Array()
var _length: float = 0.0
var _entry_len: float = 24.0
var _blocker: StaticBody2D
var _blocker_shape: CollisionPolygon2D
var _player: Player


func _ready() -> void:
	_rebuild()
	if Engine.is_editor_hint():
		return
	if shape == Shape.LOOP and solid_entry:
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
	if Engine.is_editor_hint() or _player == null or _player.is_on_loop() or _player.is_on_surface():
		return
	# Boneco na entrada, indo na direção do trilho e rápido o bastante → começa.
	var local: Vector2 = to_local(_player.global_position)
	var along: float = local.x * direction
	var speed: float = _player.velocity.x * direction
	# Janela de pelo menos 24 px: parado no fundo de um loop de tile, um dash já faz dar a volta.
	var window: float = maxf(_entry_len, 24.0)
	if along > -30.0 and along < window + 4.0 and absf(local.y) < 20.0 and speed >= maxf(min_speed, 20.0):
		_player.start_loop(self, clampf(along, 0.0, window), maxf(speed, ride_min_speed))
	# Lento demais: subiu um pedaço da curva e perdeu força → escorrega de volta.
	# (Só se ele está virado para o sentido deste loop: um anel de tiles tem um loop para cada sentido.)
	elif shape == Shape.LOOP and _player.facing == direction and along > lead_in and along < lead_in + radius and local.y < -6.0 and speed < 60.0:
		_player.velocity.x = -direction * slide_back_speed


## Comprimento total do caminho.
func length() -> float:
	return _length


## Posição global dos pés do boneco no caminho.
func point_at(offset: float) -> Vector2:
	return to_global(_sample(_points, offset))


## Direção do movimento (normalizada, global) no caminho.
func tangent_at(offset: float) -> Vector2:
	# Limita antes de medir: passando do fim, a direção seria zero.
	offset = clampf(offset, 2.0, _length - 2.0)
	var a: Vector2 = _sample(_points, offset - 2.0)
	var b: Vector2 = _sample(_points, offset + 2.0)
	return global_transform.basis_xform(b - a).normalized()


## "Para cima" do boneco (cabeça) nesse ponto do caminho.
func up_at(offset: float) -> Vector2:
	return global_transform.basis_xform(_sample(_ups, offset)).normalized()


## Para que lado (x) o boneco sai do trilho: 1 = direita, -1 = esquerda.
func exit_direction() -> int:
	return int(signf(tangent_at(_length).x))


func _sample(arr: PackedVector2Array, offset: float) -> Vector2:
	if arr.is_empty():
		return Vector2.ZERO
	offset = clampf(offset, 0.0, _length)
	# Busca binária no comprimento acumulado.
	var lo: int = 0
	var hi: int = _dist.size() - 1
	while hi - lo > 1:
		var mid: int = (lo + hi) / 2
		if _dist[mid] <= offset:
			lo = mid
		else:
			hi = mid
	var seg: float = _dist[hi] - _dist[lo]
	var t: float = 0.0 if seg <= 0.0 else (offset - _dist[lo]) / seg
	return arr[lo].lerp(arr[hi], t)


func _rebuild() -> void:
	_points = PackedVector2Array()
	_ups = PackedVector2Array()
	if shape == Shape.LOOP:
		_build_loop()
	else:
		_build_drop_turn()
	# Espelha para a esquerda.
	if direction < 0:
		for i in _points.size():
			_points[i].x = -_points[i].x
			_ups[i].x = -_ups[i].x
	_dist = PackedFloat32Array()
	_dist.resize(_points.size())
	var total: float = 0.0
	for i in _points.size():
		if i > 0:
			total += _points[i].distance_to(_points[i - 1])
		_dist[i] = total
	_length = total
	if _blocker_shape:
		_blocker_shape.polygon = _blocker_polygon()
	queue_redraw()


func _add(p: Vector2, up: Vector2) -> void:
	_points.append(p)
	_ups.append(up.normalized())


## LOOP (montado indo para a direita): entra reto, dá a volta subindo pela frente e sai reto do outro lado.
func _build_loop() -> void:
	_entry_len = lead_in
	_add(Vector2.ZERO, Vector2.UP)
	var c := Vector2(lead_in, -radius)
	var steps: int = 72
	for i in range(steps + 1):
		var t: float = float(i) / steps
		var a: float = PI / 2.0 - TAU * t # começa embaixo e sobe pela frente
		var center: Vector2 = c + Vector2(exit_shift * t, 0.0)
		var p: Vector2 = center + Vector2(cos(a), sin(a)) * radius
		_add(p, center - p) # cabeça para o centro do loop
	# Saída reta: vai além da parte sólida da entrada antes de soltar o boneco.
	_add(c + Vector2(exit_shift + radius + 40.0, radius), Vector2.UP)


## DROP_TURN (montado indo para a direita): anda um pouco, passa pela quina, desce pela
## parede, e a curva de baixo solta o boneco indo para a ESQUERDA na linha de baixo.
func _build_drop_turn() -> void:
	var r: float = turn_radius
	var top: float = 40.0
	_entry_len = top
	_add(Vector2.ZERO, Vector2.UP)
	_add(Vector2(top, 0.0), Vector2.UP)
	# Quina de cima (convexa): de "indo para a direita" para "descendo".
	var c1 := Vector2(top, r)
	for i in range(1, 13):
		var phi: float = -PI / 2.0 + (PI / 2.0) * float(i) / 12.0
		var p: Vector2 = c1 + Vector2(cos(phi), sin(phi)) * r
		_add(p, p - c1)
	# Descida (o boneco dá uma cambalhota aqui e fica com os pés na parede da direita).
	var x: float = top + r
	_add(Vector2(x, r + 1.0), Vector2.LEFT)
	_add(Vector2(x, drop_height - r), Vector2.LEFT)
	# Curva de baixo (côncava): de "descendo" para "indo para a esquerda".
	var c2 := Vector2(top, drop_height - r)
	for i in range(1, 13):
		var phi: float = (PI / 2.0) * float(i) / 12.0
		var p: Vector2 = c2 + Vector2(cos(phi), sin(phi)) * r
		_add(p, c2 - p)
	_add(Vector2(top - 60.0, drop_height), Vector2.UP)


## LOOP: parte sólida da entrada da curva (o boneco lento sobe um pouco e escorrega de volta).
func _blocker_polygon() -> PackedVector2Array:
	var c := Vector2(lead_in * direction, -radius)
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
	return poly


func _draw() -> void:
	# Pista: desenhada do lado dos pés do boneco. Quebra onde o boneco "troca de parede".
	var strip := PackedVector2Array()
	for i in _points.size():
		# Trechos retos no chão não precisam de pista (o chão da fase já está lá).
		var on_ground: bool = _ups[i].is_equal_approx(Vector2.UP)
		if on_ground or (i > 0 and _ups[i].dot(_ups[i - 1]) < 0.0):
			_draw_strip(strip)
			strip = PackedVector2Array()
		if not on_ground:
			strip.append(_points[i] - _ups[i] * 4.0)
	_draw_strip(strip)
	if shape == Shape.LOOP and show_track and solid_entry:
		draw_colored_polygon(_blocker_polygon(), track_color.darkened(0.2))
	if Engine.is_editor_hint():
		draw_circle(Vector2.ZERO, 4.0, Color.YELLOW) # entrada


func _draw_strip(strip: PackedVector2Array) -> void:
	if strip.size() < 2:
		return
	if not show_track:
		if Engine.is_editor_hint():
			draw_polyline(strip, Color(1, 0.9, 0.2, 0.8), 1.0) # guia fino só no editor
		return
	draw_polyline(strip, track_color, 8.0)
	draw_polyline(strip, Color.WHITE, 2.0)


# --- Loops pintados com tiles ---

## Blocos do loop no atlas (tools/generate_tiles.gd): 4 quartos de 5x5 formando um bloco 10x10.
## Marcador = bloco de baixo-esquerda do quarto de baixo-direita: fica bem embaixo do centro do loop.
const LOOP_TILE_MARK := Vector2i(5, 21)
## Blocos que precisam estar no lugar, relativos ao marcador (no mapa → no atlas): pontas de cada quarto,
## para um bloco solto não fazer um meio-loop virar "loop completo" (o trilho andaria no ar).
const LOOP_TILE_OTHERS := {
	Vector2i(-1, 0): Vector2i(4, 21), Vector2i(-5, -4): Vector2i(0, 17), # baixo-esquerda (fundo e topo da parede)
	Vector2i(4, -4): Vector2i(9, 17), # baixo-direita (topo da parede)
	Vector2i(-5, -5): Vector2i(0, 16), Vector2i(-1, -9): Vector2i(4, 12), # cima-esquerda
	Vector2i(4, -5): Vector2i(9, 16), Vector2i(0, -9): Vector2i(5, 12), # cima-direita
}


## Procura loops completos pintados no terreno e cria em cada um dois SpeedLoops invisíveis
## (um para cada sentido). Chamado pela fase no _ready. Retorna quantos loops achou.
static func spawn_from_terrain(terrain: TileMapLayer, parent: Node) -> int:
	var count: int = 0
	var half: Vector2 = Vector2(terrain.tile_set.tile_size) / 2.0
	for cell in terrain.get_used_cells():
		if terrain.get_cell_atlas_coords(cell) != LOOP_TILE_MARK:
			continue
		var complete: bool = true
		for offset: Vector2i in LOOP_TILE_OTHERS:
			if terrain.get_cell_atlas_coords(cell + offset) != LOOP_TILE_OTHERS[offset]:
				complete = false
		if not complete:
			continue # só um pedaço (ex.: half-pipe): fica só a colisão normal
		# Entrada = no chão, bem embaixo do centro (canto de baixo-esquerda do marcador).
		var ground: Vector2 = terrain.to_global(terrain.map_to_local(cell) + Vector2(-half.x, half.y))
		for dir in [1, -1]:
			var loop := SpeedLoop.new()
			loop.name = "TileLoop%d%s" % [count, "R" if dir > 0 else "L"]
			loop.radius = 80.0
			loop.lead_in = 0.0
			loop.exit_shift = 0.0
			loop.show_track = false
			loop.solid_entry = false
			loop.direction = dir
			parent.add_child(loop)
			loop.global_position = ground
		count += 1
	return count
