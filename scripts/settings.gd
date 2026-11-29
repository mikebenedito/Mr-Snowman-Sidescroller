extends Node
## Configurações globais do jogo (autoload "Settings").
## Por enquanto só o idioma. O menu (Fase 5) vai permitir trocar e salvar.

## Idiomas disponíveis: "en" (principal) e "pt_BR".
const DEFAULT_LANGUAGE := "en"

var language: String = DEFAULT_LANGUAGE


func _ready() -> void:
	set_language(language)


func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)
