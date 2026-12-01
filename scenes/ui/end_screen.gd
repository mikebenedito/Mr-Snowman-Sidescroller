extends CanvasLayer
## Tela de fim de fase: "Fase completa / Continua...", tempo e mortes. Enter recomeça.
## (O menu de verdade vem na Fase 5.)

## Segundos antes de aceitar Enter (para o Enter que fechou a última fala não pular a tela).
const INPUT_DELAY := 1.0

var _shown_time: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


## Mostra a tela com o tempo da fase e o número de mortes.
func show_screen(time_seconds: float = 0.0, deaths: int = 0) -> void:
	$Root/Stats.text = "%s     %s" % [
		tr("STATS_TIME") % Hud.format_time(time_seconds),
		tr("STATS_DEATHS") % deaths]
	visible = true
	_shown_time = 0.0
	$Root.modulate.a = 0.0
	create_tween().tween_property($Root, "modulate:a", 1.0, 1.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_shown_time += delta
	if _shown_time >= INPUT_DELAY and Input.is_action_just_pressed("ui_accept"):
		get_tree().paused = false
		get_tree().reload_current_scene()
