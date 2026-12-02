class_name Hint
extends Label
## Dica na tela. `text` = chave de tradução (ex.: HINT_JUMP).
## Chaves com {jump} / {dash} mostram a tecla do esquema de controles atual
## (e atualizam se o jogador trocar o esquema no menu de pausa).

var _key: String
var _shown_scheme: int = -1


func _ready() -> void:
	_key = text
	_refresh()


func _process(_delta: float) -> void:
	if _shown_scheme != GameSettings.control_scheme:
		_refresh()


func _refresh() -> void:
	_shown_scheme = GameSettings.control_scheme
	text = tr(_key).format({"jump": GameSettings.key_name("jump"), "dash": GameSettings.key_name("dash")})
