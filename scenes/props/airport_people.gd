@tool
class_name AirportPeople
extends Node2D
## Pessoas soltas do aeroporto (1, 2 ou 3), só cenário: não colidem com o boneco nem com ninguém.
## Paradas = conversando (viradas umas para as outras, mexem a cabeça de vez em quando).
## Andando = vão e voltam juntas entre a posição inicial e `walk_range` px para a direita.
## Visual sorteado pelo nome do nó (cada cópia sai diferente), igual à multidão.
## Origem = nos pés da primeira pessoa.

enum Mode { STANDING, WALKING }

## Quantas pessoas: 1 a 3. 0 = sorteio pelo nome (1, 2 ou 3).
@export_range(0, 3) var count: int = 0:
	set(value):
		count = value
		_roll()
@export var mode: Mode = Mode.STANDING:
	set(value):
		mode = value
		queue_redraw()
## Troca o sorteio (roupas, cabelo, acessórios) sem mudar o nome do nó.
@export var seed_value: int = 0:
	set(value):
		seed_value = value
		_roll()
@export var spacing: float = 11.0: ## Distância entre as pessoas do grupo (px).
	set(value):
		spacing = value
		queue_redraw()
@export var facing: int = 1: ## Andando: para que lado começam. Parada sozinha: para onde olha.
	set(value):
		facing = 1 if value >= 0 else -1
		queue_redraw()

@export_group("Andando")
@export var walk_range: float = 120.0 ## Até onde andam (px para a direita da posição inicial).
@export var walk_speed: float = 40.0
@export var turn_pause: float = 1.0 ## Segundos parados em cada ponta antes de voltar.
@export_group("")

var _looks: Array[Dictionary] = []
var _time: float = 0.0
var _offset: float = 0.0 ## Quanto já andaram a partir da posição inicial.
var _walk_dir: int = 1
var _pause: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		renamed.connect(_roll)
	_walk_dir = facing
	if _walk_dir < 0:
		_offset = walk_range # começa na ponta da direita, indo para a esquerda
	_roll()


func _roll() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(name)) + seed_value * 7919
	var n: int = count if count > 0 else rng.randi_range(1, 3)
	_looks.clear()
	for i in n:
		var look: Dictionary = AirportPerson.random_look(rng)
		if n == 1 and look.extra == AirportPerson.Extra.KID:
			look.extra = AirportPerson.Extra.NONE # criança sozinha no aeroporto fica estranho
			look.tall = rng.randf_range(0.0, 4.0)
		_looks.append(look)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if mode == Mode.WALKING and not Engine.is_editor_hint():
		_walk(delta)
	queue_redraw()


func _walk(delta: float) -> void:
	if _pause > 0.0:
		_pause -= delta
		return
	_offset += _walk_dir * walk_speed * delta
	if _offset >= walk_range or _offset <= 0.0:
		_offset = clampf(_offset, 0.0, walk_range)
		_walk_dir = -_walk_dir
		_pause = turn_pause


func _draw() -> void:
	var walking: bool = mode == Mode.WALKING and _pause <= 0.0 and not Engine.is_editor_hint()
	var base: float = 0.0 if Engine.is_editor_hint() else _offset # no editor, sempre na posição do nó
	for i in _looks.size():
		var look: Dictionary = _looks[i]
		var dir: int = _person_facing(i)
		var x: float = base + i * spacing
		var y: float = 0.0
		if not walking and _talking(i):
			y = -1.0 # mexe a cabeça/corpo enquanto fala
		AirportPerson.draw(self, Vector2(x, y), look, _time, 1.0 if walking else 0.0, dir)


## Parados em grupo, ficam virados uns para os outros; andando, todos para o mesmo lado.
func _person_facing(i: int) -> int:
	if mode == Mode.WALKING:
		return _walk_dir
	if _looks.size() == 1:
		return facing
	if _looks.size() == 2:
		return 1 if i == 0 else -1
	return [1, -1, -1][i] # o do meio e o da direita olham para o primeiro


## Quem está "falando" agora (troca a cada ~1,5 s, sorteado pelo tempo).
func _talking(i: int) -> bool:
	if _looks.size() < 2:
		return false
	var turn: int = int(_time / 1.5) % _looks.size()
	return turn == i and fmod(_time * 4.0, 1.0) < 0.5
