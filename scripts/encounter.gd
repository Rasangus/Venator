class_name Encounter
extends Node3D
## Grupo de ghouls que desperta junto. Cada Marker3D filho é um ghoul, virado para o -Z do marcador.

signal cleared
signal woken

## Criatura que nasce em cada marcador. O metadado `creature` (PackedScene) de um Marker3D vale mais que esta.
@export var creature: PackedScene = preload("res://scenes/ghoul.tscn")
## Chefe: não desiste da luta e, vencido, não volta.
@export var boss := false

@export var wake_distance := 8.0
## Só desperta se houver linha de visão: em ruas estreitas, a distância atravessa as casas.
@export var needs_sight := false
## Não desperta pela distância; espera a fase chamar wake().
@export var ambush := false
## Até despertar, ficam ajoelhados sobre a presa.
@export var feeding := true

var player: Player
## Ver Stage.foe_strength.
var strength := 1.0
var ghouls: Array[Ghoul] = []
## Invocados pelo chefe (ver summon).
var minions: Array[Ghoul] = []
var awake := false
var defeated := false

## Longe assim de Matteo por alguns segundos, os ghouls desistem e voltam ao lugar.
const GIVE_UP_DISTANCE := 24.0
const GIVE_UP_TIME := 3.0

## Além disto, quem dorme nem é processado: as fases têm dezenas de ghouls.
const SLEEP_DISTANCE := 34.0

var _homes := {}
## Corpos no chão; só somem quando Matteo descansa ou renasce.
var _remains: Array[Ghoul] = []
var _far_time := 0.0


## Põe os ghouls de volta nos lugares, dormentes.
func reset() -> void:
	_clear()
	for body in _remains:
		body.queue_free()
	_remains.clear()
	if boss and defeated:
		return
	for marker in get_children():
		if marker is Marker3D:
			_spawn(marker)


func _clear() -> void:
	for ghoul: Ghoul in ghouls + minions:
		if is_instance_valid(ghoul):
			ghoul.remove_from_group("ghouls")
			ghoul.queue_free()
	ghouls.clear()
	minions.clear()
	_homes.clear()
	_far_time = 0.0
	awake = false


func _spawn(marker: Marker3D) -> void:
	var kind: PackedScene = marker.get_meta("creature", creature)
	var ghoul: Ghoul = kind.instantiate()
	ghoul.target = player
	if not boss:
		ghoul.max_health *= strength
		ghoul.max_posture *= strength
	ghoul.ai_enabled = false
	ghoul.position = marker.position
	ghoul.destroyed.connect(_on_destroyed.bind(ghoul))
	add_child(ghoul)
	ghoul.face(-marker.global_basis.z)
	if feeding:
		ghoul.feed()
	ghouls.append(ghoul)
	_homes[ghoul] = marker


func _physics_process(delta: float) -> void:
	if player == null or player.state == Player.State.DEAD:
		return
	if awake:
		if not boss:
			_watch_distance(delta)
		return
	for ghoul in ghouls:
		var far := ghoul.flat_to(player.global_position).length() > SLEEP_DISTANCE
		ghoul.process_mode = PROCESS_MODE_DISABLED if far else PROCESS_MODE_INHERIT
		if far:
			continue
		var hurt := ghoul.health < ghoul.max_health
		var near := not ambush and ghoul.flat_to(player.global_position).length() < wake_distance \
				and not (needs_sight and ghoul.wall_between(player.global_position))
		if hurt or near:
			wake()
			return


## Os que sobraram voltam aos lugares, dormentes. Só fora da vista: nem eles nem os lugares podem estar perto.
func _watch_distance(delta: float) -> void:
	_far_time += delta
	for ghoul in ghouls:
		if ghoul.flat_to(player.global_position).length() < GIVE_UP_DISTANCE \
				or player.flat_to(_homes[ghoul].global_position).length() < GIVE_UP_DISTANCE:
			_far_time = 0.0
	if _far_time < GIVE_UP_TIME:
		return
	var left := ghouls.map(func(ghoul: Ghoul) -> Marker3D: return _homes[ghoul])
	_clear()
	for marker: Marker3D in left:
		_spawn(marker)


func wake() -> void:
	if awake or ghouls.is_empty():
		return
	awake = true
	ambush = false
	for ghoul in ghouls:
		ghoul.process_mode = PROCESS_MODE_INHERIT
		if ghoul is Boss:
			# Só agora: Matteo pode ter gasto pontos na fogueira depois de o chefe nascer.
			ghoul.match_level(player.level())
		ghoul.wake()
	Sfx.play(ghouls[0], ghouls[0].wake_sound)
	woken.emit()


## Um chefe chama reforço, que nasce já lutando no lugar livre mais perto de `at`. Não conta para vencer
## a luta: quando o chefe morre, cai com ele.
func summon(kind: PackedScene, at: Vector3) -> Ghoul:
	var ghoul: Ghoul = kind.instantiate()
	ghoul.target = player
	ghoul.max_health *= strength
	ghoul.max_posture *= strength
	ghoul.position = to_local(at)
	ghoul.destroyed.connect(_on_minion_destroyed.bind(ghoul))
	add_child(ghoul)
	ghoul.global_position = _free_spot(ghoul, at)
	ghoul.reset_physics_interpolation()
	ghoul.face(ghoul.flat_to(player.global_position).normalized())
	minions.append(ghoul)
	return ghoul


func _free_spot(ghoul: Ghoul, at: Vector3) -> Vector3:
	if ghoul is GhoulVariation:
		for ring in 5:
			for i in (8 if ring else 1):
				var tried := at + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0) * ring * 1.2
				if ghoul.is_free_spot(tried):
					return ghoul.floor_at(tried)
	return at


func _on_minion_destroyed(ghoul: Ghoul) -> void:
	minions.erase(ghoul)
	_remains.append(ghoul)


func _on_destroyed(ghoul: Ghoul) -> void:
	ghouls.erase(ghoul)
	_homes.erase(ghoul)
	_remains.append(ghoul)
	if ghouls.is_empty():
		awake = false
		defeated = true
		for minion: Ghoul in minions:
			minion.perish()
		cleared.emit()
