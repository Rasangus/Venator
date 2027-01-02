extends SceneTree
## Robô que joga uma fase inteira: acha o caminho, luta com todos os grupos, usa portões e itens na ordem, vence o chefe e sai.
## Mede a duração e acusa onde ele fica preso. Não morre: a vida volta a cada golpe, e o dano levado é somado.
## godot --headless --path . --fixed-fps 60 -s tests/partida_test.gd -- --fase=ponte|cidade|hospital|floresta|mansao
## --semente=N: outro acaso. --pontos=N: melhorias com que ele chega à fase, divididas entre as quatro habilidades. --direto: só o caminho principal. --chefe: só a luta com o chefe.

const PHASES := {
	"ponte": [Progress.BRIDGE, ["Sobretudo", "Flintlock", "Chave", "Passagens/PortaoIlha", "Passagens/AtalhoPonte"], Vector3(0, 0, -137)],
	"cidade": [Progress.CITY, ["Machado", "Passagens/AtalhoCemiterio", "Passagens/Tabuas", "Bacamarte", "Passagens/AtalhoMercado", "Chave",
		"Passagens/AtalhoArmazem", "Passagens/PortaoHospital", "*", "EntradaHospital"], Vector3.ZERO],
	"hospital": [Progress.HOSPITAL, ["ChaveDiretor", "Passagens/AtalhoDiretor", "Revolver", "Besta", "Chave", "Passagens/AtalhoLavanderia",
		"Passagens/Atalho", "*", "Passagens/PortaoPatio"], Vector3(0, 0, -74.5)],
	"floresta": [Progress.FOREST, ["Fetiches/Charco", "Passagens/AtalhoOeste", "Fetiches/Serraria", "Fetiches/Capela", "Passagens/AtalhoLeste", "*"],
		Vector3(0, 0, -137)],
	"mansao": [Progress.MANSION, ["Claymore", "!Recepcao", "Mosquete", "BrasaoAposentos", "Passagens/AtalhoAposentos", "Passagens/AtalhoSaguao", "BrasaoCapela",
		"Passagens/AtalhoCapela", "Passagens/AtalhoCripta", "*", "Passagens/PortaSalao"], Vector3(0, 0, -100)],
}
const CELL := 0.5
## Ponto dado e habilidade, em rodízio.
const SKILLS := ["forca", "vida", "agilidade", "vigor"]

var failures := 0
var stage: Stage
var player: Player
var grid := AStarGrid2D.new()
var clock := {"andar": 0.0, "grupos": 0.0, "chefe": 0.0}
var damage := 0.0
var hits := 0
var kills := 0
var samples := 0
var skip_optional := false
var points := 0
var luck := 7
var boss_only := false
var _spent := 0
var _bosses: Array[Encounter] = []


func _initialize() -> void:
	_run()


func _run() -> void:
	var phase := "ponte"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fase="):
			phase = arg.trim_prefix("--fase=")
		elif arg.begins_with("--pontos="):
			points = int(arg.trim_prefix("--pontos="))
		elif arg.begins_with("--semente="):
			luck = int(arg.trim_prefix("--semente="))
		skip_optional = skip_optional or arg == "--direto"
		boss_only = boss_only or arg == "--chefe"
	seed(luck)
	ItemScene.enabled = false
	Progress.save_path = "user://teste_partida_%s.save" % phase
	Progress.clear()
	change_scene_to_file(PHASES[phase][0])
	await _wait(5)
	stage = current_scene.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	for i in points:
		player.skills[SKILLS[i % 4]] += 1
	player.apply_skills()
	for encounter in stage.encounters:
		if encounter.boss:
			_bosses.append(encounter)
		else:
			encounter.cleared.connect(func() -> void: kills += encounter.find_children("*", "Marker3D", false, false).size())
	physics_frame.connect(_heal)
	_build_grid()
	var started := Progress.played
	for goal: String in [] if boss_only else PHASES[phase][1]:
		if goal == "*":
			if not skip_optional:
				await _clear_rest()
		elif goal.begins_with("!"):
			await _fight(stage.get_node("Encontros/" + goal.trim_prefix("!")))
			await _wait(200)
			_build_grid()
		else:
			await _use(goal)
	if phase == "ponte" and not boss_only and not skip_optional:
		await _clear_rest()
	# Na cidade, o caminho até a porta já passa pelo chefe, e a porta troca a fase.
	for boss in _bosses if phase != "cidade" or boss_only else []:
		var den: Vector3 = boss.get_child(0).global_position
		if phase == "ponte":
			den.x = 0.0 # a Matriarca fica do lado de fora da ponte
		if boss_only:
			player.global_position = den + Vector3(0, 0.1, 8)
		await _go(den + Vector3(0, 0, 6.5))
		await _fight(boss)
		await _wait(150)
	if boss_only:
		print("       chefe: %.0f s, %d golpes levados, %.1f barras de vida" % [clock["chefe"], hits, damage])
		quit()
		return
	if PHASES[phase][2] != Vector3.ZERO:
		await _wait(150)
		_build_grid()
		if phase == "ponte":
			# A grade acaba no portão; dali em diante é reto.
			await _go(Vector3(0, 0, -132))
			_steer(Vector3.FORWARD)
			await _wait(90)
			_steer(Vector3.ZERO)
		else:
			await _go(PHASES[phase][2])
	await _wait(30)
	_check(not is_instance_valid(stage) or stage.finished, "%s chega ao fim" % phase)
	print("       %s: %.0f s (andar %.0f, grupos %.0f, chefe %.0f); %d vencidos; %d golpes levados, %.1f barras de vida; amostras na fase: %d, pontos no fim: %d" % [
		phase, Progress.played - started, clock["andar"], clock["grupos"], clock["chefe"], kills, hits, damage, samples, points + _spent])
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## Visita todos os grupos que sobraram e os itens opcionais, sempre o mais perto.
func _clear_rest() -> void:
	while true:
		var best: Node3D
		var away := INF
		for thing: Node3D in stage.encounters + stage.interactables:
			if (thing is Encounter and thing.boss) or thing.has_meta("visto") or (thing is Encounter and (thing.defeated or thing.ghouls.is_empty() or thing.ambush)) \
					or (thing is Interactable and (not thing is Pickup or not thing.enabled)):
				continue
			var path := _path_to(_spot(thing))
			if path.is_empty():
				_check(false, "%s não pode ser alcançado" % thing.name)
				thing.set_meta("visto", true)
			elif path.size() < away:
				away = path.size()
				best = thing
		if best == null:
			return
		best.set_meta("visto", true)
		if best is Encounter:
			await _go(_spot(best), 5.0)
			await _fight(best)
		else:
			await _use(str(stage.get_path_to(best)))


func _spot(thing: Node3D) -> Vector3:
	return thing.get_child(0).global_position if thing is Encounter else thing.global_position


func _use(goal: String) -> void:
	var closed := goal.ends_with("?")
	var thing: Interactable = stage.get_node(goal.trim_suffix("?"))
	# O ponto de onde dá para usar, com o caminho mais curto.
	var from := thing.global_position
	var shortest := INF
	for i in 24:
		for reach: float in [thing.radius * 0.45, thing.radius * 0.65, thing.radius * 0.85]:
			var at := thing.global_position + Vector3(0, 0, reach).rotated(Vector3.UP, TAU * i / 24)
			if thing is Barrier and thing.one_way and not thing.on_opening_side(at):
				continue
			var cell := _cell(at)
			if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell):
				var path := grid.get_point_path(_free(_cell(player.global_position)), cell)
				if not path.is_empty() and path.size() < shortest:
					shortest = path.size()
					from = at
	if not await _go(from, 0.35):
		return
	for i in 90:
		if stage.nearby == thing or not thing.enabled:
			break
		await _wait(1)
	if stage.nearby != thing and thing.enabled:
		_check(false, "%s não responde de %s" % [goal, player.global_position])
		return
	await _press("stake")
	await _wait(5)
	if thing is Barrier and not closed:
		await _wait(200)
		_check(thing.blocker.opened, "%s abre" % goal)
		_build_grid()


func _build_grid() -> void:
	var size := 400
	grid.region = Rect2i(-size / 2, -size, size, size + 60)
	grid.cell_size = Vector2.ONE * CELL
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var space := stage.get_world_3d().direct_space_state
	var body := CapsuleShape3D.new()
	body.radius = 0.42
	body.height = 1.5
	var fits := PhysicsShapeQueryParameters3D.new()
	fits.shape = body
	fits.collision_mask = 1
	grid.fill_solid_region(grid.region)
	for area in stage.get_node("Areas").get_children():
		var rect: Rect2 = area.get_meta("rect").grow(1.0)
		for x in range(floori(rect.position.x / CELL), ceili(rect.end.x / CELL)):
			for z in range(floori(rect.position.y / CELL), ceili(rect.end.y / CELL)):
				var at := Vector3(x * CELL, 1.05, z * CELL)
				fits.transform.origin = at
				var floored := not space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + Vector3.DOWN * 2, 1)).is_empty()
				if floored and grid.is_in_bounds(x, z):
					grid.set_point_solid(Vector2i(x, z), not space.intersect_shape(fits, 1).is_empty())


func _cell(at: Vector3) -> Vector2i:
	return Vector2i(roundi(at.x / CELL), roundi(at.z / CELL))


## O chão livre mais perto.
func _free(cell: Vector2i) -> Vector2i:
	for ring in 9:
		for x in range(-ring, ring + 1):
			for z in range(-ring, ring + 1):
				var near := cell + Vector2i(x, z)
				if maxi(absi(x), absi(z)) == ring and grid.is_in_boundsv(near) and not grid.is_point_solid(near):
					return near
	return cell


func _path_to(at: Vector3) -> PackedVector2Array:
	return grid.get_point_path(_free(_cell(player.global_position)), _free(_cell(at)))


## Vai até lá, lutando com quem despertar.
func _go(to: Vector3, reach := 0.6) -> bool:
	var stuck := 0.0
	var best := INF
	while is_instance_valid(stage) and not stage.finished:
		for encounter in stage.encounters:
			if encounter.awake:
				await _fight(encounter)
				best = INF
		if player.flat_to(to).length() < reach or (stage.busy and stage.finished):
			break
		var path := _path_to(to)
		if path.is_empty():
			_check(false, "sem caminho de %s a %s" % [player.global_position, to])
			return false
		if path.size() <= 1 and player.flat_to(to).length() < 1.0:
			break
		var next := path[mini(3, path.size() - 1)]
		# Curvas fechadas: segue a grade de perto.
		for k in range(1, mini(4, path.size())):
			if absf(path[k].x - path[0].x) > 0.1 and absf(path[k].y - path[0].y) > 0.1:
				next = path[maxi(k - 1, 1)]
				break
		for i in 6:
			# Um ghoul de tocaia pode estar bem no caminho: contorna.
			_steer(player.flat_to(Vector3(next.x, 0, next.y)).normalized().rotated(Vector3.UP, 1.3 if stuck > 15 else 0.0))
			await _tick("andar")
		stuck = 0.0 if path.size() < best else stuck + 1.0
		best = minf(best, path.size())
		if stuck > 60:
			_check(false, "preso em %s indo a %s" % [player.global_position, to])
			player.global_position = to
			_steer(Vector3.ZERO)
			return false
	_steer(Vector3.ZERO)
	return true


func _fight(encounter: Encounter) -> void:
	encounter.wake()
	var key := "chefe" if encounter.boss else "grupos"
	var frame := 0
	while not encounter.ghouls.is_empty() and not (encounter.boss and encounter.defeated):
		frame += 1
		if frame > 60 * (400 if encounter.boss else 100):
			_check(false, "grupo %s não acaba; sobrou %s em %s, Matteo em %s" % [encounter.name, encounter.ghouls[0].scene_file_path, encounter.ghouls[0].global_position, player.global_position])
			for ghoul in encounter.ghouls.duplicate():
				ghoul.stake()
			break
		var near: Ghoul = encounter.ghouls[0]
		for ghoul: Ghoul in encounter.ghouls + encounter.minions:
			if player.flat_to(_part(ghoul)).length() - ghoul.girth < player.flat_to(_part(near)).length() - near.girth:
				near = ghoul
		var away := player.flat_to(_part(near))
		# Corpo largo: a distância conta da beira dele.
		away = away.normalized() * maxf(0.01, away.length() - (near.girth if near.is_active() and near.state != Ghoul.State.BROKEN else 0.0))
		player.cursor = _part(near)
		var aim := away.normalized()
		if away.length() > 2.5 and frame % 6 == 1:
			var path := _path_to(_part(near))
			if path.size() > 2:
				set_meta("rumo", path[2])
		if away.length() > 2.5 and has_meta("rumo"):
			var step: Vector2 = get_meta("rumo")
			aim = player.flat_to(Vector3(step.x, 0, step.y)).normalized()
		if player.stake_candidate():
			_hold("stake", frame % 10 == 0)
			_steer(Vector3.ZERO)
		else:
			Input.action_release("stake")
			_steer(aim if away.length() > 1.6 else Vector3.ZERO)
			_hold("attack", frame % 25 < 2 and near.is_active() and away.length() < 2.3)
		await _tick(key)
	_steer(Vector3.ZERO)
	for action: String in ["attack", "stake"]:
		Input.action_release(action)
	# Cinco amostras, um ponto.
	while player.samples >= Player.SKILL_COST:
		player.samples -= Player.SKILL_COST
		player.skills[SKILLS[(points + _spent) % 4]] += 1
		_spent += 1
		player.apply_skills()


## Onde bater ou cravar a estaca.
func _part(ghoul: Ghoul) -> Vector3:
	return ghoul.stake_point() if ghoul.state in [Ghoul.State.BROKEN, Ghoul.State.DOWN] else ghoul.touch_point(player.global_position)


func _heal() -> void:
	if not is_instance_valid(player) or player.state == Player.State.DEAD:
		return
	samples = player.samples + _spent * Player.SKILL_COST
	if player.health < player.max_health:
		hits += 1
		damage += 1.0 - player.health / player.max_health
		player.health = player.max_health
	player.stamina = maxf(player.stamina, 30.0)


func _tick(key: String) -> void:
	clock[key] += 1.0 / 60.0
	await physics_frame


func _hold(action: String, down: bool) -> void:
	if down:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _steer(direction: Vector3) -> void:
	# A fase já foi trocada pela seguinte.
	if not is_instance_valid(player):
		return
	var wish := direction.rotated(Vector3.UP, -player.camera_rig.rotation.y)
	for pair: Array in [["move_left", -wish.x], ["move_right", wish.x], ["move_forward", -wish.z], ["move_back", wish.z]]:
		if pair[1] > 0.02:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _press(action: String) -> void:
	Input.action_press(action)
	await _wait(2)
	Input.action_release(action)
	await _wait(2)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
