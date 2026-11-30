extends CanvasLayer
## Caixa de diálogo (autoload "Dialogue").
## Uso: `await Dialogue.play("intro")`. As conversas ficam em scripts/dialogue_data.gd.
## - pause_game = true: pausa o jogo, o texto vai aparecendo e Enter avança.
## - pause_game = false: não pausa; cada fala passa sozinha depois de um tempo.

signal finished

@export var chars_per_second: float = 45.0
@export var auto_advance_time: float = 2.0 ## Segundos que cada fala fica na tela quando não pausa.

var is_playing: bool = false

var _lines: Array = []
var _index: int = 0
var _pause_game: bool = true
var _typed: float = 0.0
var _auto_timer: float = 0.0
var _time: float = 0.0

@onready var panel: Panel = $Panel
@onready var portrait: Control = $Panel/Portrait
@onready var name_label: Label = $Panel/Name
@onready var text_label: Label = $Panel/Text
@onready var arrow: Label = $Panel/Arrow


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false


## Mostra uma conversa. Dá para esperar o fim com `await`.
func play(dialogue_id: String, pause_game: bool = true) -> void:
	if not GameSettings.cutscenes_enabled:
		return # Falas desligadas (GameSettings.cutscenes_enabled).
	if not DialogueData.LINES.has(dialogue_id):
		push_warning("Dialogue: conversa '%s' não existe em dialogue_data.gd" % dialogue_id)
		return
	if is_playing:
		_finish()
	_lines = DialogueData.LINES[dialogue_id]
	_index = 0
	_pause_game = pause_game
	is_playing = true
	if pause_game:
		get_tree().paused = true
	panel.visible = true
	_show_line()
	await finished


func _show_line() -> void:
	var line: Array = _lines[_index]
	var speaker: String = line[0]
	name_label.text = tr("SPEAKER_" + speaker)
	text_label.text = tr(line[1])
	text_label.visible_characters = 0
	portrait.set("speaker", speaker)
	_typed = 0.0
	_auto_timer = auto_advance_time


func _process(delta: float) -> void:
	if not is_playing:
		return
	_time += delta
	var total: int = text_label.get_total_character_count()
	var typing: bool = text_label.visible_characters < total
	if typing:
		_typed += chars_per_second * delta
		text_label.visible_characters = mini(int(_typed), total)

	arrow.visible = _pause_game and not typing and fmod(_time, 0.8) < 0.5

	if _pause_game:
		if Input.is_action_just_pressed("ui_accept"):
			if typing:
				text_label.visible_characters = total # Mostra a fala inteira de uma vez.
			else:
				_next()
	elif not typing:
		_auto_timer -= delta
		if _auto_timer <= 0.0:
			_next()


func _next() -> void:
	_index += 1
	if _index >= _lines.size():
		_finish()
	else:
		_show_line()


func _finish() -> void:
	panel.visible = false
	is_playing = false
	if _pause_game:
		get_tree().paused = false
	finished.emit()
