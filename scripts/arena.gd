class_name Arena
extends Node3D
## Arena de teste do combate: cria os ghouls, recomeça a luta e liga ou desliga a regra da estaca.

const GHOUL := preload("res://scenes/ghoul.tscn")
const SPAWNS: Array[Vector3] = [Vector3(-5, 0, -2), Vector3(-7.5, 0, 2.5), Vector3(-1, 0, -5)]

@export_range(1, 3) var ghoul_count := 1

var hud: Hud
var restart_in := -1.0
var _remaining := 0

@onready var player: Player = $Player


func _ready() -> void:
	Ghoul.stake_rule = true
	player.died.connect(_on_player_died)
	start.call_deferred()


func start() -> void:
	restart_in = -1.0
	_banner("", "")
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		ghoul.remove_from_group("ghouls")
		ghoul.queue_free()
	player.respawn()
	_remaining = ghoul_count
	for i in ghoul_count:
		var ghoul: Ghoul = GHOUL.instantiate()
		ghoul.target = player
		ghoul.position = SPAWNS[i]
		ghoul.destroyed.connect(_on_ghoul_destroyed)
		add_child(ghoul)
		ghoul.face(ghoul.flat_to(player.global_position))


func _physics_process(delta: float) -> void:
	for i in 3:
		if Input.is_action_just_pressed("arena_%d" % (i + 1)):
			ghoul_count = i + 1
			start()
	if Input.is_action_just_pressed("toggle_stake"):
		Ghoul.stake_rule = not Ghoul.stake_rule
		if hud:
			hud.notify_short("Estaca ligada" if Ghoul.stake_rule else "Estaca desligada: as armas matam")
	if restart_in > 0.0:
		restart_in -= delta
		if restart_in <= 0.0:
			start()


func _on_ghoul_destroyed() -> void:
	_remaining -= 1
	if _remaining == 0 and player.state != Player.State.DEAD:
		_banner("Praga respira", "1, 2 ou 3 escolhem quantos ghouls vêm agora")
		restart_in = 4.5


func _on_player_died() -> void:
	_banner("Matteo caiu", "A luta recomeça em instantes")
	restart_in = 3.5


func _banner(title: String, subtitle: String) -> void:
	if hud:
		hud.title = title
		hud.subtitle = subtitle
