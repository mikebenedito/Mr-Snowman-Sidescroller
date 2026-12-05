extends CanvasLayer
## Menu de pausa (autoload "PauseMenu"). Abre com ESC (ação "pause").
## Opções: continuar, voltar ao último checkpoint, recomeçar a fase do início, esquema de controles, menu principal
## (Enter/clique = próximo; A/D ou setas para os lados = anterior/próximo; embaixo mostra as teclas).
## Escolhe com W/S (ações menu_up/menu_down) ou setas + Enter, ou com o mouse.
## Tecla R (ação "last_checkpoint"), jogando: volta ao último checkpoint na hora (igual à opção do menu).
## Não abre durante falas, cenas (cutscenes) ou a tela de fim — nesses momentos o jogo já está parado.

const OPTIONS := ["PAUSE_RESUME", "PAUSE_CHECKPOINT", "PAUSE_RESTART", "MENU_CONTROLS", "PAUSE_MAIN_MENU"]
const COLOR_NORMAL := Color("c9d6e3")
const COLOR_SELECTED := Color("ffd34d")

var _selected: int = 0
var _labels: Array[Label] = []
var _root: Control
var _controls_help: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 70
	_build()
	_root.visible = false


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.05, 0.1, 0.7)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)

	var title := _make_label("PAUSE_TITLE", 20, Color.WHITE)
	title.position = Vector2(0, 56)
	_root.add_child(title)

	for i in OPTIONS.size():
		var label := _make_label(OPTIONS[i], 11, COLOR_NORMAL)
		label.position = Vector2(0, 92 + i * 19)
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.mouse_entered.connect(_select.bind(i))
		label.gui_input.connect(_on_label_input.bind(i))
		_root.add_child(label)
		_labels.append(label)

	_controls_help = _make_label("", 8, Color(1, 1, 1, 0.7))
	_controls_help.position = Vector2(10, 194)
	_controls_help.size = Vector2(460, 24)
	_controls_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_controls_help.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_controls_help.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_root.add_child(_controls_help)

	var help := _make_label("PAUSE_HELP", 8, Color(1, 1, 1, 0.5))
	help.position = Vector2(0, 222)
	_root.add_child(help)


func _make_label(key: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = key
	label.size = Vector2(480, size + 8)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.07, 0.1, 0.17))
	label.add_theme_constant_override("outline_size", 4)
	return label


func is_open() -> bool:
	return _root.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("last_checkpoint") and not is_open() and _can_open():
		_player().die("CHECKPOINT")
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		if is_open():
			_close()
		elif _can_open():
			_open()
		get_viewport().set_input_as_handled()
		return
	if not is_open():
		return
	if event.is_action_pressed("ui_up") or event.is_action_pressed("menu_up"):
		_select((_selected - 1 + OPTIONS.size()) % OPTIONS.size())
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("menu_down"):
		_select((_selected + 1) % OPTIONS.size())
	elif OPTIONS[_selected] == "MENU_CONTROLS" and (event.is_action_pressed("ui_left") or event.is_action_pressed("move_left")):
		_change_controls(-1)
	elif OPTIONS[_selected] == "MENU_CONTROLS" and (event.is_action_pressed("ui_right") or event.is_action_pressed("move_right")):
		_change_controls(1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	else:
		return
	get_viewport().set_input_as_handled()


## Só abre durante o jogo normal (não em falas, cenas ou na tela de fim).
func _can_open() -> bool:
	if get_tree().paused:
		return false
	var player := _player()
	return player != null and player.controls_enabled


func _player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


func _open() -> void:
	_select(0)
	_root.visible = true
	get_tree().paused = true


func _close() -> void:
	_root.visible = false
	get_tree().paused = false


func _select(index: int) -> void:
	_selected = index
	for i in _labels.size():
		var on: bool = i == _selected
		_labels[i].add_theme_color_override("font_color", COLOR_SELECTED if on else COLOR_NORMAL)
		var text: String = tr(OPTIONS[i])
		if OPTIONS[i] == "MENU_CONTROLS":
			text = text % GameSettings.control_scheme_name()
		_labels[i].text = ("> %s <" % text) if on else text
	_controls_help.text = GameSettings.format_keys(tr("CONTROLS_HELP"))


func _on_label_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select(index)
		_confirm()


func _confirm() -> void:
	match OPTIONS[_selected]:
		"PAUSE_RESUME":
			_close()
		"PAUSE_CHECKPOINT":
			_close()
			var player := _player()
			if player:
				# Igual a morrer: volta ao checkpoint, sorvetes/cachorros/obstáculos voltam como estavam.
				player.die("CHECKPOINT")
		"PAUSE_RESTART":
			_close()
			get_tree().reload_current_scene()
		"PAUSE_MAIN_MENU":
			_close()
			get_tree().change_scene_to_file(Levels.MAIN_MENU)
		"MENU_CONTROLS":
			_change_controls(1)


func _change_controls(step: int) -> void:
	GameSettings.cycle_control_scheme(step)
	_select(_selected)
