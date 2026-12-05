class_name Hint
extends Label
## Dica na tela. `text` = chave de tradução (ex.: HINT_JUMP).
## {move}, {jump}, {crouch} e {dash} no texto viram as teclas do esquema de controles atual
## (e atualizam se o jogador trocar no menu de pausa).

## Só aparece quando o boneco chega a esta distância (px, na horizontal). 0 = sempre visível.
@export var appear_distance: float = 0.0
## Depois de aparecer, some (de vez) quando o boneco se afasta mais que isto (px). 0 = nunca some.
@export var disappear_distance: float = 0.0

## Distância vertical máxima para aparecer (não dispara com o boneco ainda nas plataformas de baixo).
const APPEAR_HEIGHT := 110.0
## Só some na vertical bem mais longe: senão um pulo perto do limite fazia aparecer e já sumir de vez.
const DISAPPEAR_HEIGHT := 300.0
const FADE_TIME := 0.3

var _waiting: bool = false ## Esperando o boneco chegar perto.
var _gone: bool = false ## Já sumiu (não volta mais).
var _fade: Tween
var _key: String ## Chave de tradução original.
var _shown_scheme: int = -1 ## Esquema de controles que o texto está mostrando.


func _ready() -> void:
	_key = text
	_refresh_text()
	if appear_distance > 0.0:
		_waiting = true
		visible = false


func _process(_delta: float) -> void:
	if _shown_scheme != GameSettings.control_scheme:
		_refresh_text()
	if _waiting and _player_is_near():
		_waiting = false
		appear()
	elif visible and not _gone and disappear_distance > 0.0 and _player_is_away():
		disappear()


## Mostra a dica aos poucos.
func appear() -> void:
	visible = true
	modulate.a = 0.0
	_fade_to(1.0)


## Some aos poucos e não volta mais.
func disappear() -> void:
	_gone = true
	_fade_to(0.0)
	_fade.tween_callback(hide)


func _fade_to(alpha: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", alpha, FADE_TIME)


func _player_is_near() -> bool:
	var distance: Vector2 = _player_distance()
	return distance.x <= appear_distance and distance.y <= APPEAR_HEIGHT


func _player_is_away() -> bool:
	var distance: Vector2 = _player_distance()
	return distance.x > disappear_distance or distance.y > DISAPPEAR_HEIGHT


## Distância (horizontal, vertical) do boneco ao centro da dica.
func _player_distance() -> Vector2:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return Vector2.INF
	return (player.global_position - get_global_rect().get_center()).abs()


func _refresh_text() -> void:
	_shown_scheme = GameSettings.control_scheme
	text = GameSettings.format_keys(tr(_key))
