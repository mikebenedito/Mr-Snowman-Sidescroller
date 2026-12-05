extends CanvasLayer
## Tela de morte (autoload "DeathScreen"). O Player chama `await DeathScreen.play(motivo)` antes de
## renascer: o jogo para, aparece o motivo (texto DEATH_<motivo>, ex.: DEATH_HOLE) por `SHOW_TIME`
## segundos e some sozinha; aí o boneco renasce no checkpoint. Não aparece ao voltar com R / menu.

const SHOW_TIME: float = 1.3 ## Segundos com a mensagem na tela (jogo parado).
const FADE_IN: float = 0.2
const FADE_OUT: float = 0.3

var _root: Control
var _label: Label
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 65 # abaixo do menu de pausa (70), acima do HUD
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.12, 0.02, 0.04, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	_label = Label.new()
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_label.position = Vector2(20, 110)
	_label.size = Vector2(440, 50)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", Color("ffd0c4"))
	_label.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.05))
	_label.add_theme_constant_override("outline_size", 6)
	_root.add_child(_label)
	_root.visible = false


## Mostra o motivo, espera e solta o jogo. Volta (await) logo antes de sumir, para o boneco
## renascer enquanto a tela some.
func play(reason: String) -> void:
	_label.text = tr("DEATH_" + reason)
	_root.visible = true
	_root.modulate.a = 0.0
	get_tree().paused = true
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 1.0, FADE_IN)
	_tween.tween_interval(SHOW_TIME)
	await _tween.finished
	get_tree().paused = false
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(_root.hide)


func is_showing() -> bool:
	return _root.visible and get_tree().paused
