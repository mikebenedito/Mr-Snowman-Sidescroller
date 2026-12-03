extends SceneTree
## Desenha o esboço do mapa da fase 2 (aeroporto) em docs/mapa_fase2_esboco.png.
## Rodar (com janela, precisa de renderização):
##   Godot_console --path . -s tools/draw_level2_sketch.gd
## Para mudar o esboço, mexer nas listas LINE_1/2/3 abaixo e rodar de novo.

const OUT := "res://docs/mapa_fase2_esboco.png"
const W := 1600
const H := 1000
const X0 := 60.0
const X1 := 1540.0
const FLOOR_Y: Array[float] = [250.0, 560.0, 870.0]

const C_FLOOR := Color("5b6478")
const C_CROWD := Color("c98b5e")
const C_OBST := Color("8d6e63")
const C_PLAT := Color("7e8fa6")
const C_BOOST := Color("29b6f6")
const C_KIOSK := Color("ff8fb1")
const C_SCENE := Color("ffd34d")
const C_AGENT := Color("e53935")
const C_NPC := Color("7dff9a")
const C_TEXT := Color("f2f4f8")
const C_DIM := Color("aab4c4")

## Itens de cada andar: [fração x, largura, altura, cor, texto, linha do texto (0 = logo acima, 1, 2 = mais alto)].
const LINE_1 := [
	[0.035, 70, 34, Color("f0c419"), "ÔNIBUS\n(início)", 0],
	[0.10, 10, 60, C_PLAT, "portas\nautomáticas", 1],
	[0.16, 70, 30, C_CROWD, "povo calmo\n(sem perigo)", 0],
	[0.245, 34, 22, C_NPC, "1 balcão de info:\n'Polo Norte? Portão 7'", 2],
	[0.31, 22, 30, C_AGENT, "2 agentes surgem\nnas portas atrás", 0],
	[0.39, 80, 30, C_CROWD, "fila do check-in\n(multidão)", 1],
	[0.47, 26, 14, C_OBST, "malas", 0],
	[0.545, 40, 36, C_KIOSK, "QUIOSQUE 1\n(checkpoint)", 2],
	[0.62, 70, 18, C_PLAT, "fileira de\ncadeiras", 0],
	[0.685, 34, 20, C_PLAT, "carrinho de\nbagagem", 1],
	[0.79, 150, 5, C_BOOST, "esteira rolante  >>> (boost)", 0],
]
const LINE_2 := [
	[0.87, 46, 8, C_OBST, "gente dormindo\nno chão", 0],
	[0.79, 70, 18, C_PLAT, "cadeiras c/\ngente dormindo", 1],
	[0.70, 40, 36, C_KIOSK, "QUIOSQUE 2\n(checkpoint)", 2],
	[0.61, 80, 30, C_CROWD, "multidão andando\n(passa devagar)", 0],
	[0.53, 34, 20, C_PLAT, "carrinho", 1],
	[0.43, 150, 5, C_BOOST, "<<< esteira rolante (boost)", 0],
	[0.35, 30, 26, C_OBST, "pilha de\nmalas", 1],
	[0.27, 46, 8, C_OBST, "gente dormindo", 0],
	[0.115, 24, 90, C_FLOOR, "BECO:\nsegurança\nfechada", 2],
	[0.175, 26, 30, C_SCENE, "3 CENA DO TIRO", 0],
]
const LINE_3 := [
	[0.09, 120, 6, C_BOOST, "esteira de bagagens >>", 0],
	[0.20, 26, 14, C_OBST, "malas", 1],
	[0.27, 34, 20, C_PLAT, "carrinhos", 0],
	[0.36, 40, 36, C_KIOSK, "QUIOSQUE 3\n(checkpoint)", 2],
	[0.45, 80, 30, C_CROWD, "multidão", 0],
	[0.55, 120, 6, C_BOOST, "<< esteira contra", 1],
	[0.645, 46, 8, C_OBST, "gente dormindo", 0],
	[0.74, 50, 46, C_PLAT, "PORTÃO 7\nPolo Norte (?)", 2],
	[0.835, 50, 46, C_SCENE, "PORTÃO 8\nCAIRO", 1],
]


class Sketch extends Node2D:
	var tool: SceneTree

	func fx(f: float) -> float:
		return X0 + (X1 - X0) * f

	func text(pos: Vector2, s: String, size: int, color: Color, align := HORIZONTAL_ALIGNMENT_CENTER, width := 260.0) -> void:
		var font: Font = ThemeDB.fallback_font
		var lines := s.split("\n")
		var y: float = pos.y - (lines.size() - 1) * (size + 2)
		for l in lines:
			var x: float = pos.x - (width / 2.0 if align == HORIZONTAL_ALIGNMENT_CENTER else 0.0)
			draw_string_outline(font, Vector2(x, y), l, align, width, size, 4, Color("1b2030"))
			draw_string(font, Vector2(x, y), l, align, width, size, color)
			y += size + 2

	func arrow(a: Vector2, b: Vector2, color: Color, width := 3.0, dashed := false) -> void:
		if dashed:
			draw_dashed_line(a, b, color, width, 10.0)
		else:
			draw_line(a, b, color, width)
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([b, b - d * 14 + n * 7, b - d * 14 - n * 7]), color)

	func items(list: Array, y: float) -> void:
		for it in list:
			var x: float = fx(it[0])
			var w: float = it[1]
			var h: float = it[2]
			draw_rect(Rect2(x - w / 2.0, y - h, w, h), it[3])
			draw_rect(Rect2(x - w / 2.0, y - h, w, h), Color(0, 0, 0, 0.5), false, 1.0)
			text(Vector2(x, y - h - 10 - it[5] * 44), it[4], 14, C_TEXT)
			if it[5] > 0:
				draw_line(Vector2(x, y - h - 4 - it[5] * 44 + 8), Vector2(x, y - h - 2), Color(1, 1, 1, 0.35), 1.0)

	func _draw() -> void:
		draw_rect(Rect2(0, 0, W, H), Color("2a3142"))
		text(Vector2(W / 2.0, 40), "FASE 2 — AEROPORTO  (esboço do Claude, 2026-12-02)", 26, C_SCENE, HORIZONTAL_ALIGNMENT_CENTER, 1200)
		text(Vector2(W / 2.0, 66), "zigue-zague como a fase 1: desce de andar em andar pelas escadas rolantes", 15, C_DIM, HORIZONTAL_ALIGNMENT_CENTER, 1200)
		var titles := ["ANDAR 1 — Saguão de embarque  →", "ANDAR 2 — Área de espera  ←", "ANDAR 3 — Bagagens e portões  →"]
		for i in 3:
			var y: float = FLOOR_Y[i]
			draw_rect(Rect2(X0, y, X1 - X0, 14), C_FLOOR)
			text(Vector2(fx(0.13), y + 36), titles[i], 17, C_DIM, HORIZONTAL_ALIGNMENT_LEFT, 600)
		# Andar 1 → 2: escada rolante descendo (ladeira) e volta para a esquerda.
		draw_line(Vector2(fx(0.88), FLOOR_Y[0]), Vector2(X1 + 30, FLOOR_Y[1] - 4), C_PLAT, 10)
		text(Vector2(fx(0.83), FLOOR_Y[0] + 120), "escada rolante\ndescendo\n(ladeira longa)", 14, C_TEXT)
		# Andar 2 → 3: escorregador de bagagens.
		draw_line(Vector2(fx(0.07), FLOOR_Y[1]), Vector2(X0 - 30, FLOOR_Y[2] - 4), C_BOOST, 10)
		text(Vector2(fx(0.17), FLOOR_Y[1] + 120), "pula no\nescorregador\nde bagagens", 14, C_TEXT)
		# Itens.
		items(LINE_1, FLOOR_Y[0])
		items(LINE_2, FLOOR_Y[1])
		items(LINE_3, FLOOR_Y[2])
		# Avião no fim.
		var px: float = fx(0.95)
		var py: float = FLOOR_Y[2] - 40
		draw_rect(Rect2(fx(0.86), py + 6, px - fx(0.86) - 30, 12), C_PLAT) # ponte de embarque
		draw_rect(Rect2(px - 30, py - 20, 110, 34), Color("e8ecf2"))
		draw_colored_polygon(PackedVector2Array([Vector2(px + 60, py - 20), Vector2(px + 80, py - 50), Vector2(px + 80, py - 20)]), Color("e8ecf2"))
		text(Vector2(px + 25, py - 66), "4 AVIÃO\n(FIM)", 15, C_SCENE)
		# Perseguição dos agentes (vermelho tracejado).
		arrow(Vector2(fx(0.33), FLOOR_Y[0] + 60), Vector2(fx(0.86), FLOOR_Y[0] + 60), C_AGENT, 3, true)
		arrow(Vector2(fx(0.86), FLOOR_Y[1] + 60), Vector2(fx(0.15), FLOOR_Y[1] + 60), C_AGENT, 3, true)
		arrow(Vector2(fx(0.12), FLOOR_Y[2] + 60), Vector2(fx(0.82), FLOOR_Y[2] + 60), C_AGENT, 3, true)
		# Legenda.
		var lx := 60.0
		var ly := 975.0
		for l in [[C_CROWD, "pessoas / multidão"], [C_OBST, "obstáculo baixo (pular)"], [C_PLAT, "plataforma / cenário"],
				[C_BOOST, "esteira (boost)"], [C_KIOSK, "quiosque = checkpoint"], [C_SCENE, "cena / fala"], [C_AGENT, "- - agentes perseguindo"]]:
			draw_rect(Rect2(lx, ly - 12, 14, 14), l[0])
			text(Vector2(lx + 20, ly), l[1], 14, C_TEXT, HORIZONTAL_ALIGNMENT_LEFT, 220)
			lx += 215.0


func _initialize() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(W, H)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var s := Sketch.new()
	vp.add_child(s)
	root.add_child(vp)
	_save.call_deferred(vp)


func _save(vp: SubViewport) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var err := vp.get_texture().get_image().save_png(OUT)
	print("esboço salvo: ", OUT, " (", error_string(err), ")")
	quit()
