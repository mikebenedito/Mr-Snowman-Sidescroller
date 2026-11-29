@tool
extends Node2D
## Cerca branca (só visual). Usada como "stop_marker" do cachorro:
## o cachorro para na borda esquerda dela (a origem deste nó).

const WOOD := Color("f4f4f4")
const SHADOW := Color("b8c4cc")

@export var width: int = 42:
	set(value):
		width = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, -14, width, 2), SHADOW)
	draw_rect(Rect2(0, -6, width, 2), SHADOW)
	var x: int = 1
	while x + 4 <= width:
		draw_rect(Rect2(x, -16, 4, 16), WOOD)
		draw_colored_polygon(PackedVector2Array([Vector2(x, -16), Vector2(x + 4, -16), Vector2(x + 2, -19)]), WOOD)
		x += 7
