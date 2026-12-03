class_name Chaser
extends CharacterBody2D
## Base comum dos perseguidores (Dog e Agent). Só o que os dois fazem IGUAL fica aqui:
## - multidão: fica lento no meio do povo (`limit_speed`, chamado pela Crowd);
## - escada rolante: parado é levado, a favor fica mais rápido, contra fica mais lento;
## - cair num buraco (`fell_in_hole`, chamado pela KillZone; cada um decide o que fazer).
## Todo o comportamento (perseguir, pular, morder, cansar, jogar malas...) fica em cada script.

@export var death_y: float = 1200.0 ## Se cair abaixo disso (buraco), chama fell_in_hole().

## Escadas rolantes encostando (avisadas pela própria escada).
var _escalators: Array[Escalator] = []
## Multidão: velocidade máxima no meio do povo. Vale enquanto `_crowd_frames` > 0
## (a multidão renova a cada quadro; assim não depende de quem roda primeiro).
var _crowd_limit: float = 0.0
var _crowd_frames: int = 0


## Chamados pela escada rolante quando encosta / sai dela.
func enter_escalator(escalator: Escalator) -> void:
	if not _escalators.has(escalator):
		_escalators.append(escalator)


func exit_escalator(escalator: Escalator) -> void:
	_escalators.erase(escalator)


## A escada rolante sob os pés agora, ou null.
func escalator_under_feet() -> Escalator:
	return Escalator.under_feet(self, _escalators)


## Multidão: chamado a cada quadro enquanto está no meio do povo.
func limit_speed(max_speed: float) -> void:
	_crowd_limit = max_speed
	_crowd_frames = 2


## Caiu num buraco (KillZone ou passou do death_y). Cada perseguidor decide.
func fell_in_hole() -> void:
	pass


## move_and_slide() com as regras comuns: limite da multidão e a escada levando junto.
## `jumping` = está pulando agora (pulando, a escada não leva).
func move_chaser(delta: float, jumping: bool) -> void:
	if _crowd_frames > 0:
		_crowd_frames -= 1
		velocity.x = clampf(velocity.x, -_crowd_limit, _crowd_limit)
	var escalator: Escalator = escalator_under_feet()
	move_and_slide()
	if escalator and not jumping:
		escalator.carry(self, delta)
	if global_position.y > death_y:
		fell_in_hole()
