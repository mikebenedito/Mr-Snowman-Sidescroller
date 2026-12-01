extends SceneTree
## Gera os blocos (tiles) provisórios do terreno: a imagem e o TileSet com a colisão de cada bloco.
## Rodar pela linha de comando, em duas etapas (a imagem precisa ser importada entre elas):
##   Godot_console --headless --path . -s tools/generate_tiles.gd -- image
##   Godot_console --headless --path . --import
##   Godot_console --headless --path . -s tools/generate_tiles.gd -- tileset
##
## Cada peça é um "perfil de altura": para cada x, a altura do chão (y, para baixo).
## Assim o desenho e a colisão saem da mesma conta e sempre batem.

const T := 16 ## Tamanho do bloco em pixels.
const IMAGE_PATH := "res://assets/tiles/terrain_tiles.png"
const TILESET_PATH := "res://assets/tiles/terrain_tileset.tres"
const ATLAS_SIZE := Vector2i(24, 22) ## Em blocos.
## Loop com colisão: 4 quartos de círculo de 5x5 blocos (raio 80 = onde os pés do boneco passam).
## Juntos formam um bloco 10x10 com um buraco redondo; o chão da fase fica logo embaixo.
const LOOP_R := 80.0
## Camadas de física dos quartos de BAIXO (troca de camada estilo Sonic, ver player.gd):
## o boneco só bate no quarto de baixo do lado para onde está indo; o outro ele atravessa (entrada).
const LOOP_LEFT_PHYSICS := 1  ## quarto de baixo-esquerda → camada 5 (valor 16)
const LOOP_RIGHT_PHYSICS := 2 ## quarto de baixo-direita → camada 6 (valor 32)
## Versões de cabeça para baixo (tetos): linha do atlas da peça original → linha da versão invertida.
const FLIP_ROWS := {2: 1, 4: 8, 6: 10}

## Peças: nome, posição no atlas (blocos), tamanho (blocos), cor, tipo do perfil.
## tipo: "floor" = sólido abaixo do perfil; "ceiling" = sólido acima do perfil; "full" = bloco cheio.
var pieces: Array[Dictionary] = [
	{"name": "fill", "at": Vector2i(0, 0), "size": Vector2i(1, 1), "color": Color("3a3f4b"), "kind": "full"},
	{"name": "flat", "at": Vector2i(1, 0), "size": Vector2i(1, 1), "color": Color("43a047"), "kind": "floor", "f": func(_x: float, _w: float) -> float: return 0.0},
	{"name": "slope45_up_right", "at": Vector2i(3, 0), "size": Vector2i(1, 1), "color": Color("fb8c00"), "kind": "floor", "f": func(x: float, w: float) -> float: return w - x},
	{"name": "slope45_up_left", "at": Vector2i(4, 0), "size": Vector2i(1, 1), "color": Color("fb8c00"), "kind": "floor", "f": func(x: float, _w: float) -> float: return x},
	{"name": "ceiling45_right", "at": Vector2i(6, 0), "size": Vector2i(1, 1), "color": Color("e53935"), "kind": "ceiling", "f": func(x: float, _w: float) -> float: return x},
	{"name": "ceiling45_left", "at": Vector2i(7, 0), "size": Vector2i(1, 1), "color": Color("e53935"), "kind": "ceiling", "f": func(x: float, w: float) -> float: return w - x},
	# Plataforma de mão única: atravessa pulando por baixo, pisa por cima. Fina (só o topo do bloco).
	{"name": "ceiling_flat", "at": Vector2i(10, 0), "size": Vector2i(1, 1), "color": Color("2e7d32"), "kind": "ceiling", "f": func(_x: float, _w: float) -> float: return T},
	{"name": "platform", "at": Vector2i(9, 0), "size": Vector2i(1, 1), "color": Color("d7ccc8"), "kind": "platform"},
	# Loop: 4 quartos de círculo com colisão. A fase cria SpeedLoops invisíveis em cima do loop completo
	# (os dois sentidos), que fazem o boneco rápido dar a volta. Também servem sozinhos (half-pipe, parede curva).
	{"name": "loop_top_left", "at": Vector2i(0, 12), "size": Vector2i(5, 5), "color": Color("546e7a"), "kind": "ceiling", "f": func(x: float, _w: float) -> float: return LOOP_R - _arc(LOOP_R - x)},
	{"name": "loop_top_right", "at": Vector2i(5, 12), "size": Vector2i(5, 5), "color": Color("546e7a"), "kind": "ceiling", "f": func(x: float, _w: float) -> float: return LOOP_R - _arc(x)},
	{"name": "loop_bottom_left", "at": Vector2i(0, 17), "size": Vector2i(5, 5), "color": Color("90a4ae"), "kind": "floor", "physics": LOOP_LEFT_PHYSICS, "f": func(x: float, _w: float) -> float: return _arc(LOOP_R - x)},
	{"name": "loop_bottom_right", "at": Vector2i(5, 17), "size": Vector2i(5, 5), "color": Color("90a4ae"), "kind": "floor", "physics": LOOP_RIGHT_PHYSICS, "f": func(x: float, _w: float) -> float: return _arc(x)},
	{"name": "slope2_up_right", "at": Vector2i(0, 2), "size": Vector2i(2, 1), "color": Color("fdd835"), "kind": "floor", "f": func(x: float, w: float) -> float: return T - x * T / w},
	{"name": "slope2_up_left", "at": Vector2i(3, 2), "size": Vector2i(2, 1), "color": Color("fdd835"), "kind": "floor", "f": func(x: float, w: float) -> float: return x * T / w},
	{"name": "slope4_up_right", "at": Vector2i(6, 2), "size": Vector2i(4, 1), "color": Color("29b6f6"), "kind": "floor", "f": func(x: float, w: float) -> float: return T - x * T / w},
	{"name": "slope4_up_left", "at": Vector2i(11, 2), "size": Vector2i(4, 1), "color": Color("29b6f6"), "kind": "floor", "f": func(x: float, w: float) -> float: return x * T / w},
	# Curvas CÔNCAVAS (lado de um vale em U): começam planas e terminam a 45° — sair do topo lança o boneco.
	{"name": "valley_small_up_right", "at": Vector2i(0, 4), "size": Vector2i(2, 1), "color": Color("8e24aa"), "kind": "floor", "f": func(x: float, w: float) -> float: return _concave(x, w, T)},
	{"name": "valley_small_up_left", "at": Vector2i(3, 4), "size": Vector2i(2, 1), "color": Color("8e24aa"), "kind": "floor", "f": func(x: float, w: float) -> float: return _concave(w - x, w, T)},
	{"name": "valley_big_up_right", "at": Vector2i(6, 4), "size": Vector2i(4, 2), "color": Color("ec407a"), "kind": "floor", "f": func(x: float, w: float) -> float: return _concave(x, w, T * 2)},
	{"name": "valley_big_up_left", "at": Vector2i(11, 4), "size": Vector2i(4, 2), "color": Color("ec407a"), "kind": "floor", "f": func(x: float, w: float) -> float: return _concave(w - x, w, T * 2)},
	# Curvas CONVEXAS (topo de morro arredondado): começam a 45° e terminam planas.
	{"name": "hill_small_up_right", "at": Vector2i(0, 6), "size": Vector2i(2, 1), "color": Color("00897b"), "kind": "floor", "f": func(x: float, w: float) -> float: return _convex(x, w, T)},
	{"name": "hill_small_up_left", "at": Vector2i(3, 6), "size": Vector2i(2, 1), "color": Color("00897b"), "kind": "floor", "f": func(x: float, w: float) -> float: return _convex(w - x, w, T)},
	{"name": "hill_big_up_right", "at": Vector2i(6, 6), "size": Vector2i(4, 2), "color": Color("8d6e63"), "kind": "floor", "f": func(x: float, w: float) -> float: return _convex(x, w, T * 2)},
	{"name": "hill_big_up_left", "at": Vector2i(11, 6), "size": Vector2i(4, 2), "color": Color("8d6e63"), "kind": "floor", "f": func(x: float, w: float) -> float: return _convex(w - x, w, T * 2)},
]


## Côncava (subindo para a direita): plana em x=0 (y=h), 45° em x=w (y=0). Largura = 2x altura.
static func _concave(x: float, w: float, h: float) -> float:
	x = clampf(x, 0.0, w)
	return h - h * (x / w) * (x / w)


## Altura do círculo do loop (raio LOOP_R) a uma distância horizontal d do centro.
static func _arc(d: float) -> float:
	return sqrt(maxf(LOOP_R * LOOP_R - d * d, 0.0))


## Convexa (subindo para a direita): 45° em x=0 (y=h), plana em x=w (y=0).
static func _convex(x: float, w: float, h: float) -> float:
	x = clampf(x, 0.0, w)
	return h * (1.0 - x / w) * (1.0 - x / w)


func _initialize() -> void:
	_add_flipped()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if "image" in args:
		_make_image()
	elif "tileset" in args:
		_make_tileset()
	else:
		push_error("Use: -- image   ou   -- tileset")
	quit()


func _surface(piece: Dictionary, x: float) -> float:
	if piece.kind == "full" or piece.kind == "platform":
		return 0.0
	var w: float = piece.size.x * T
	return (piece.f as Callable).call(x, w)


const PLATFORM_THICKNESS := 5.0 ## Espessura da plataforma de mão única (px).


func _is_solid(piece: Dictionary, x: float, y: float) -> bool:
	if piece.kind == "platform":
		return y < PLATFORM_THICKNESS
	var s: float = _surface(piece, x)
	if piece.kind == "ceiling":
		return y <= s
	return y >= s


func _make_image() -> void:
	var img := Image.create(ATLAS_SIZE.x * T, ATLAS_SIZE.y * T, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for piece in pieces:
		var origin: Vector2i = piece.at * T
		var w: int = piece.size.x * T
		var h: int = piece.size.y * T
		var col: Color = piece.color
		for px in w:
			var top_found: bool = false
			for py in h:
				var y: int = py if piece.kind != "ceiling" else h - 1 - py
				if not _is_solid(piece, px + 0.5, y + 0.5):
					continue
				var c: Color = col
				# Borda da superfície mais clara (2 px), para enxergar bem onde o boneco pisa.
				if piece.kind != "full" and not top_found:
					c = col.lightened(0.55)
				elif piece.kind != "full" and _edge_distance(piece, px + 0.5, y + 0.5) < 2.5:
					c = col.lightened(0.55)
				elif (px + y) % 8 == 0:
					c = col.darkened(0.12) # textura leve para ver o movimento
				top_found = true
				img.set_pixel(origin.x + px, origin.y + y, c)
		# Grade fina marcando os blocos dentro de peças grandes (ajuda a encaixar).
		for gx in range(1, piece.size.x):
			for py in h:
				var p := Vector2i(origin.x + gx * T, origin.y + py)
				if img.get_pixel(p.x, p.y).a > 0.0:
					img.set_pixel(p.x, p.y, img.get_pixel(p.x, p.y).darkened(0.25))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/tiles"))
	var err: Error = img.save_png(IMAGE_PATH)
	print("imagem salva: ", IMAGE_PATH, " (", error_string(err), ")")


func _edge_distance(piece: Dictionary, x: float, y: float) -> float:
	return absf(y - _surface(piece, x))


func _make_tileset() -> void:
	var texture: Texture2D = load(IMAGE_PATH)
	if texture == null:
		push_error("Imagem não importada. Rode --import antes.")
		return
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1) # camada 1 = mundo
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_physics_layer() # LOOP_LEFT_PHYSICS
	ts.set_physics_layer_collision_layer(1, 16)
	ts.set_physics_layer_collision_mask(1, 0)
	ts.add_physics_layer() # LOOP_RIGHT_PHYSICS
	ts.set_physics_layer_collision_layer(2, 32)
	ts.set_physics_layer_collision_mask(2, 0)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = texture
	atlas.texture_region_size = Vector2i(T, T)
	ts.add_source(atlas, 0)
	var count: int = 0
	for piece in pieces:
		var layer: int = piece.get("physics", 0)
		for ty in piece.size.y:
			for tx in piece.size.x:
				var poly: PackedVector2Array = _tile_polygon(piece, tx, ty)
				if piece.kind == "platform":
					var h := Vector2(T / 2.0, T / 2.0)
					poly = PackedVector2Array([Vector2(0, 0) - h, Vector2(T, 0) - h, Vector2(T, PLATFORM_THICKNESS) - h, Vector2(0, PLATFORM_THICKNESS) - h])
				if poly.is_empty():
					continue # bloco vazio dentro da peça (ex.: parte de cima da curva)
				var coords: Vector2i = piece.at + Vector2i(tx, ty)
				atlas.create_tile(coords)
				var data: TileData = atlas.get_tile_data(coords, 0)
				data.add_collision_polygon(layer)
				data.set_collision_polygon_points(layer, 0, poly)
				if piece.kind == "platform":
					data.set_collision_polygon_one_way(layer, 0, true)
				count += 1
	var err: Error = ResourceSaver.save(ts, TILESET_PATH)
	print("tileset salvo: ", TILESET_PATH, " com ", count, " blocos (", error_string(err), ")")


## Colisão de um bloco da peça (coordenadas relativas ao centro do bloco, como o Godot pede).
func _tile_polygon(piece: Dictionary, tx: int, ty: int) -> PackedVector2Array:
	var ox: float = tx * T
	var oy: float = ty * T
	var tops := PackedVector2Array()
	var any_solid: bool = false
	var all_full: bool = true
	# Pontos a cada 1 px + os pontos EXATOS onde a superfície cruza a borda de cima/baixo do bloco.
	# Sem isso, a emenda entre blocos fica com um "degrauzinho" onde o boneco engancha.
	var xs: Array[float] = []
	for i in range(T + 1):
		xs.append(float(i))
	for i in range(T):
		for edge in [0.0, float(T)]:
			var a: float = _surface(piece, ox + i) - oy - edge
			var b: float = _surface(piece, ox + i + 1) - oy - edge
			if a * b < 0.0:
				xs.append(_crossing(piece, ox, oy + edge, float(i), float(i + 1)))
	xs.sort()
	for x in xs:
		var s: float = _surface(piece, ox + x) - oy
		var yy: float
		if piece.kind == "ceiling":
			yy = clampf(s, 0.0, T) # sólido de 0 até yy
			if yy > 0.01: any_solid = true
			if yy < T - 0.01: all_full = false
		else:
			yy = clampf(s, 0.0, T) # sólido de yy até T
			if yy < T - 0.01: any_solid = true
			if yy > 0.01: all_full = false
		tops.append(Vector2(x, yy))
	if not any_solid:
		return PackedVector2Array()
	var half := Vector2(T / 2.0, T / 2.0)
	if all_full:
		return PackedVector2Array([Vector2(0, 0) - half, Vector2(T, 0) - half, Vector2(T, T) - half, Vector2(0, T) - half])
	var poly := PackedVector2Array()
	if piece.kind == "ceiling":
		poly.append(Vector2(0, 0) - half)
		poly.append(Vector2(T, 0) - half)
		for i in range(tops.size() - 1, -1, -1):
			poly.append(tops[i] - half)
	else:
		for p in tops:
			poly.append(p - half)
		poly.append(Vector2(T, T) - half)
		poly.append(Vector2(0, T) - half)
	return _dedupe(poly)


## x (local ao bloco) onde a superfície passa exatamente pela altura y_world, entre x0 e x1.
func _crossing(piece: Dictionary, ox: float, y_world: float, x0: float, x1: float) -> float:
	for i in 30:
		var m: float = (x0 + x1) * 0.5
		var a: float = _surface(piece, ox + x0) - y_world
		var c: float = _surface(piece, ox + m) - y_world
		if a * c <= 0.0:
			x1 = m
		else:
			x0 = m
	return (x0 + x1) * 0.5


func _dedupe(poly: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly:
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 0.01:
			out.append(p)
	if out.size() > 1 and out[0].distance_to(out[out.size() - 1]) < 0.01:
		out.remove_at(out.size() - 1)
	# Remove pontos alinhados (inclusive "ida e volta" pela borda): o Godot não aceita.
	var changed: bool = true
	while changed and out.size() > 3:
		changed = false
		for i in out.size():
			var a: Vector2 = out[(i - 1 + out.size()) % out.size()]
			var b: Vector2 = out[i]
			var c: Vector2 = out[(i + 1) % out.size()]
			if absf((b - a).cross(c - b)) < 0.01:
				out.remove_at(i)
				changed = true
				break
	return out


## Cria a versão de cabeça para baixo (teto) das ladeiras e curvas.
## Mesma posição na horizontal, com o perfil espelhado na vertical.
func _add_flipped() -> void:
	var flipped: Array[Dictionary] = []
	for piece in pieces:
		var row: int = piece.at.y
		if piece.kind != "floor" or not FLIP_ROWS.has(row):
			continue
		var h: float = piece.size.y * T
		var original: Callable = piece.f
		flipped.append({
			"name": "ceiling_" + piece.name,
			"at": Vector2i(piece.at.x, FLIP_ROWS[row]),
			"size": piece.size,
			"color": (piece.color as Color).darkened(0.3),
			"kind": "ceiling",
			"f": func(x: float, w: float) -> float: return h - original.call(x, w),
		})
	pieces.append_array(flipped)

