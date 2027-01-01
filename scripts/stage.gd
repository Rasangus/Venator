class_name Stage
extends Node3D
## O que toda fase tem: encontros, fogueiras, itens, dicas, morte e descanso.
## Espera os nós Player e CameraRig; acha sozinha os Encounter e Interactable da cena.

const FADE_TIME := 0.45

@export var stage_name := ""
@export var stage_subtitle := ""
## Som de ambiente em sounds/, tocado sem parar.
@export var ambience := "rio_noite"
## Faixa de Music.TRACKS que toca na fase; vazio = silêncio.
@export var music := "exploracao"

var hud: Hud
var encounters: Array[Encounter] = []
var interactables: Array[Interactable] = []
## Durante transições, nada pode ser usado.
var busy := false
## O que o E usaria agora.
var nearby: Interactable

var _banner_time := 0.0
var _hint_time := 0.0
var _hint_done := 0.0

@onready var player: Player = $Player


func _ready() -> void:
	player.died.connect(_on_player_died)
	for node in find_children("*", "Node3D", true, false):
		if node is Encounter:
			node.player = player
			encounters.append(node)
		elif node is Interactable:
			interactables.append(node)
			if node is Bonfire:
				node.used.connect(_on_bonfire_used.bind(node))
	var wind := AudioStreamPlayer.new()
	wind.stream = Sfx.looped(ambience)
	wind.volume_db = -12.0
	add_child(wind)
	wind.play()
	start.call_deferred()


func start() -> void:
	_reset_encounters()
	Music.play(music)
	if hud:
		hud.show_controls = false
	announce(stage_name, stage_subtitle, 3.0)


func _physics_process(delta: float) -> void:
	_update_hint(delta)
	if _banner_time > 0.0:
		_banner_time -= delta
		if _banner_time <= 0.0:
			_set_banner("", "")
	nearby = null if busy else _find_nearby()
	if nearby and Input.is_action_just_pressed("stake"):
		nearby.use()


func in_combat() -> bool:
	return encounters.any(func(encounter: Encounter) -> bool: return encounter.awake)


func _find_nearby() -> Interactable:
	# A estaca usa a mesma tecla e tem preferência.
	if player.state != Player.State.MOVE or player.stake_candidate():
		return null
	var best: Interactable = null
	var distance := INF
	for thing in interactables:
		var away := player.flat_to(thing.global_position).length()
		if thing.enabled and away < minf(thing.radius, distance) and not (thing is Bonfire and in_combat()):
			best = thing
			distance = away
	return best


# --- Descanso e morte ---

func _on_bonfire_used(bonfire: Bonfire) -> void:
	# Um passo para o lado do caminho, olhando adiante.
	player.spawn_point = bonfire.global_position + Vector3(1.9, 0.1, 0)
	if not bonfire.lit:
		bonfire.ignite()
		announce("Fogueira acesa", "Se Matteo cair, volta para cá", 2.5)
		return
	_return_to_rest()


func _on_player_died() -> void:
	announce("Matteo caiu", "", 2.6)
	busy = true
	Music.stop(1.5)
	await get_tree().create_timer(2.6, false, true).timeout
	_return_to_rest()


## Escurece, devolve vida, curas e munição, e traz os ghouls de volta.
func _return_to_rest() -> void:
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	_reset_encounters()
	player.respawn()
	Music.play(music)
	await _fade(0.0)
	player.controls_enabled = true
	busy = false


func _reset_encounters() -> void:
	for encounter in encounters:
		encounter.reset()


func _fade(to: float) -> void:
	if hud == null:
		return
	var tween := create_tween()
	tween.tween_property(hud, "fade", to, FADE_TIME)
	await tween.finished


# --- Textos ---

func announce(title: String, subtitle: String, time: float) -> void:
	_banner_time = time
	_set_banner(title, subtitle)


func _set_banner(title: String, subtitle: String) -> void:
	if hud:
		hud.title = title
		hud.subtitle = subtitle


## Mostra uma dica. Cada linha é [tecla, texto, Callable que diz se já foi feito]; a dica some
## quando todas forem feitas ou depois de `time` segundos.
func hint(lines: Array, time := 18.0) -> void:
	if hud == null:
		return
	hud.hints.clear()
	for line: Array in lines:
		hud.hints.append({"key": line[0], "label": line[1], "check": line[2], "done": false})
	_hint_time = time
	_hint_done = 0.0


func _update_hint(delta: float) -> void:
	if hud == null or hud.hints.is_empty():
		return
	_hint_time -= delta
	var all_done := true
	for line in hud.hints:
		line.done = line.done or line.check.call()
		all_done = all_done and line.done
	if all_done:
		_hint_done += delta
	if _hint_time <= 0.0 or _hint_done > 0.9:
		hud.hints.clear()
