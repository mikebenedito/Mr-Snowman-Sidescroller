extends CanvasLayer
## Menu de pausa (autoload "PauseMenu"). Abre com ESC (ação "pause").
## Opções: continuar, esquema de controles (Espaço/Shift ou W/Espaço, salvo entre sessões),
## ligar/desligar o derretimento (teste do mapa), voltar ao último checkpoint, recomeçar a fase do início.
## Escolhe com W/S (ações menu_up/menu_down) ou setas + Enter, ou com o mouse.
## Não abre durante falas, cenas (cutscenes) ou a tela de fim — nesses momentos o jogo já está parado.

const OPTIONS := ["PAUSE_RESUME", "PAUSE_CONTROLS", "PAUSE_MELT", "PAUSE_CHECKPOINT", "PAUSE_RESTART"]
const COLOR_NORMAL := Color("c9d6e3")
const COLOR_SELECTED := Color("ffd34d")

var _selected: int = 0
var _labels: Array[Label] = []
var _root: Control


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
	title.position = Vector2(0, 60)
	_root.add_child(title)

	for i in OPTIONS.size():
		var label := _make_label(_option_key(i), 11, COLOR_NORMAL)
		label.position = Vector2(0, 104 + i * 22)
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.mouse_entered.connect(_select.bind(i))
		label.gui_input.connect(_on_label_input.bind(i))
		_root.add_child(label)
		_labels.append(label)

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
		_labels[i].text = ("> %s <" % tr(_option_key(i))) if on else _option_key(i)


func _on_label_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select(index)
		_confirm()


func _confirm() -> void:
	match OPTIONS[_selected]:
		"PAUSE_RESUME":
			_close()
		"PAUSE_CONTROLS":
			# Troca o esquema na hora e salva. O menu continua aberto.
			GameSettings.cycle_control_scheme()
			_select(_selected)
		"PAUSE_MELT":
			# Só para testes do mapa. O menu continua aberto.
			GameSettings.melting_enabled = not GameSettings.melting_enabled
			_select(_selected)
		"PAUSE_CHECKPOINT":
			_close()
			var player := _player()
			if player:
				# Igual a morrer: volta ao checkpoint, sorvetes/cachorros/obstáculos voltam como estavam.
				player.die()
		"PAUSE_RESTART":
			_close()
			get_tree().reload_current_scene()


## Texto da opção (a do derretimento mostra se está ligado; a de controles, as teclas atuais).
func _option_key(i: int) -> String:
	match OPTIONS[i]:
		"PAUSE_MELT":
			return "PAUSE_MELT_ON" if GameSettings.melting_enabled else "PAUSE_MELT_OFF"
		"PAUSE_CONTROLS":
			return tr("PAUSE_CONTROLS").format({
				"jump": GameSettings.key_name("jump"), "dash": GameSettings.key_name("dash")})
	return OPTIONS[i]
