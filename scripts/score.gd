class_name Score
extends RefCounted
## Pontuação do fim da fase: sorvetes + tempo + mortes = total, e uma nota de S a D.
## Todos os números de ajuste ficam aqui.

const ICE_CREAM_POINTS := 100 ## Por sorvete.
const TIME_LIMIT := 300.0 ## Segundos: a partir daqui o tempo não dá mais pontos.
const POINTS_PER_SECOND := 20 ## Por segundo abaixo do limite.
const NO_DEATHS_POINTS := 2000 ## Sem morrer nenhuma vez.
const DEATH_PENALTY := 400 ## Quanto cada morte tira dos pontos acima (mínimo 0).

## Nota e o mínimo de pontos dela, da melhor para a pior.
const GRADES: Dictionary[String, int] = {"S": 8000, "A": 6500, "B": 5000, "C": 3500, "D": 0}


static func ice_cream_points(count: int) -> int:
	return count * ICE_CREAM_POINTS


static func time_points(seconds: float) -> int:
	return int(maxf(TIME_LIMIT - seconds, 0.0) * POINTS_PER_SECOND)


static func death_points(deaths: int) -> int:
	return maxi(NO_DEATHS_POINTS - deaths * DEATH_PENALTY, 0)


static func grade(total: int) -> String:
	for letter: String in GRADES:
		if total >= GRADES[letter]:
			return letter
	return GRADES.keys().back()
