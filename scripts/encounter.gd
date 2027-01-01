class_name Encounter
extends Node3D
## Grupo de ghouls que desperta junto. Cada Marker3D filho é um ghoul, virado para o -Z do marcador.

signal cleared

const GHOUL := preload("res://scenes/ghoul.tscn")

@export var wake_distance := 8.0
## Até despertar, ficam ajoelhados sobre a presa.
@export var feeding := true

var player: Player
var ghouls: Array[Ghoul] = []
var awake := false


## Põe os ghouls de volta nos lugares, dormentes.
func reset() -> void:
	for ghoul in ghouls:
		if is_instance_valid(ghoul):
			ghoul.remove_from_group("ghouls")
			ghoul.queue_free()
	ghouls.clear()
	awake = false
	for marker in get_children():
		if marker is Marker3D:
			_spawn(marker)


func _spawn(marker: Marker3D) -> void:
	var ghoul: Ghoul = GHOUL.instantiate()
	ghoul.target = player
	ghoul.ai_enabled = false
	ghoul.position = marker.position
	ghoul.destroyed.connect(_on_destroyed.bind(ghoul))
	add_child(ghoul)
	ghoul.face(-marker.global_basis.z)
	if feeding:
		ghoul.model.play(GhoulMoves.CLIPS["broken"], true)
	ghouls.append(ghoul)


func _physics_process(_delta: float) -> void:
	if awake or player == null or player.state == Player.State.DEAD:
		return
	for ghoul in ghouls:
		var hurt := ghoul.health < ghoul.max_health
		if hurt or ghoul.flat_to(player.global_position).length() < wake_distance:
			_wake()
			return


func _wake() -> void:
	awake = true
	for ghoul in ghouls:
		ghoul.ai_enabled = true
		if ghoul.state == Ghoul.State.CHASE:
			ghoul.model.stop()
	Sfx.play(ghouls[0], "ghoul_grito")


func _on_destroyed(ghoul: Ghoul) -> void:
	ghouls.erase(ghoul)
	if ghouls.is_empty():
		awake = false
		cleared.emit()
