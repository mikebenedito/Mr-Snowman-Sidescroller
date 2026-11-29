@tool
class_name Terrain
extends StaticBody2D
## Chão/plataforma provisório: desenha automaticamente o formato de cada
## CollisionPolygon2D filho. Para mudar o formato, edite os pontos do
## CollisionPolygon2D no editor — o desenho acompanha.

@export var fill_color: Color = Color("5d6b7a"):
	set(value):
		fill_color = value
		queue_redraw()
@export var edge_color: Color = Color("ffffff"):
	set(value):
		edge_color = value
		queue_redraw()
@export var edge_width: float = 2.0:
	set(value):
		edge_width = value
		queue_redraw()


func _process(_delta: float) -> void:
	# No editor, redesenha sempre para acompanhar a edição dos pontos.
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	for child in get_children():
		var shape := child as CollisionPolygon2D
		if shape == null or shape.polygon.size() < 3:
			continue
		var points: PackedVector2Array = shape.transform * shape.polygon
		draw_colored_polygon(points, fill_color)
		var outline: PackedVector2Array = points.duplicate()
		outline.append(points[0])
		draw_polyline(outline, edge_color, edge_width)
