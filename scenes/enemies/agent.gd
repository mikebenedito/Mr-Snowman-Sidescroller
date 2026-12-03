class_name Agent
extends Dog
## Agente da CIA que persegue o Mr Snowman (fase 2). Funciona igual ao cachorro
## (espera, persegue, para no `stop_marker`, volta ao início quando o boneco morre),
## só muda o desenho e o grito ("PARADO!" em vez do latido).

@export_enum("Jones", "Brown") var who: int = 0


func _ready() -> void:
	super()
	visual.set("kind", Npc.Kind.AGENT_BROWN if who == 1 else Npc.Kind.AGENT_JONES)
	bark_label.text = "AGENT_SHOUT"


## Para na hora, olhando para o boneco (usado nas cenas).
func stand_still() -> void:
	state = State.STOPPED
	velocity = Vector2.ZERO
	visible = true
	bark_label.visible = false
