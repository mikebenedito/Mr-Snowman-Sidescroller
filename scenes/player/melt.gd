class_name Melt
extends Node
## Vida do Mr Snowman (= quanto falta para derreter).
## Derrete sempre um pouco e toda ação gasta um pouquinho a mais.
## Nó filho do Player.

signal health_changed(current: float, maximum: float)
signal melted

@export var max_health: float = 100.0
@export var idle_drain: float = 1.667 ## % por segundo, sempre (100 / 60 = derrete em 60 s parado).
@export var move_drain: float = 0.5   ## % por segundo a mais enquanto anda ou desliza.
@export var jump_cost: float = 1.0    ## % gasto em cada pulo.
@export var dash_cost: float = 10.0   ## % gasto em cada dash.
@export var slide_cost: float = 10.0  ## % gasto em cada slide.

var health: float = 0.0
var is_melted: bool = false
## true durante cenas: não derrete com o tempo.
var frozen: bool = false

@onready var player: Player = owner as Player


func _ready() -> void:
	health = max_health


func _physics_process(delta: float) -> void:
	if is_melted or frozen:
		return
	var drain: float = idle_drain
	if absf(player.velocity.x) > 10.0:
		drain += move_drain
	_change(-drain * delta)


## Gasta vida (pulo, dash, mordida, calor...).
func spend(amount: float) -> void:
	_change(-amount)


## Recupera vida (sorvete).
func heal(amount: float) -> void:
	_change(amount)


## Volta para a vida cheia (ao renascer no checkpoint).
func reset() -> void:
	is_melted = false
	health = max_health
	health_changed.emit(health, max_health)


## Vida de 0.0 (derretido) a 1.0 (cheio).
func ratio() -> float:
	return health / max_health


func _change(amount: float) -> void:
	if is_melted:
		return
	if amount < 0.0 and not GameSettings.melting_enabled:
		return # Teste do mapa: derretimento desligado no menu de pausa.
	health = clampf(health + amount, 0.0, max_health)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_melted = true
		melted.emit()
