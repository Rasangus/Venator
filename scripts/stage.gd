class_name Stage
extends Node3D
## O que toda fase tem: encontros, fogueiras, itens, dicas, morte e descanso.
## Espera os nós Player e CameraRig; acha sozinha os Encounter e Interactable da cena.

const FADE_TIME := 0.45
const SAMPLES := preload("res://scenes/props/amostras.tscn")

@export var stage_name := ""
@export var stage_subtitle := ""
## Som de ambiente em sounds/, tocado sem parar.
@export var ambience := "rio_noite"
## Vida e postura dos inimigos comuns desta fase, em vezes a da cena de cada um. Cresce com as melhorias que Matteo junta.
@export var foe_strength := 1.0
## Faixa de Music.TRACKS que toca na fase; vazio = silêncio.
@export var music := "exploracao"

var hud: Hud
var encounters: Array[Encounter] = []
var interactables: Array[Interactable] = []
## Durante transições, nada pode ser usado.
var busy := false
## O que o E usaria agora.
var nearby: Interactable

## Amostras deixadas onde Matteo morreu. Só existe um monte por vez.
var lost_samples: SampleDrop

## Áreas com nome grande na primeira visita: nome e retângulo (X e Z) de cada uma.
var _zones := {}
## O que aparece no mapa (M).
var map: StageMap
## Os mapas desta partida. Se outra começar, Progress troca os dele, e esta fase não escreve nos novos.
var _maps := Progress.maps

var _wind: AudioStreamPlayer
var _sample_taught := false
var _hint_time := 0.0
var _hint_done := 0.0

@onready var player: Player = $Player


func _ready() -> void:
	player.died.connect(_on_player_died)
	player.samples_gained.connect(_on_samples_gained)
	for node in find_children("*", "Node3D", true, false):
		if node is Encounter:
			node.player = player
			node.strength = foe_strength
			encounters.append(node)
		elif node is Interactable:
			interactables.append(node)
			if node is Pickup:
				node.used.connect(Tally.add_item.bind(Tally.kind_of(node)))
			if node is Bonfire:
				node.used.connect(_on_bonfire_used.bind(node))
			elif node is SampleCase:
				node.used.connect(_on_sample_case.bind(node))
			elif node is Pickup and node.relic:
				node.used.connect(_on_relic_found.bind(node))
		elif node.get_meta("zone", false):
			_zones[node.get_meta("label")] = node.get_meta("rect")
	_wind = AudioStreamPlayer.new()
	var wind := _wind
	wind.stream = Sfx.looped(ambience)
	wind.bus = Sfx.BUS
	wind.volume_db = -12.0
	add_child(wind)
	wind.play()
	map = StageMap.new(self, _bake_paths())
	start.call_deferred()


## Mapa dos caminhos livres, para os ghouls contornarem prédios. Portões ficam de fora, porque abrem.
func _bake_paths() -> NavigationMesh:
	var mesh := NavigationMesh.new()
	mesh.agent_radius = 0.5
	mesh.agent_height = 2.0
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	# Um por um, cada filho que é um corpo iria parar na origem da fase; pelo grupo, fica no lugar.
	mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	mesh.geometry_source_group_name = &"caminhos"
	for child in get_children():
		if child is not Gate and child is not Fighter and child is not Encounter:
			child.add_to_group(&"caminhos")
	var solids := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, solids, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, solids)
	var region := NavigationRegion3D.new()
	region.navigation_mesh = mesh
	add_child(region)
	return mesh


func start() -> void:
	_reset_encounters()
	Music.play(music)
	if hud:
		hud.show_controls = false
	enter_zone(stage_name, stage_subtitle)
	# A ponte troca esta dica pelas suas.
	if not StageMap.consulted:
		hint([["M", "ver o mapa", func() -> bool: return StageMap.consulted]], 14.0)


## Sair para o menu ou fechar o jogo não perde o que já foi visto.
func _exit_tree() -> void:
	_save_map()


func _save_map() -> void:
	_maps[scene_file_path] = map.memory()
	Progress.save_maps()


func _physics_process(delta: float) -> void:
	Progress.played += delta
	_update_hint(delta)
	_watch_zones()
	# Quem cai no rio não descobre nada.
	if player.global_position.y > -0.5:
		map.explore(to_local(player.global_position))
	nearby = null if busy else _find_nearby()
	if nearby and Input.is_action_just_pressed("stake"):
		nearby.use()


func _watch_zones() -> void:
	if busy or player.state == Player.State.DEAD:
		return
	var at := Vector2(player.global_position.x, player.global_position.z)
	for zone: String in _zones:
		if _zones[zone].has_point(at):
			_zones.erase(zone)
			enter_zone(zone)
			return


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
	_save_map()
	player.spawn_point = bonfire.global_position + Vector3(1.9, 0.1, 0)
	if not bonfire.lit:
		bonfire.ignite()
		notice("Fogueira acesa", "Se Matteo cair, volta para cá")
		return
	await _return_to_rest()
	_improve()


func _on_player_died() -> void:
	Progress.deaths += 1
	if hud:
		hud.clear_messages()
	busy = true
	_leave_samples()
	Music.stop(1.5)
	# O texto espera a queda terminar, para não cobrir o corpo.
	await get_tree().create_timer(1.2 if player.is_falling_to_death() else Player.DEATH_TIME, false, true).timeout
	if hud:
		hud.death_text = "Matteo caiu"
	await get_tree().create_timer(1.6, false, true).timeout
	_return_to_rest()


## Escurece, devolve vida, curas e munição, e traz os ghouls de volta.
func _return_to_rest() -> void:
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	if hud:
		hud.death_text = ""
	_reset_encounters()
	player.respawn()
	Music.play(music)
	await _fade(0.0)
	player.controls_enabled = true
	busy = false
	if is_instance_valid(lost_samples) and not lost_samples.visible:
		lost_samples.show()
		var left := tr("1 amostra ficou onde Matteo caiu")
		if lost_samples.amount > 1:
			left = tr("%d amostras ficaram onde Matteo caiu") % lost_samples.amount
		notice(left,
			"Morrer de novo antes de voltar lá as perde", "amostra", 5.0)


func _reset_encounters() -> void:
	for encounter in encounters:
		encounter.reset()


func _fade(to: float) -> void:
	if hud == null:
		return
	var tween := create_tween()
	tween.tween_property(hud, "fade", to, FADE_TIME)
	await tween.finished


# --- Passagens ---

func _on_shortcut(shortcut: Barrier) -> void:
	if shortcut.on_opening_side(player.global_position):
		shortcut.clear()
	else:
		_refuse("Não abre deste lado")


# --- Cenas ---

## Toca uma cena de StoryScene.SCENES, com o jogo parado, e volta quando ela acaba ou é pulada.
## Cada uma só toca uma vez por partida: na segunda tentativa, o chefe já vem lutando.
func show_scene(id: String, boss: Boss = null) -> void:
	if not Cutscene.enabled or Progress.seen_scenes.has(id) or player.state == Player.State.DEAD:
		return
	Progress.seen_scenes[id] = true
	var was_busy := busy
	busy = true
	var scene := StoryScene.new()
	scene.id = id
	scene.player = player
	scene.hud = hud
	scene.boss = boss
	add_child(scene)
	_wind.process_mode = Node.PROCESS_MODE_ALWAYS
	scene.play()
	await scene.finished
	_wind.process_mode = Node.PROCESS_MODE_INHERIT
	busy = was_busy


# --- Itens ---

## Para o jogo e mostra Matteo pegando ou vestindo um item (ver ItemScene.SCENES); volta quando a cena
## acaba ou é pulada. Mude o estado do jogador antes, e chame `notice` depois. Id sem cena só toca o som.
func show_item(id: String, pickup: Pickup = null) -> void:
	if not ItemScene.enabled or not ItemScene.SCENES.has(id):
		Sfx.play(player, "item")
		return
	# A armadura vem com a morte do último inimigo: espera a estaca ou o golpe terminar.
	while busy or player.state != Player.State.MOVE or not player.is_on_floor():
		if player.state == Player.State.DEAD:
			return
		await get_tree().physics_frame
	busy = true
	var scene := ItemScene.new()
	scene.id = id
	scene.player = player
	scene.hud = hud
	if pickup:
		scene.source = pickup.get_node("Item")
	add_child(scene)
	_wind.process_mode = Node.PROCESS_MODE_ALWAYS
	scene.play()
	await scene.finished
	_wind.process_mode = Node.PROCESS_MODE_INHERIT
	busy = false


func find_gun(id: String, pickup: Pickup, title: String, detail: String) -> void:
	player.guns_found.append(id)
	player.equip_gun(id)
	await show_item(id, pickup)
	notice(title, detail, id)
	hint([["F", "atirar", func() -> bool: return player.state == Player.State.SHOOT],
		["X", "trocar de arma de fogo", func() -> bool: return player.gun.id != id]], 25.0)


## Mais uma cura por descanso. Só o primeiro frasco tem cena.
func gain_vial(pickup: Pickup) -> void:
	var first := player.max_heals == Player.FIRST_HEALS
	player.max_heals += 1
	player.heals += 1
	if first:
		await show_item("frasco", pickup)
	else:
		Sfx.play(player, "cura_efeito")
	notice("Frasco", tr("Matteo agora leva %d curas") % player.max_heals, "frasco")


# --- Amostras ---

func _on_sample_case(found: SampleCase) -> void:
	player.samples += found.amount
	Sfx.play(player, "amostras_recuperadas")
	notice("Maleta de amostras", tr("%d amostras a mais") % found.amount, "amostra")



func _on_samples_gained() -> void:
	if not _sample_taught and player.samples == 1 and player.skills.values().max() == 0:
		notice("Amostra de ghoul", tr("%d melhoram uma habilidade na fogueira") % Player.SKILL_COST, "amostra")
	_sample_taught = true


## Como em Dark Souls: as amostras ficam onde Matteo morreu, e as de uma morte anterior se perdem.
func _leave_samples() -> void:
	if is_instance_valid(lost_samples):
		interactables.erase(lost_samples)
		lost_samples.queue_free()
		lost_samples = null
	if player.samples == 0:
		return
	var at := player.ground_point
	if player.is_falling_to_death():
		# Da beira do buraco para o chão firme mais próximo.
		var firm := NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, at)
		at = Vector3(firm.x, at.y, firm.z)
	lost_samples = SAMPLES.instantiate()
	lost_samples.amount = player.samples
	lost_samples.position = to_local(at)
	lost_samples.used.connect(_on_samples_recovered.bind(lost_samples))
	lost_samples.hide()
	add_child(lost_samples)
	interactables.append(lost_samples)
	player.samples = 0


func _on_samples_recovered(drop: SampleDrop) -> void:
	interactables.erase(drop)
	player.samples += drop.amount
	Sfx.play(player, "amostras_recuperadas")
	Fx.burst(self, drop.global_position + Vector3.UP * 0.3, Fx.BLOOD, 20, 3.0, Vector3.UP, 0.07, 0.8)
	notice("Amostras recuperadas", "", "amostra")
	drop.queue_free()
	lost_samples = null


## Depois do descanso, abre o painel de melhorias até o jogador sair dele.
func _improve() -> void:
	if hud == null:
		return
	busy = true
	player.controls_enabled = false
	hud.upgrades.open()
	await hud.upgrades.closed
	# A tecla que fechou o painel não pode virar esquiva.
	for i in 2:
		await get_tree().physics_frame
	player.controls_enabled = true
	busy = false


# --- Fogo grego, água benta e cruz ---

func _on_relic_found(item: Pickup) -> void:
	var first := item.relic not in player.relics_found
	player.gain_relic(item.relic)
	if has_method("show_item"):
		# A cena de pegar o item já toca o som.
		await call("show_item", item.relic, item)
	else:
		Sfx.play(player, "item")
	if item.relic == "cruz":
		notice("Cruz", "Três segundos na luz e o ghoul vira cinzas", "cruz")
		if first:
			hint([["V", "erguer a cruz", func() -> bool: return player.state == Player.State.CROSS]], 40.0)
	elif item.relic == "agua_benta":
		if first:
			notice("Água benta", "Fere todos na área. Descansar repõe", "agua_benta")
			hint([["B", "jogar água benta no cursor", func() -> bool: return player.state == Player.State.THROW]], 40.0)
		else:
			notice("Água benta", tr("Matteo agora leva %d") % player.max_waters, "agua_benta")
	elif first:
		notice("Fogo grego", "Derruba todos na área. Fere Matteo também", "fogo_grego")
		hint([["G", "jogar fogo grego no cursor", func() -> bool: return player.state == Player.State.THROW]], 40.0)
	else:
		notice("Fogo grego", tr("Matteo agora leva %d") % player.max_fires, "fogo_grego")


# --- Textos ---
# Escreva em português e ponha a tradução em translations/en.po. Texto com número: tr("... %d") % n.

## Nome grande na tela. Só ao entrar em uma zona nova; para o resto, use notice.
func enter_zone(zone_name: String, detail := "") -> void:
	if hud:
		hud.show_zone(zone_name, detail)


## Aviso pequeno, para item obtido ou acontecimento. Ver Hud.show_notice.
func notice(text: String, detail := "", icon := "", time := 3.5) -> void:
	if hud:
		hud.show_notice(text, detail, icon, time)


## Som seco e o motivo de algo não funcionar.
func _refuse(reason: String) -> void:
	Sfx.play(player, "clique_vazio")
	if hud and hud.current_notice() != reason:
		notice(reason, "", "", 2.0)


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
