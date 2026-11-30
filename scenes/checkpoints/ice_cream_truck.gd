@tool
class_name IceCreamTruck
extends Area2D
## Checkpoint: caminhão de sorvete. Ao passar por ele pela primeira vez:
## salva o checkpoint, enche a vida e dá a carga de dash.
## Desenho provisório até a Fase 6. Origem (0, 0) = no chão, no meio.

@export var active: bool = false:
	set(value):
		active = value
		queue_redraw()

## Para que lado o caminhão está virado (a cabine fica na frente). -1 = esquerda.
@export_enum("Direita:1", "Esquerda:-1") var facing: int = 1:
	set(value):
		facing = value
		queue_redraw()

var _time: float = 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	if active:
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null or active:
		return
	active = true
	player.set_checkpoint(global_position)
	player.melt.reset()
	player.refill_dash()
	_show_text("CHECKPOINT")


func _show_text(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-28, -70)
	add_child(label)
	var tween: Tween = label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", -90.0, 1.2)
	tween.tween_property(label, "modulate:a", 0.0, 1.2).set_delay(0.4)
	tween.chain().tween_callback(label.queue_free)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1.0))
	var white := Color("f4f4f4")
	var pink := Color("ff8fb1")
	var dark := Color("2c3e50")
	# Baú
	draw_rect(Rect2(-36, -40, 56, 32), white)
	draw_rect(Rect2(-36, -20, 56, 3), pink)
	# Janela de atendimento com toldo listrado
	draw_rect(Rect2(-26, -33, 30, 11), dark)
	for i in 9:
		draw_rect(Rect2(-28 + i * 4, -37, 4, 3), pink if i % 2 == 0 else white)
	# Cabine
	draw_rect(Rect2(20, -30, 16, 22), white)
	draw_rect(Rect2(24, -28, 10, 8), Color("a9d6ef"))
	# Para-choque e rodas
	draw_rect(Rect2(-38, -10, 76, 3), Color("9aa3a8"))
	for x in [-22, 24]:
		draw_circle(Vector2(x, -6), 6.0, Color("222222"))
		draw_circle(Vector2(x, -6), 2.0, Color("9aa3a8"))
	# Casquinha gigante no teto
	draw_colored_polygon(PackedVector2Array([Vector2(-15, -47), Vector2(-5, -47), Vector2(-10, -40)]), Color("d9a35b"))
	draw_circle(Vector2(-10, -50), 6.0, pink)
	# Luz do checkpoint: cinza = não ativado; verde piscando = ativado
	var light := Color("6b7480")
	if active:
		light = Color("4cff7a") if sin(_time * 6.0) > -0.3 else Color("2a9a48")
	draw_rect(Rect2(10, -44, 6, 4), light)
