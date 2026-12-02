class_name GameSettings
extends Node
## Configurações globais do jogo (autoload "Settings").
## Idioma e opções de teste. (As teclas ficam só no Input Map do projeto.)

## Idiomas disponíveis: "en" (principal) e "pt_BR".
const DEFAULT_LANGUAGE := "en"

var language: String = DEFAULT_LANGUAGE


func _ready() -> void:
	set_language(language)


func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)


## Falas e cenas (abertura, gatilhos de fala, final com o ônibus).
## Ficou desligado enquanto o usuário montava o mapa (2026-11-30); religado em 2026-12-01.
## Para desligar (testar o mapa sem falas): mudar para false. (Variáveis "static": acessar como GameSettings.cutscenes_enabled.)
static var cutscenes_enabled: bool = true

## Só para testes do mapa: desligado = o boneco não perde vida (não derrete, ações e golpes não gastam).
## Só muda aqui no código (a opção do menu de pausa foi removida). Cair em buraco continua matando.
static var melting_enabled: bool = true
