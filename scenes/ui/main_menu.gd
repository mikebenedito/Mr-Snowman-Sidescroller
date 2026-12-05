extends Control
## Menu inicial (cena que abre com o jogo): Jogar, seletor de fases, idioma, controles e Sair.
## Escolhe com W/S (ações menu_up/menu_down) ou setas + Enter, ou com o mouse.
## Idioma e controles: Enter/clique passa para o próximo; A/D ou setas para os lados trocam nos dois sentidos.
## Embaixo, uma linha mostra as teclas do esquema de controles escolhido.
## Seletor de fases: outra "página" com uma linha por fase (lista em `Levels`) e Voltar (ou ESC).

const COLOR_NORMAL := Color("c9d6e3")
const COLOR_SELECTED := Color("ffd34d")

## Chave de tradução de cada botão (o texto do selecionado vira "> Texto <").
var _keys: Dictionary[Button, String] = {}
## Botões da página que está na tela (W/S andam só entre eles).
var _page: Array[Button] = []
var _main_buttons: Array[Button] = []
var _level_buttons: Array[Button] = []
var _level_box: VBoxContainer

@onready var _buttons: VBoxContainer = $Buttons
@onready var _play: Button = $Buttons/Play
@onready var _level_select: Button = $Buttons/LevelSelect
@onready var _language: Button = $Buttons/Language
@onready var _controls: Button = $Buttons/Controls
@onready var _quit: Button = $Buttons/Quit
@onready var _controls_help: Label = $ControlsHelp


func _ready() -> void:
	_main_buttons = [_play, _level_select, _language, _controls, _quit]
	for button in _main_buttons:
		_setup_button(button)
	_play.pressed.connect(_open_level.bind(0))
	_level_select.pressed.connect(_show_levels.bind(true))
	_language.pressed.connect(_change_language.bind(1))
	_language.gui_input.connect(_on_cycle_input.bind(_language, _change_language))
	_controls.pressed.connect(_change_controls.bind(1))
	_controls.gui_input.connect(_on_cycle_input.bind(_controls, _change_controls))
	_quit.pressed.connect(_on_quit_pressed)
	_build_level_page()
	_show_levels(false)


func _setup_button(button: Button) -> void:
	_keys[button] = button.text
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, COLOR_NORMAL)
	button.add_theme_color_override("font_focus_color", COLOR_SELECTED)
	button.focus_entered.connect(_update_texts)
	button.mouse_entered.connect(button.grab_focus)


## Página do seletor de fases: mesma posição e estilo dos botões principais.
func _build_level_page() -> void:
	_level_box = _buttons.duplicate(0) as VBoxContainer
	for child in _level_box.get_children():
		_level_box.remove_child(child)
		child.free()
	_level_box.name = "LevelButtons"
	_level_box.visible = false
	add_child(_level_box)
	var title := Label.new()
	title.text = "MENU_LEVEL_SELECT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 10)
	title.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	title.add_theme_color_override("font_outline_color", Color(0.07, 0.1, 0.17))
	title.add_theme_constant_override("outline_size", 4)
	_level_box.add_child(title)
	for i in Levels.LIST.size():
		var button := _play.duplicate(0) as Button
		button.text = Levels.LIST[i].title
		_level_box.add_child(button)
		_setup_button(button)
		button.pressed.connect(_open_level.bind(i))
		_level_buttons.append(button)
	var back := _play.duplicate(0) as Button
	back.text = "MENU_BACK"
	_level_box.add_child(back)
	_setup_button(back)
	back.pressed.connect(_show_levels.bind(false))
	_level_buttons.append(back)


## Troca entre a página principal (false) e a do seletor de fases (true).
func _show_levels(on: bool) -> void:
	var was_on: bool = _level_box.visible
	_buttons.visible = not on
	_level_box.visible = on
	_controls_help.visible = not on
	_page = _level_buttons if on else _main_buttons
	if on:
		_level_buttons[0].grab_focus()
	else:
		(_level_select if was_on else _play).grab_focus()
	_update_texts()


func _unhandled_input(event: InputEvent) -> void:
	# Setas e Enter já funcionam pelo foco dos botões; aqui só W/S e ESC (voltar do seletor).
	if event.is_action_pressed("menu_up"):
		_move_focus(-1)
	elif event.is_action_pressed("menu_down"):
		_move_focus(1)
	elif _level_box.visible and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		_show_levels(false)
	else:
		return
	get_viewport().set_input_as_handled()


func _move_focus(step: int) -> void:
	var current: int = _page.find(get_viewport().gui_get_focus_owner())
	_page[posmod(current + step, _page.size())].grab_focus()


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


func _open_level(index: int) -> void:
	get_tree().change_scene_to_file(Levels.LIST[index].scene)


func _on_quit_pressed() -> void:
	get_tree().quit()
