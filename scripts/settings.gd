class_name GameSettings
extends Node
## Configurações globais do jogo (autoload "Settings").
## Idioma e esquema de controles (salvos em user://settings.cfg) e opções de teste.

## Idiomas disponíveis (código → nome no próprio idioma), na ordem do seletor do menu.
const LANGUAGES: Dictionary[String, String] = {"en": "English", "pt_BR": "Português", "es": "Español"}
const DEFAULT_LANGUAGE := "en"
const SAVE_PATH := "user://settings.cfg"

## Esquemas de controle (2026-12-05, pedido do usuário). Escolha no menu inicial e no de pausa.
## WASD_SHIFT = A/D andam, S abaixa, W ou Espaço pula, Shift dash (padrão).
## WASD_SPACE = A/D andam, S abaixa, W pula, Espaço dash.
## ARROWS     = setas para os lados andam, seta para cima pula, seta para baixo abaixa, Ctrl direito dash.
enum ControlScheme { WASD_SHIFT, WASD_SPACE, ARROWS }
const DEFAULT_CONTROL_SCHEME := ControlScheme.WASD_SHIFT
## Ações do Input Map que mudam com o esquema.
const GAME_ACTIONS := ["move_left", "move_right", "jump", "crouch", "dash"]
## Ctrl direito (precisa da posição da tecla; as outras valem dos dois lados do teclado).
const RIGHT_CTRL := [KEY_CTRL, KEY_LOCATION_RIGHT]

## Teclas de cada ação por esquema. Só aqui o código conhece teclas: o resto do jogo lê as ações.
## Cada tecla = keycode físico, ou [keycode, posição] (ex.: Ctrl direito).
const SCHEME_KEYS := {
	ControlScheme.WASD_SHIFT: {"move_left": [KEY_A], "move_right": [KEY_D], "jump": [KEY_W, KEY_SPACE], "crouch": [KEY_S], "dash": [KEY_SHIFT]},
	ControlScheme.WASD_SPACE: {"move_left": [KEY_A], "move_right": [KEY_D], "jump": [KEY_W], "crouch": [KEY_S], "dash": [KEY_SPACE]},
	ControlScheme.ARROWS: {"move_left": [KEY_LEFT], "move_right": [KEY_RIGHT], "jump": [KEY_UP], "crouch": [KEY_DOWN], "dash": [RIGHT_CTRL]},
}
## Nome do esquema (chave de tradução) para os menus.
const SCHEME_NAMES := {
	ControlScheme.WASD_SHIFT: "CONTROLS_WASD_SHIFT",
	ControlScheme.WASD_SPACE: "CONTROLS_WASD_SPACE",
	ControlScheme.ARROWS: "CONTROLS_ARROWS",
}
## Nome das teclas (chave de tradução) por esquema, para as dicas: {move}, {jump}, {crouch}, {dash}.
const SCHEME_KEY_NAMES := {
	ControlScheme.WASD_SHIFT: {"move": "KEY_NAME_AD", "jump": "KEY_NAME_W_SPACE", "crouch": "KEY_NAME_S", "dash": "KEY_NAME_SHIFT"},
	ControlScheme.WASD_SPACE: {"move": "KEY_NAME_AD", "jump": "KEY_NAME_W", "crouch": "KEY_NAME_S", "dash": "KEY_NAME_SPACE"},
	ControlScheme.ARROWS: {"move": "KEY_NAME_LEFT_RIGHT", "jump": "KEY_NAME_UP", "crouch": "KEY_NAME_DOWN", "dash": "KEY_NAME_RIGHT_CTRL"},
}

var language: String = DEFAULT_LANGUAGE

## Esquema atual ("static": GameSettings.control_scheme). Trocar com cycle_control_scheme().
static var control_scheme: ControlScheme = DEFAULT_CONTROL_SCHEME


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var saved: String = str(cfg.get_value("game", "language", DEFAULT_LANGUAGE))
		if LANGUAGES.has(saved):
			language = saved
		var scheme: int = int(cfg.get_value("controls", "scheme", DEFAULT_CONTROL_SCHEME))
		if scheme >= 0 and scheme < ControlScheme.size():
			control_scheme = scheme as ControlScheme
	set_language(language)
	apply_controls()


func set_language(code: String) -> void:
	language = code
	TranslationServer.set_locale(code)


## Troca para o idioma seguinte (1) ou anterior (-1) da lista e salva a escolha.
func cycle_language(step: int = 1) -> void:
	var codes: Array = LANGUAGES.keys()
	set_language(codes[posmod(codes.find(language) + step, codes.size())])
	_save_value("game", "language", language)


## Troca para o esquema de controles seguinte (1) ou anterior (-1), aplica e salva.
static func cycle_control_scheme(step: int = 1) -> void:
	control_scheme = posmod(control_scheme + step, ControlScheme.size()) as ControlScheme
	apply_controls()
	_save_value("controls", "scheme", control_scheme)


## Refaz as teclas das ações do jogo no Input Map conforme o esquema atual.
## Tira só as teclas (se um dia a ação tiver botão de controle, ele fica).
static func apply_controls() -> void:
	var keys: Dictionary = SCHEME_KEYS[control_scheme]
	for action: String in GAME_ACTIONS:
		if not InputMap.has_action(action):
			continue
		for ev in InputMap.action_get_events(action):
			if ev is InputEventKey:
				InputMap.action_erase_event(action, ev)
		for spec in keys[action]:
			var key := InputEventKey.new()
			if spec is Array:
				key.physical_keycode = spec[0]
				key.location = spec[1]
			else:
				key.physical_keycode = spec
			InputMap.action_add_event(action, key)


## Nome do esquema atual, já traduzido (para os menus).
static func control_scheme_name() -> String:
	return TranslationServer.translate(SCHEME_NAMES[control_scheme])


## Troca {move}, {jump}, {crouch} e {dash} pelos nomes (traduzidos) das teclas do esquema atual.
static func format_keys(text: String) -> String:
	var names := {}
	var keys: Dictionary = SCHEME_KEY_NAMES[control_scheme]
	for action: String in keys:
		names[action] = TranslationServer.translate(keys[action])
	return text.format(names)


static func _save_value(section: String, key: String, value: Variant) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH) # Mantém outras configurações que existirem no arquivo.
	cfg.set_value(section, key, value)
	cfg.save(SAVE_PATH)


## Falas e cenas (abertura, gatilhos de fala, final com o ônibus).
## Ficou desligado enquanto o usuário montava o mapa (2026-11-30); religado em 2026-12-01.
## Para desligar (testar o mapa sem falas): mudar para false. (Variáveis "static": acessar como GameSettings.cutscenes_enabled.)
static var cutscenes_enabled: bool = true

## Só para testes do mapa: desligado = o boneco não perde vida (não derrete, ações e golpes não gastam).
## Só muda aqui no código (a opção do menu de pausa foi removida). Cair em buraco continua matando.
static var melting_enabled: bool = true
