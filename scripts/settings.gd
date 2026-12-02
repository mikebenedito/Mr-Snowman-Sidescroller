class_name GameSettings
extends Node
## Configurações globais do jogo (autoload "Settings").
## Idioma e esquema de controles. O esquema de controles é salvo em user://settings.cfg.

## Idiomas disponíveis: "en" (principal) e "pt_BR".
const DEFAULT_LANGUAGE := "en"

## Esquemas de controle (escolhidos no menu de pausa):
## SPACE_JUMP = Espaço pula, Shift dá o dash (padrão desde 2026-12-02, testadores acharam W estranho).
## W_JUMP = W pula, Espaço dá o dash (o esquema original).
## Em todos: A/D andam, S abaixa/slide.
enum ControlScheme { SPACE_JUMP, W_JUMP }
const DEFAULT_CONTROL_SCHEME := ControlScheme.SPACE_JUMP
const SAVE_PATH := "user://settings.cfg"

## Teclas de cada esquema, por ação do Input Map. Só aqui o código conhece teclas: o resto do
## jogo continua lendo as ações ("jump", "dash"). Ao trocar o esquema, o Input Map é refeito.
const SCHEME_KEYS := {
	ControlScheme.SPACE_JUMP: {"jump": KEY_SPACE, "dash": KEY_SHIFT},
	ControlScheme.W_JUMP: {"jump": KEY_W, "dash": KEY_SPACE},
}
## Chave de tradução com o nome de cada tecla (para dicas na tela e o menu).
const KEY_NAMES := {KEY_SPACE: "KEY_NAME_SPACE", KEY_SHIFT: "KEY_NAME_SHIFT", KEY_W: "KEY_NAME_W"}

var language: String = DEFAULT_LANGUAGE

## Esquema de controles atual. Trocar com set_control_scheme() (aplica e salva).
static var control_scheme: ControlScheme = DEFAULT_CONTROL_SCHEME


func _ready() -> void:
	set_language(language)
	_load()
	apply_controls()


func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)


static func set_control_scheme(scheme: ControlScheme) -> void:
	control_scheme = scheme
	apply_controls()
	_save()


## Troca para o próximo esquema (usado pelo menu de pausa).
static func cycle_control_scheme() -> void:
	set_control_scheme((control_scheme + 1) % ControlScheme.size() as ControlScheme)


## Refaz as teclas das ações "jump" e "dash" no Input Map conforme o esquema atual.
static func apply_controls() -> void:
	var keys: Dictionary = SCHEME_KEYS[control_scheme]
	for action: String in keys:
		if not InputMap.has_action(action):
			continue
		# Tira só as teclas (se um dia tiver botão de controle na ação, ele fica).
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey:
				InputMap.action_erase_event(action, ev)
		var key := InputEventKey.new()
		key.physical_keycode = keys[action]
		InputMap.action_add_event(action, key)


## Nome (já traduzido) da tecla de uma ação no esquema atual. Ex.: key_name("jump") → "SPACE".
static func key_name(action: String) -> String:
	var keys: Dictionary = SCHEME_KEYS[control_scheme]
	if not keys.has(action):
		return ""
	return TranslationServer.translate(KEY_NAMES[keys[action]])


static func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	var saved: int = cfg.get_value("controls", "scheme", DEFAULT_CONTROL_SCHEME)
	if saved >= 0 and saved < ControlScheme.size():
		control_scheme = saved as ControlScheme


static func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH) # Mantém outras configurações que existirem no arquivo.
	cfg.set_value("controls", "scheme", control_scheme)
	cfg.save(SAVE_PATH)


## Falas e cenas (abertura, gatilhos de fala, final com o ônibus).
## Ficou desligado enquanto o usuário montava o mapa (2026-11-30); religado em 2026-12-01.
## Para desligar (testar o mapa sem falas): mudar para false. (Variáveis "static": acessar como GameSettings.cutscenes_enabled.)
static var cutscenes_enabled: bool = true

## Só para testes do mapa: desligado = o boneco não perde vida (não derrete, ações e golpes não gastam).
## Troca pelo menu de pausa (ESC). Cair em buraco continua matando.
static var melting_enabled: bool = true
