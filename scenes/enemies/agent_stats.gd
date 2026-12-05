class_name AgentStats
extends Resource
## Números de ajuste de um agente. Cada agente usa um arquivo .tres (Jones e Brown têm o seu),
## então mudar o arquivo muda TODOS os agentes daquele tipo na fase de uma vez.
## Arquivos: scenes/level_2/enemies/agent_jones.tres e agent_brown.tres (clique duplo no FileSystem).
## (Base do boneco: anda a 150 e chega a 260 correndo sem parar.)

@export_group("Correr e cansar")
@export var run_speed: float = 200.0 ## Velocidade correndo (px/s).
@export var acceleration: float = 800.0
## Quantos blocos (16 px) ele corre antes de parar para descansar.
@export var run_blocks: int = 30
@export var rest_time: float = 1.2 ## Segundos descansando (parado, ofegante).

@export_group("Jogar malas")
@export var throws_suitcases: bool = false
@export var throw_cooldown: float = 1.8 ## Segundos entre uma mala e outra.
@export var throw_min_distance: float = 70.0  ## Só joga com o boneco a pelo menos essa distância...
@export var throw_max_distance: float = 260.0 ## ...e no máximo essa (na horizontal).
@export var throw_flight_time: float = 0.65   ## Quanto tempo a mala fica no ar até chegar no boneco.
@export var throw_while_resting: bool = true  ## Também joga enquanto descansa.
@export var suitcase_damage: float = 5.0      ## % de vida que a mala tira.
@export var suitcase_knockback: Vector2 = Vector2(240, 170) ## Empurrão (x = para o lado, y = para cima).
@export var double_throw_chance: float = 0.35 ## Chance de jogar uma segunda mala logo depois.
@export var double_throw_delay: float = 0.35 ## Segundos entre as duas malas.
@export var aim_at_landing: bool = true ## Boneco pulando: mira onde ele vai cair.
