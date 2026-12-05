extends CanvasLayer
## Tela de fim de fase: pontuação (sorvetes, tempo, mortes), total e nota (regras em scripts/score.gd).
## As linhas contam uma de cada vez. Enter pula a contagem; depois, Enter vai para a próxima fase
## (lista em `Levels`) ou, na última, recomeça. Ao lado das mortes, quantas foram de cada motivo.

## Segundos antes de aceitar Enter (para o Enter que fechou a última fala não pular a tela).
const INPUT_DELAY := 1.0
const COUNT_TIME := 0.7 ## Duração da contagem de cada linha.

## Cor de cada nota.
const GRADE_COLORS: Dictionary[String, Color] = {
	"S": Color("ffd34d"), "A": Color("7dff9a"), "B": Color("7cd4ff"), "C": Color("e8e8e8"), "D": Color("ff8f7a"),
}

var _shown_time: float = 0.0
var _tween: Tween
var _next_scene: String = "" ## Próxima fase ("" = recomeça esta).

@onready var _root: Control = $Root
@onready var _grade: Label = $Root/Grade
@onready var _hint: Label = $Root/Hint


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


## Mostra a tela com a pontuação da fase.
func show_screen(time_seconds: float, deaths: int, ice_creams: int, ice_cream_total: int) -> void:
	var points: Array[int] = [
		Score.ice_cream_points(ice_creams), Score.time_points(time_seconds), Score.death_points(deaths)]
	var total: int = points[0] + points[1] + points[2]
	var letter: String = Score.grade(total)
	$Root/IceCreams.text = tr("SCORE_ICE_CREAMS") % [ice_creams, ice_cream_total]
	$Root/Time.text = tr("STATS_TIME") % Hud.format_time(time_seconds)
	$Root/Deaths.text = tr("STATS_DEATHS") % deaths
	$Root/Total.text = tr("SCORE_TOTAL")
	for label: Label in [$Root/IceCreamsPoints, $Root/TimePoints, $Root/DeathsPoints, $Root/TotalPoints]:
		label.text = ""
	_grade.text = letter
	_grade.add_theme_color_override("font_color", GRADE_COLORS[letter])
	_grade.modulate.a = 0.0
	_grade.scale = Vector2(3, 3)
	_next_scene = Levels.next_scene(get_tree().current_scene.scene_file_path) if get_tree().current_scene else ""
	_hint.text = "PRESS_ENTER_NEXT" if _next_scene != "" else "PRESS_ENTER_RESTART"
	$Root/DeathReasons.text = _death_reasons_text()
	_hint.visible = false
	visible = true
	_shown_time = 0.0
	_root.modulate.a = 0.0

	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 1.0, 1.0)
	_count($Root/IceCreamsPoints, points[0])
	_count($Root/TimePoints, points[1])
	_count($Root/DeathsPoints, points[2])
	_count($Root/TotalPoints, total)
	# A nota "bate" na tela.
	_tween.tween_property(_grade, "modulate:a", 1.0, 0.15)
	_tween.parallel().tween_property(_grade, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_hint.show)


func _count(label: Label, points: int) -> void:
	_tween.tween_method(func(value: int) -> void: label.text = str(value), 0, points, COUNT_TIME)
	_tween.tween_interval(0.15)


func _process(delta: float) -> void:
	if not visible:
		return
	_shown_time += delta
	if _shown_time < INPUT_DELAY or not Input.is_action_just_pressed("ui_accept"):
		return
	if _tween.is_running():
		_tween.custom_step(100.0) # Pula a contagem.
	else:
		get_tree().paused = false
		if _next_scene != "":
			get_tree().change_scene_to_file(_next_scene)
		else:
			get_tree().reload_current_scene()


## "Buraco: 3", uma linha por motivo (mais mortes primeiro). Vazio se não morreu.
func _death_reasons_text() -> String:
	var hud := get_tree().get_first_node_in_group("hud") as Hud
	if hud == null or hud.death_reasons.is_empty():
		return ""
	var reasons: Array = hud.death_reasons.keys()
	reasons.sort_custom(func(a: String, b: String) -> bool: return hud.death_reasons[a] > hud.death_reasons[b])
	var lines: PackedStringArray = []
	for reason: String in reasons:
		lines.append("%s: %d" % [tr("DEATH_SHORT_" + reason), hud.death_reasons[reason]])
	return "\n".join(lines)
