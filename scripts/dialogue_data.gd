class_name DialogueData
## Todas as conversas do jogo. Cada conversa é uma lista de falas:
## [personagem, chave_do_texto]. O texto em inglês/português fica em
## localization/text.csv. O nome do personagem usa a chave "SPEAKER_<personagem>".
## Personagens com retrato: MR_SNOWMAN, DOG, MAILMAN, AGENT_JONES, AGENT_BROWN, DRIVER.

const LINES := {
	# --- Fase 1: A Rua ---
	"intro": [
		["MR_SNOWMAN", "INTRO_1"],
		["MR_SNOWMAN", "INTRO_2"],
		["MR_SNOWMAN", "INTRO_3"],
	],
	"melting": [
		["MR_SNOWMAN", "MELT_1"],
		["MR_SNOWMAN", "MELT_2"],
	],
	"first_ice_cream": [
		["MR_SNOWMAN", "ICECREAM_1"],
		["MR_SNOWMAN", "ICECREAM_2"],
	],
	"dog1": [
		["DOG", "DOG1_1"],
		["MR_SNOWMAN", "DOG1_2"],
		["MR_SNOWMAN", "DOG1_3"],
	],
	"mailman": [
		["MR_SNOWMAN", "MAILMAN_1"],
		["MAILMAN", "MAILMAN_2"],
		["MAILMAN", "MAILMAN_3"],
		["MR_SNOWMAN", "MAILMAN_4"],
		["DOG", "MAILMAN_5"],
		["MR_SNOWMAN", "MAILMAN_6"],
	],
	"cia_truck": [
		["AGENT_JONES", "CIA_1"],
		["AGENT_BROWN", "CIA_2"],
	],
	"bus": [
		["DRIVER", "BUS_1"],
		["MR_SNOWMAN", "BUS_2"],
	],
	"cia_call": [
		["AGENT_JONES", "END_1"],
		["AGENT_JONES", "END_2"],
		["AGENT_JONES", "END_3"],
	],
}
