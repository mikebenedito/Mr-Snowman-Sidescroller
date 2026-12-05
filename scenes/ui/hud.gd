class_name Hud
extends CanvasLayer
## HUD do jogo: termômetro (vida), indicador de dash (recarga), barrinha do Sugar Rush, contador de sorvetes,
## tempo da fase e contador de mortes.
## Encontra o Player sozinho pelo grupo "player".
## Tempo e mortes vivem nesta cena, então só zeram quando a fase recomeça (a cena é recarregada:
## "recomeçar" no menu de pausa ou Enter na tela de fim). O tempo não conta com o jogo pausado.

@onready var thermometer: Control = $Thermometer
@onready var dash_indicator: Control = $DashIndicator
@onready var sugar_rush_bar: Control = $SugarRushBar
@onready var ice_cream_label: Label = $IceCreamLabel
@onready var time_label: Label = $TimeLabel
@onready var deaths_label: Label = $DeathsLabel

var player: Player
## Quantos sorvetes de chocolate existem na fase (o "/13" do contador).
var ice_cream_total: int = 0
## Segundos jogados na fase (para de contar quando a fase termina).
var elapsed_time: float = 0.0
var deaths: int = 0
## Mortes por motivo (HOLE, MELTED, DOG, RAT, CIA, GRILL, CHECKPOINT → quantas). Mostrado na tela de fim.
var death_reasons: Dictionary[String, int] = {}
var timer_running: bool = true


func _ready() -> void:
	add_to_group("hud")
	_update_time_label()
	_update_deaths_label()
	_connect_player.call_deferred()


func _connect_player() -> void:
	player = get_tree().get_first_node_in_group("player") as Player
	if player == null:
		push_warning("HUD: nenhum Player encontrado no grupo 'player'.")
		return
	player.melt.health_changed.connect(_on_health_changed)
	player.ice_creams_changed.connect(_on_ice_creams_changed)
	player.died.connect(_on_player_died)
	_on_health_changed(player.melt.health, player.melt.max_health)
	ice_cream_total = get_tree().get_nodes_in_group("ice_cream").size()
	_on_ice_creams_changed(player.ice_creams_collected)


func _process(delta: float) -> void:
	if player:
		dash_indicator.set("progress", player.dash_ready_ratio())
		sugar_rush_bar.set("ratio", player.sugar_rush_ratio())
	if timer_running:
		elapsed_time += delta
		_update_time_label()


## Liga o relógio (fim da conversa da abertura).
func start_timer() -> void:
	timer_running = true


## Para o relógio (abertura e fim da fase).
func stop_timer() -> void:
	timer_running = false
	_update_time_label()


## Tempo no formato M:SS.d (ex.: 2:07.4).
static func format_time(seconds: float) -> String:
	var tenths: int = int(seconds * 10.0)
	@warning_ignore("integer_division")
	return "%d:%02d.%d" % [tenths / 600, (tenths / 10) % 60, tenths % 10]


func _update_time_label() -> void:
	time_label.text = tr("STATS_TIME") % format_time(elapsed_time)


func _update_deaths_label() -> void:
	deaths_label.text = tr("STATS_DEATHS") % deaths


func _on_player_died() -> void:
	deaths += 1
	var reason: String = player.last_death_reason if player else ""
	death_reasons[reason] = death_reasons.get(reason, 0) + 1
	_update_deaths_label()


func _on_health_changed(current: float, maximum: float) -> void:
	thermometer.set("ratio", current / maximum)


func _on_ice_creams_changed(count: int) -> void:
	ice_cream_label.text = "%d/%d" % [count, ice_cream_total]
