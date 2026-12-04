@tool
extends Control
## Retrato do personagem que está falando (desenho provisório, 48x48).
## Fase 6 troca por retratos em pixel art.

const SKIN := Color("f1c27d")
const SKIN_DARK := Color("8d5524")
const COAL := Color("1e2430")

@export var speaker: String = "MR_SNOWMAN":
	set(value):
		speaker = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 48, 48), Color("1b2a3d"))
	match speaker:
		"MR_SNOWMAN":
			_draw_snowman()
		"DOG":
			_draw_dog()
		"MAILMAN":
			_draw_person(SKIN, Color("5a3a22"), Color("3b5998"), Color("3b5998"))
		"AGENT_JONES":
			_draw_agent(SKIN)
		"AGENT_BROWN":
			_draw_agent(SKIN_DARK)
		"DRIVER":
			_draw_person(SKIN_DARK, Color("222222"), Color("2c7a4a"), Color("2c7a4a"))
		"JANITOR":
			_draw_person(Color("c68642"), Color("5a3a22"), Color("4a6fa5"), Color("34507a"))
		"ATTENDANT":
			_draw_person(Color("e0ac69"), Color("2b1a10"), Color("8e44ad"), Color("2b1a10"))
	draw_rect(Rect2(0, 0, 48, 48), Color.WHITE, false, 1.0)


func _draw_snowman() -> void:
	draw_circle(Vector2(24, 26), 16.0, Color("8aa4bc"))
	draw_circle(Vector2(24, 26), 15.0, Color("f4f8ff"))
	draw_rect(Rect2(17, 19, 3, 4), COAL)
	draw_rect(Rect2(28, 19, 3, 4), COAL)
	draw_colored_polygon(PackedVector2Array([Vector2(24, 26), Vector2(38, 28), Vector2(24, 30)]), Color("f08a24"))
	for x in [17, 21, 25, 29]:
		draw_rect(Rect2(x, 34, 2, 2), COAL)
	draw_rect(Rect2(8, 42, 32, 6), Color("d23c3c"))


func _draw_dog() -> void:
	var fur := Color("a0662f")
	draw_rect(Rect2(10, 14, 28, 26), fur)
	draw_rect(Rect2(6, 10, 8, 18), Color("6b4220"))
	draw_rect(Rect2(34, 10, 8, 18), Color("6b4220"))
	draw_rect(Rect2(16, 30, 16, 12), fur.lightened(0.2))
	draw_rect(Rect2(21, 30, 6, 4), COAL)
	draw_rect(Rect2(16, 21, 3, 3), COAL)
	draw_rect(Rect2(29, 21, 3, 3), COAL)
	draw_rect(Rect2(20, 39, 8, 5), Color("d24b5a")) # língua
	draw_rect(Rect2(10, 44, 28, 4), Color("d23c3c")) # coleira


func _draw_person(skin: Color, hair: Color, shirt: Color, cap: Color) -> void:
	draw_rect(Rect2(8, 40, 32, 8), shirt)
	draw_rect(Rect2(14, 14, 20, 24), skin)
	draw_rect(Rect2(12, 10, 24, 6), cap)
	draw_rect(Rect2(28, 14, 10, 3), cap.darkened(0.3)) # aba do boné
	draw_rect(Rect2(14, 16, 3, 8), hair)
	draw_rect(Rect2(19, 22, 3, 3), COAL)
	draw_rect(Rect2(27, 22, 3, 3), COAL)
	draw_rect(Rect2(21, 31, 7, 2), skin.darkened(0.4))


func _draw_agent(skin: Color) -> void:
	draw_rect(Rect2(8, 40, 32, 8), Color("15171c"))
	draw_rect(Rect2(20, 40, 8, 8), Color.WHITE)
	draw_rect(Rect2(23, 40, 2, 8), COAL)
	draw_rect(Rect2(14, 14, 20, 24), skin)
	draw_rect(Rect2(13, 9, 22, 7), Color("15171c"))
	draw_rect(Rect2(15, 21, 18, 4), COAL) # óculos escuros
	draw_rect(Rect2(21, 31, 7, 2), skin.darkened(0.4))
