extends Control
## Menu inicial (cena que abre com o jogo): Jogar, idioma, controles e Sair.
## Escolhe com W/S (ações menu_up/menu_down) ou setas + Enter, ou com o mouse.
## Idioma e controles: Enter/clique passa para o próximo; A/D ou setas para os lados trocam nos dois sentidos.
## Embaixo, uma linha mostra as teclas do esquema de controles escolhido.

const GAME_SCENE := "res://scenes/main.tscn"
const COLOR_NORMAL := Color("c9d6e3")
const COLOR_SELECTED := Color("ffd34d")

## Chave de tradução de cada botão (o texto do selecionado vira "> Texto <").
var _keys: Dictionary[Button, String] = {}

@onready var _play: Button = $Buttons/Play
@onready var _language: Button = $Buttons/Language
@onready var _controls: Button = $Buttons/Controls
@onready var _quit: Button = $Buttons/Quit
@onready var _controls_help: Label = $ControlsHelp


func _ready() -> void:
	for button: Button in [_play, _language, _controls, _quit]:
		_keys[button] = button.text
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(state, COLOR_NORMAL)
		button.add_theme_color_override("font_focus_color", COLOR_SELECTED)
		button.focus_entered.connect(_update_texts)
		button.mouse_entered.connect(button.grab_focus)
	_play.pressed.connect(_on_play_pressed)
	_language.pressed.connect(_change_language.bind(1))
	_language.gui_input.connect(_on_cycle_input.bind(_language, _change_language))
	_controls.pressed.connect(_change_controls.bind(1))
	_controls.gui_input.connect(_on_cycle_input.bind(_controls, _change_controls))
	_quit.pressed.connect(_on_quit_pressed)
	_play.grab_focus()
	_update_texts()


func _unhandled_input(event: InputEvent) -> void:
	# Setas e Enter já funcionam pelo foco dos botões; aqui só W/S.
	if event.is_action_pressed("menu_up"):
		_move_focus(-1)
	elif event.is_action_pressed("menu_down"):
		_move_focus(1)
	else:
		return
	get_viewport().set_input_as_handled()


func _move_focus(step: int) -> void:
	var buttons: Array = _keys.keys()
	var current: int = buttons.find(get_viewport().gui_get_focus_owner())
	buttons[posmod(current + step, buttons.size())].grab_focus()


## Setas/A/D para os lados num botão de escolha (idioma, controles) trocam nos dois sentidos.
func _on_cycle_input(event: InputEvent, button: Button, change: Callable) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		change.call(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		change.call(1)
	else:
		return
	button.accept_event()


func _change_controls(step: int) -> void:
	GameSettings.cycle_control_scheme(step)
	_update_texts()


func _change_language(step: int) -> void:
	Settings.cycle_language(step)
	_update_texts()


func _update_texts() -> void:
	for button: Button in _keys:
		var selected: bool = button.has_focus()
		var text: String = tr(_keys[button])
		if button == _language:
			text = text % GameSettings.LANGUAGES[Settings.language]
		elif button == _controls:
			text = text % GameSettings.control_scheme_name()
		button.text = ("> %s <" % text) if selected else text
		# O mouse por cima não pode apagar a cor do selecionado.
		button.add_theme_color_override("font_hover_color", COLOR_SELECTED if selected else COLOR_NORMAL)
	_controls_help.text = GameSettings.format_keys(tr("CONTROLS_HELP"))


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
