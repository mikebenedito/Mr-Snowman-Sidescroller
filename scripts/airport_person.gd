class_name AirportPerson
extends RefCounted
## Desenho provisório de uma pessoa do aeroporto (multidão, gente na escada rolante).
## `random_look()` sorteia roupa, cabelo e acessório; `draw()` desenha com os pés em `feet`.

enum Extra { NONE, NONE_2, HAND_BAG, BACKPACK, PHONE, KID }


static func random_look(rng: RandomNumberGenerator) -> Dictionary:
	var look := {
		"shirt": Obstacle.CLOTH_COLORS[rng.randi() % Obstacle.CLOTH_COLORS.size()],
		"pants": Obstacle.PANTS_COLORS[rng.randi() % Obstacle.PANTS_COLORS.size()],
		"skin": Obstacle.SKIN_TONES[rng.randi() % Obstacle.SKIN_TONES.size()],
		"hair": Obstacle.HAIR_COLORS[rng.randi() % Obstacle.HAIR_COLORS.size()],
		"hair_style": rng.randi() % 4, # 0 curto, 1 comprido, 2 careca, 3 boné
		"extra": rng.randi() % 6,
		"cap": Obstacle.CLOTH_COLORS[rng.randi() % Obstacle.CLOTH_COLORS.size()],
		"bag": Obstacle.LUGGAGE_COLORS[rng.randi() % Obstacle.LUGGAGE_COLORS.size()],
		"tall": rng.randf_range(0.0, 4.0),
		"phase": rng.randf() * TAU,
	}
	if look.extra == Extra.KID:
		look.tall = -6.0 # criança: mais baixinha
	return look


## `walk`: 0 = parado, 1 = andando (pernas e corpo balançam). `facing` só vira a mala/celular.
static func draw(ci: CanvasItem, feet: Vector2, look: Dictionary, time: float, walk: float = 1.0, facing: int = 1) -> void:
	var x: float = feet.x
	var y0: float = feet.y
	var phase: float = look.phase
	var step: float = round(sin(time * 8.0 + phase) * walk)
	var bob: float = round(absf(sin(time * 4.0 + phase)) * walk)
	var top: float = -26.0 - look.tall + bob
	var kid: bool = look.extra == Extra.KID
	var leg_top: float = -6.0 if kid else -9.0
	var pants: Color = look.pants
	var shirt: Color = look.shirt
	# Pernas
	ci.draw_rect(Rect2(x - 3 + step, y0 + leg_top, 2, -leg_top), pants)
	ci.draw_rect(Rect2(x + 1 - step, y0 + leg_top, 2, -leg_top), pants)
	# Mochila (atrás) e corpo
	if look.extra == Extra.BACKPACK:
		ci.draw_rect(Rect2(x - 6.0 if facing > 0 else x + 3.0, y0 + top + 8, 3, 7), look.bag)
	ci.draw_rect(Rect2(x - 4, y0 + top + 7, 8, leg_top - top - 7), shirt)
	ci.draw_rect(Rect2(x - 4, y0 + top + 7, 8, 1), shirt.lightened(0.2))
	# Cabeça e cabelo
	ci.draw_rect(Rect2(x - 3, y0 + top, 6, 7), look.skin)
	match look.hair_style:
		0:
			ci.draw_rect(Rect2(x - 3, y0 + top - 1, 6, 2), look.hair)
		1:
			ci.draw_rect(Rect2(x - 3, y0 + top - 1, 6, 2), look.hair)
			ci.draw_rect(Rect2(x - 4, y0 + top, 2, 8), look.hair)
			ci.draw_rect(Rect2(x + 2, y0 + top, 2, 8), look.hair)
		3:
			ci.draw_rect(Rect2(x - 3, y0 + top - 2, 6, 3), look.cap)
			ci.draw_rect(Rect2(x + (2 if facing > 0 else -5), y0 + top, 3, 1), look.cap)
	# Acessórios
	match look.extra:
		Extra.HAND_BAG:
			var bx: float = x + 4 if facing > 0 else x - 9
			ci.draw_rect(Rect2(bx, y0 - 12, 5, 7), look.bag)
			ci.draw_rect(Rect2(bx + 2, y0 - 14, 1, 2), Color("2b2b2b"))
		Extra.PHONE:
			var px: float = x + 1 if facing > 0 else x - 3
			ci.draw_rect(Rect2(px, y0 + top + 9, 2, 3), Color("1e2430"))
			ci.draw_rect(Rect2(px, y0 + top + 9, 2, 1), Color("74b9ff"))
