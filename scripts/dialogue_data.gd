class_name DialogueData
## Todas as conversas do jogo. Cada conversa é uma lista de falas:
## [personagem, chave_do_texto]. O texto em inglês/português fica em
## localization/text.csv. O nome do personagem usa a chave "SPEAKER_<personagem>".
## Personagens com retrato: MR_SNOWMAN, DOG, MAILMAN, AGENT_JONES, AGENT_BROWN, DRIVER, ATTENDANT, JANITOR.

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
	# --- Fase 2: O Aeroporto ---
	"airport_info": [
		["MR_SNOWMAN", "AIRPORT_1"],
		["ATTENDANT", "AIRPORT_2"],
	],
	"airport_agents": [
		["AGENT_JONES", "AGENTS_1"],
		["AGENT_BROWN", "AGENTS_2"],
		["MR_SNOWMAN", "AGENTS_3"],
		["AGENT_JONES", "AGENTS_4"],
		["MR_SNOWMAN", "AGENTS_5"],
		["AGENT_BROWN", "AGENTS_6"],
	],
	"airport_window": [
		["MR_SNOWMAN", "WINDOW_1"],
		["MR_SNOWMAN", "WINDOW_2"],
	],
	"corner_threat": [
		["AGENT_JONES", "CORNER_1"],
		["MR_SNOWMAN", "CORNER_2"],
		["AGENT_BROWN", "CORNER_3"],
	],
	"corner_shot": [
		["MR_SNOWMAN", "CORNER_4"],
		["AGENT_JONES", "CORNER_5"],
		["AGENT_BROWN", "CORNER_6"],
	],
	"corner_janitor": [
		["JANITOR", "CORNER_JANITOR_1"],
	],
	"board": [
		["MR_SNOWMAN", "BOARD_1"],
	],
	"airport_end": [
		["AGENT_BROWN", "AIRPORT_END_1"],
		["AGENT_JONES", "AIRPORT_END_2"],
		["AGENT_BROWN", "AIRPORT_END_3"],
		["AGENT_JONES", "AIRPORT_END_4"],
	],
}
