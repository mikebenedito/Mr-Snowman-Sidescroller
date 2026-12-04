@tool
class_name Obstacle
extends StaticBody2D
## Obstáculo da rua (estilo norte-americano) e do aeroporto (fase 2). Desenho provisório até a Fase 6.
## A colisão fica no CollisionShape2D/CollisionPolygon2D de cada cena.
## Origem (0, 0) = no chão, no meio do objeto.

enum Kind { TRASH_CAN, MAILBOX, CAR, GRILL, SUITCASE, SUITCASE_PILE, SLEEPER, LUGGAGE_CART, CHAIRS, BUCKET, WET_FLOOR_SIGN, CONE }

@export var kind: Kind = Kind.TRASH_CAN:
	set(value):
		kind = value
		queue_redraw()
## Cor do carro (e da mala / roupa de quem dorme, se `use_car_color` estiver ligado).
@export var car_color: Color = Color("c0392b"):
	set(value):
		car_color = value
		queue_redraw()
## Mala, pilha de malas, pessoa dormindo e carrinho: cores e detalhes sorteados.
## -1 = sorteio pelo nome do nó (cada cópia fica diferente); 0 ou mais = escolha um número até gostar.
@export var look: int = -1:
	set(value):
		look = value
		queue_redraw()
## Ligado: a mala / roupa de quem dorme usa a `car_color` em vez da cor sorteada.
@export var use_car_color: bool = false:
	set(value):
		use_car_color = value
		queue_redraw()

## Lata de lixo, caixa de correio, mala, balde, placa de chão molhado e cone podem ser atropelados pelo boneco em alta velocidade.
@export var knockable: bool = true

var _time: float = 0.0
var _knocked: bool = false
var _home_position: Vector2
var _home_layer: int = 1
var _tween: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		renamed.connect(queue_redraw) # o sorteio usa o nome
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
	return knockable and not _knocked and kind in [Kind.TRASH_CAN, Kind.MAILBOX, Kind.SUITCASE, Kind.BUCKET, Kind.WET_FLOOR_SIGN, Kind.CONE]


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
	if kind == Kind.GRILL or kind == Kind.SLEEPER:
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
		Kind.SUITCASE:
			_draw_suitcase()
		Kind.SUITCASE_PILE:
			_draw_suitcase_pile()
		Kind.SLEEPER:
			_draw_sleeper()
		Kind.LUGGAGE_CART:
			_draw_luggage_cart()
		Kind.CHAIRS:
			_draw_chairs()
		Kind.BUCKET:
			_draw_bucket()
		Kind.WET_FLOOR_SIGN:
			_draw_wet_floor_sign()
		Kind.CONE:
			_draw_cone()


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

# --- Aeroporto (fase 2) ---
# Mala, pilha de malas, pessoa dormindo e carrinho sorteiam cores e detalhes pelo `look`
# (padrão: pelo nome do nó, então cada cópia na fase fica diferente).

const LUGGAGE_COLORS: Array[Color] = [
	Color("2c5aa0"), Color("c0392b"), Color("27ae60"), Color("8e44ad"), Color("d35400"), Color("7a4a2a"),
	Color("16a085"), Color("e84393"), Color("f1c40f"), Color("34495e"), Color("6b6f78"), Color("1abc9c"),
	Color("b33939"), Color("40407a"), Color("ff7f50"), Color("2d3436"),
]
const SKIN_TONES: Array[Color] = [Color("f1c27d"), Color("e0ac69"), Color("c68642"), Color("8d5524"), Color("ffdbac")]
const HAIR_COLORS: Array[Color] = [Color("2b1d14"), Color("5a3a22"), Color("a0662f"), Color("e6c35c"), Color("b0b0b0"), Color("c0392b")]
const CLOTH_COLORS: Array[Color] = [
	Color("8e44ad"), Color("2c5aa0"), Color("c0392b"), Color("27ae60"), Color("d35400"), Color("f1c40f"),
	Color("16a085"), Color("e84393"), Color("7f8c8d"), Color("ecf0f1"), Color("34495e"), Color("6d214f"),
]
const PANTS_COLORS: Array[Color] = [Color("2b3a55"), Color("3d3d3d"), Color("6b4a2b"), Color("4b6584"), Color("c8b68e")]
const DARK := Color("2b2b2b")
const STICKER_COLORS: Array[Color] = [Color("ffffff"), Color("ffd34d"), Color("ff6b6b"), Color("74b9ff")]


## Sorteio do visual (mala, pilha, pessoa dormindo, carrinho). Mesmo `look` = mesmo desenho.
func _look_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = look if look >= 0 else hash(String(name))
	return rng


static func _pick(rng: RandomNumberGenerator, list: Array[Color]) -> Color:
	return list[rng.randi() % list.size()]

## Estática: a esteira de malas (`BaggageBelt`) também usa, passando `ci` = quem desenha.
static func draw_bag(ci: CanvasItem, r: Rect2, color: Color, rng: RandomNumberGenerator) -> void:
## Uma mala no retângulo `r`: cor + estilo sorteados (lisa, rígida com frisos, cinta, adesivos, faixa).
	ci.draw_rect(r, color)
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), color.lightened(0.25))
	ci.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), color.darkened(0.3))
	var style: int = rng.randi() % 5
	match style:
		1: # rígida: frisos verticais
			var x: float = r.position.x + 3.0
			while x < r.end.x - 2.0:
				ci.draw_rect(Rect2(x, r.position.y + 2, 1, r.size.y - 3), color.darkened(0.2))
				x += 4.0
		2: # cinta atravessada
			var strap: Color = _pick(rng, LUGGAGE_COLORS)
			ci.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.45, r.size.x, 2), strap)
			ci.draw_rect(Rect2(r.get_center().x - 1, r.position.y + r.size.y * 0.45 - 1, 3, 4), Color("d0d0d0"))
		3: # adesivos de viagem
			for i in 2:
				var s := Vector2(3, 3)
				var p := Vector2(rng.randf_range(r.position.x + 1, r.end.x - 4), rng.randf_range(r.position.y + 2, r.end.y - 4))
				ci.draw_rect(Rect2(p.round(), s), _pick(rng, STICKER_COLORS))
		4: # faixa larga de outra cor
			ci.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * 0.3, r.size.x, r.size.y * 0.25), color.lightened(0.35))
		_: # lisa com zíper
			ci.draw_rect(Rect2(r.get_center().x - 1, r.position.y + 2, 2, r.size.y - 3), color.darkened(0.25))
	if rng.randf() < 0.4: # etiqueta pendurada
		ci.draw_rect(Rect2(r.end.x - 1, r.position.y + 2, 2, 3), Color("fdf6e3"))


func _draw_suitcase() -> void:
	var rng := _look_rng()
	var color: Color = car_color if use_car_color else _pick(rng, LUGGAGE_COLORS)
	draw_bag(self, Rect2(-8, -14, 16, 13), color, rng)
	draw_rect(Rect2(-3, -17, 6, 3), DARK) # alça
	draw_rect(Rect2(-2, -16, 4, 1), color)
	draw_rect(Rect2(-6, -1, 2, 1), DARK) # rodinhas
	draw_rect(Rect2(4, -1, 2, 1), DARK)


func _draw_suitcase_pile() -> void:
	var rng := _look_rng()
	var rows := [Rect2(-11, -10, 22, 10), Rect2(-9, -19, 17, 9), Rect2(-10, -27, 19, 8), Rect2(-6, -34, 12, 7)]
	for i in rows.size():
		draw_bag(self, rows[i], _pick(rng, LUGGAGE_COLORS), rng)


func _draw_sleeper() -> void:
	# Pessoa dormindo deitada no chão (cabeça na mochila), com "Zzz" saindo.
	var rng := _look_rng()
	var skin: Color = _pick(rng, SKIN_TONES)
	var hair: Color = _pick(rng, HAIR_COLORS)
	var shirt: Color = car_color if use_car_color else _pick(rng, CLOTH_COLORS)
	var pants: Color = _pick(rng, PANTS_COLORS)
	var pillow: int = rng.randi() % 3 # 0 mochila, 1 travesseiro de pescoço, 2 mala
	var extra: int = rng.randi() % 5 # 0 nada, 1 boné, 2 fone, 3 cobertor, 4 jornal na cara
	match pillow:
		0: draw_rect(Rect2(-15, -6, 6, 6), _pick(rng, LUGGAGE_COLORS).darkened(0.2))
		1: draw_rect(Rect2(-15, -5, 7, 4), _pick(rng, CLOTH_COLORS).lightened(0.2))
		_: draw_bag(self, Rect2(-16, -7, 8, 7), _pick(rng, LUGGAGE_COLORS), rng)
	draw_rect(Rect2(-11, -10, 6, 5), skin) # cabeça
	draw_rect(Rect2(-11, -11, 6, 2), hair)
	draw_rect(Rect2(-5, -8, 12, 7), shirt) # corpo
	draw_rect(Rect2(-1, -7, 4, 2), skin) # mão na barriga
	draw_rect(Rect2(7, -6, 9, 4), pants) # pernas
	draw_rect(Rect2(15, -7, 2, 5), Color("222222"))
	match extra:
		1: # boné
			var cap: Color = _pick(rng, CLOTH_COLORS)
			draw_rect(Rect2(-11, -12, 6, 2), cap)
			draw_rect(Rect2(-5, -11, 2, 1), cap)
		2: # fone de ouvido
			draw_rect(Rect2(-12, -12, 8, 1), DARK)
			draw_rect(Rect2(-9, -9, 2, 3), DARK)
		3: # cobertor
			var blanket: Color = _pick(rng, CLOTH_COLORS)
			draw_rect(Rect2(-5, -8, 20, 6), blanket)
			draw_rect(Rect2(-5, -8, 20, 1), blanket.lightened(0.25))
		4: # jornal no rosto
			draw_rect(Rect2(-12, -11, 7, 4), Color("ecebe4"))
			draw_rect(Rect2(-11, -10, 5, 1), Color("9a9a9a"))
	var t: float = fmod(_time * 0.7, 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(-8 + t * 4.0, -14 - t * 10.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1, 1.0 - t))


func _draw_luggage_cart() -> void:
	var rng := _look_rng()
	var metal := Color("9aa3a8")
	draw_rect(Rect2(-22, -6, 44, 2), metal) # base
	draw_rect(Rect2(20, -26, 2, 22), metal) # alça
	draw_rect(Rect2(18, -27, 6, 2), metal)
	draw_bag(self, Rect2(-20, -16, 16, 10), _pick(rng, LUGGAGE_COLORS), rng) # malas em cima
	draw_bag(self, Rect2(-3, -18, 20, 12), _pick(rng, LUGGAGE_COLORS), rng)
	if rng.randf() < 0.5:
		draw_bag(self, Rect2(-17, -22, 10, 6), _pick(rng, LUGGAGE_COLORS), rng) # bolsinha em cima
	for x in [-16, 14]:
		draw_circle(Vector2(x, -2), 2.5, Color("222222"))
func _draw_chairs() -> void:
	# Fileira de cadeiras da sala de espera (pisa em cima).
	var seat := Color("3d6f9e")
	draw_rect(Rect2(-32, -14, 64, 4), seat)
	for i in 4:
		draw_rect(Rect2(-31 + i * 16, -24, 14, 10), seat.darkened(0.15)) # encosto
	draw_rect(Rect2(-32, -10, 64, 2), Color("8c979a"))
	for x in [-28, 26]:
		draw_rect(Rect2(x, -8, 2, 8), Color("8c979a"))


## Balde do zelador (amarelo, com espremedor e água).
func _draw_bucket() -> void:
	var yellow := Color("f1c40f")
	draw_rect(Rect2(-7, -12, 14, 12), yellow)
	draw_rect(Rect2(-6, -11, 12, 1), yellow.lightened(0.25))
	draw_rect(Rect2(-7, -4, 14, 1), yellow.darkened(0.2))
	draw_rect(Rect2(-8, -13, 16, 2), yellow.darkened(0.1)) # borda
	draw_rect(Rect2(-6, -13, 6, 1), Color(0.55, 0.8, 1.0, 0.9)) # água
	draw_rect(Rect2(1, -18, 6, 6), Color("7f8c8d")) # espremedor
	draw_rect(Rect2(2, -17, 4, 4), Color("95a5a6"))
	draw_rect(Rect2(-6, 0, 2, 1), Color("2b2b2b")) # rodinhas
	draw_rect(Rect2(4, 0, 2, 1), Color("2b2b2b"))
	# Alça
	draw_line(Vector2(-6, -13), Vector2(-3, -17), Color("5d6d7e"), 1.0)
	draw_line(Vector2(-3, -17), Vector2(1, -17), Color("5d6d7e"), 1.0)


## Placa de chão molhado (cavalete amarelo com o bonequinho escorregando; sem texto).
func _draw_wet_floor_sign() -> void:
	var yellow := Color("f1c40f")
	var dark := Color("1e2430")
	# Cavalete: duas pernas abertas
	draw_colored_polygon(PackedVector2Array([Vector2(-8, 0), Vector2(-3, -22), Vector2(3, -22), Vector2(8, 0), Vector2(5, 0), Vector2(1, -18), Vector2(-1, -18), Vector2(-5, 0)]), yellow.darkened(0.15))
	draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(-3, -21), Vector2(3, -21), Vector2(7, 0)]), yellow)
	draw_rect(Rect2(-3, -23, 6, 2), yellow.darkened(0.25)) # topo / alça
	# Triângulo de aviso
	draw_colored_polygon(PackedVector2Array([Vector2(0, -18), Vector2(-4, -12), Vector2(4, -12)]), dark)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -16.5), Vector2(-2.5, -13), Vector2(2.5, -13)]), yellow)
	draw_rect(Rect2(-0.5, -16, 1, 2), dark)
	# Bonequinho escorregando
	draw_rect(Rect2(-1, -9, 2, 2), dark) # cabeça
	draw_line(Vector2(0, -7), Vector2(1, -4), dark, 1.0) # corpo inclinado
	draw_line(Vector2(1, -4), Vector2(4, -3), dark, 1.0) # perna no ar
	draw_line(Vector2(1, -4), Vector2(-2, -2), dark, 1.0) # perna escorregando
	draw_line(Vector2(0, -6), Vector2(-3, -7), dark, 1.0) # braço
	draw_rect(Rect2(-4, -2, 8, 1), Color(0.55, 0.8, 1.0, 0.9)) # poça


## Cone laranja de trânsito.
func _draw_cone() -> void:
	var orange := Color("e67e22")
	draw_rect(Rect2(-7, -2, 14, 2), orange.darkened(0.3)) # base
	draw_colored_polygon(PackedVector2Array([Vector2(-5, -2), Vector2(-1, -16), Vector2(1, -16), Vector2(5, -2)]), orange)
	draw_colored_polygon(PackedVector2Array([Vector2(-3.6, -7), Vector2(-2.3, -11), Vector2(2.3, -11), Vector2(3.6, -7)]), Color("ecf0f1")) # faixa
	draw_line(Vector2(-1, -15), Vector2(-4, -3), orange.lightened(0.25), 1.0) # brilho
