class_name Levels
## Lista das fases do jogo, na ordem. Usada pelo seletor de fases do menu inicial
## e pela tela de fim (Enter leva para a próxima fase).

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"

## scene = cena que abre a fase; title = chave de tradução do nome; also = outras cenas que contam
## como esta fase (ex.: a fase 1 aberta direto pelo editor com F6).
const LIST: Array[Dictionary] = [
	{"scene": "res://scenes/main.tscn", "title": "LEVEL_1_NAME", "also": ["res://scenes/level_1/street_level.tscn"]},
	{"scene": "res://scenes/level_2/level_2.tscn", "title": "LEVEL_2_NAME", "also": []},
]


## Índice da fase de uma cena (-1 = não é fase).
static func index_of(scene_path: String) -> int:
	for i in LIST.size():
		if LIST[i].scene == scene_path or (LIST[i].also as Array).has(scene_path):
			return i
	return -1


## Cena da próxima fase depois desta ("" = é a última).
static func next_scene(scene_path: String) -> String:
	var i: int = index_of(scene_path)
	if i < 0 or i + 1 >= LIST.size():
		return ""
	return LIST[i + 1].scene
