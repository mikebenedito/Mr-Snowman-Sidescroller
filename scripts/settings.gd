class_name GameSettings
extends Node
## Configurações globais do jogo (autoload "Settings").
## Idioma (salvo em user://settings.cfg) e opções de teste. (As teclas ficam só no Input Map do projeto.)

## Idiomas disponíveis (código → nome no próprio idioma), na ordem do seletor do menu.
const LANGUAGES: Dictionary[String, String] = {"en": "English", "pt_BR": "Português", "es": "Español"}
const DEFAULT_LANGUAGE := "en"
const SAVE_PATH := "user://settings.cfg"

var language: String = DEFAULT_LANGUAGE


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var saved: String = str(cfg.get_value("game", "language", DEFAULT_LANGUAGE))
		if LANGUAGES.has(saved):
			language = saved
	set_language(language)


func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)


## Troca para o idioma seguinte (1) ou anterior (-1) da lista e salva a escolha.
func cycle_language(step: int = 1) -> void:
	var codes: Array = LANGUAGES.keys()
	set_language(codes[posmod(codes.find(language) + step, codes.size())])
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH) # Mantém outras configurações que existirem no arquivo.
	cfg.set_value("game", "language", language)
	cfg.save(SAVE_PATH)


## Falas e cenas (abertura, gatilhos de fala, final com o ônibus).
## Ficou desligado enquanto o usuário montava o mapa (2026-11-30); religado em 2026-12-01.
## Para desligar (testar o mapa sem falas): mudar para false. (Variáveis "static": acessar como GameSettings.cutscenes_enabled.)
static var cutscenes_enabled: bool = true

## Só para testes do mapa: desligado = o boneco não perde vida (não derrete, ações e golpes não gastam).
## Só muda aqui no código (a opção do menu de pausa foi removida). Cair em buraco continua matando.
static var melting_enabled: bool = true
