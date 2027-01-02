class_name Arena
extends Node3D
## Arena de teste do combate: cria os ghouls e recomeça a luta.

const GHOUL := preload("res://scenes/ghoul.tscn")
const SPAWNS: Array[Vector3] = [Vector3(-5, 0, -2), Vector3(-7.5, 0, 2.5), Vector3(-1, 0, -5)]

@export_range(1, 3) var ghoul_count := 1

var hud: Hud
var restart_in := -1.0
var _remaining := 0
var _remains: Array[Ghoul] = []

@onready var player: Player = $Player


func _ready() -> void:
	player.died.connect(_on_player_died)
	for relic: String in ["fogo_grego", "agua_benta", "cruz"]:
		player.gain_relic(relic)
	start.call_deferred()


func start() -> void:
	restart_in = -1.0
	if hud:
		hud.clear_messages()
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		ghoul.remove_from_group("ghouls")
		ghoul.queue_free()
	for body in _remains:
		body.queue_free()
	_remains.clear()
	player.respawn(player.state == Player.State.DEAD)
	_remaining = ghoul_count
	for i in ghoul_count:
		var ghoul: Ghoul = GHOUL.instantiate()
		ghoul.target = player
		ghoul.position = SPAWNS[i]
		ghoul.destroyed.connect(_on_ghoul_destroyed.bind(ghoul))
		add_child(ghoul)
		ghoul.face(ghoul.flat_to(player.global_position))


func _physics_process(delta: float) -> void:
	for i in 3:
		if Input.is_action_just_pressed("arena_%d" % (i + 1)):
			ghoul_count = i + 1
			start()
	# No jogo, o nível 2 virá do lobisomem; aqui a tecla deixa comparar os três.
	if Input.is_action_just_pressed("arena_armor"):
		player.armor = (player.armor + 1) % Player.ARMORS.size()
	if restart_in > 0.0:
		restart_in -= delta
		if restart_in <= 0.0:
			start()


func _on_ghoul_destroyed(ghoul: Ghoul) -> void:
	_remains.append(ghoul)
	_remaining -= 1
	if _remaining == 0 and player.state != Player.State.DEAD:
		if player.armor == 0:
			player.armor = 1
			Sfx.play(player, "cura_efeito")
			_notice("Sobretudo", "Matteo sofre 25% menos dano", "sobretudo")
		else:
			_notice("Praga respira", "1, 2 ou 3 escolhem quantos ghouls vêm agora")
		restart_in = 4.5


func _on_player_died() -> void:
	if hud:
		hud.clear_messages()
	restart_in = 4.2
	await get_tree().create_timer(Player.DEATH_TIME, false, true).timeout
	if hud and player.state == Player.State.DEAD:
		hud.death_text = "Matteo caiu"


func _notice(text: String, detail: String, icon := "") -> void:
	if hud:
		hud.show_notice(text, detail, icon)
