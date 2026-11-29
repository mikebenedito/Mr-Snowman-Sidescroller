extends CanvasLayer
## HUD do jogo: termômetro (vida), indicador de dash (recarga) e contador de sorvetes.
## Encontra o Player sozinho pelo grupo "player".

@onready var thermometer: Control = $Thermometer
@onready var dash_indicator: Control = $DashIndicator
@onready var ice_cream_label: Label = $IceCreamLabel

var player: Player


func _ready() -> void:
	_connect_player.call_deferred()


func _connect_player() -> void:
	player = get_tree().get_first_node_in_group("player") as Player
	if player == null:
		push_warning("HUD: nenhum Player encontrado no grupo 'player'.")
		return
	player.melt.health_changed.connect(_on_health_changed)
	player.ice_creams_changed.connect(_on_ice_creams_changed)
	_on_health_changed(player.melt.health, player.melt.max_health)
	_on_ice_creams_changed(player.ice_creams_collected)


func _process(_delta: float) -> void:
	if player:
		dash_indicator.set("progress", player.dash_ready_ratio())


func _on_health_changed(current: float, maximum: float) -> void:
	thermometer.set("ratio", current / maximum)


func _on_ice_creams_changed(count: int) -> void:
	ice_cream_label.text = "x%d" % count
