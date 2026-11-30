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


## Falas e cenas (abertura, gatilhos de fala, final com o ônibus).
## Desligado a pedido do usuário (2026-11-30) enquanto ele monta e testa o mapa.
## Para religar: mudar para true.
var cutscenes_enabled: bool = false
