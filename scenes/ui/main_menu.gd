extends Control
## Menu inicial (cena que abre com o jogo): Jogar e Sair.
## Escolhe com W/S (ações menu_up/menu_down) ou setas + Enter, ou com o mouse.

const GAME_SCENE := "res://scenes/main.tscn"
const COLOR_NORMAL := Color("c9d6e3")
const COLOR_SELECTED := Color("ffd34d")

## Chave de tradução de cada botão (o texto do selecionado vira "> Texto <").
var _keys: Dictionary[Button, String] = {}

@onready var _play: Button = $Buttons/Play
@onready var _quit: Button = $Buttons/Quit


func _ready() -> void:
	for button: Button in [_play, _quit]:
		_keys[button] = button.text
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(state, COLOR_NORMAL)
		button.add_theme_color_override("font_focus_color", COLOR_SELECTED)
		button.focus_entered.connect(_update_texts)
		button.mouse_entered.connect(button.grab_focus)
	_play.pressed.connect(_on_play_pressed)
	_quit.pressed.connect(_on_quit_pressed)
	_play.grab_focus()
	_update_texts()


func _unhandled_input(event: InputEvent) -> void:
	# Setas e Enter já funcionam pelo foco dos botões; aqui só W/S.
	if event.is_action_pressed("menu_up") or event.is_action_pressed("menu_down"):
		(_quit if _play.has_focus() else _play).grab_focus()
		get_viewport().set_input_as_handled()


func _update_texts() -> void:
	for button: Button in _keys:
		var selected: bool = button.has_focus()
		button.text = ("> %s <" % tr(_keys[button])) if selected else _keys[button]
		# O mouse por cima não pode apagar a cor do selecionado.
		button.add_theme_color_override("font_hover_color", COLOR_SELECTED if selected else COLOR_NORMAL)


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
