extends SceneTree
## O percurso completo, pelas áreas novas, é do partida_test; aqui ficam trancas, atalhos e itens.
## Percorre a fase da cidade do início à porta do hospital com entradas simuladas.
## godot --headless --path . --fixed-fps 60 -s tests/cidade_test.gd
## Com -- --part=caminho, progresso ou luta, roda só uma parte (podem ir em paralelo).
## Com -- --shots=pasta (e sem --headless), só salva imagens; --only=nome escolhe uma.

const TO_AXE: Array[Vector3] = [Vector3(0, 0, -8), Vector3(0, 0, -24), Vector3(0.5, 0, -32.5), Vector3(11.5, 0, -33), Vector3(11.5, 0, -50),
	Vector3(11, 0, -60), Vector3(-12, 0, -64), Vector3(-30, 0, -64), Vector3(-36, 0, -66), Vector3(-35.5, 0, -96),
	Vector3(-33.8, 0, -101), Vector3(-33.8, 0, -105), Vector3(-35, 0, -109.5), Vector3(-33.8, 0, -114.5), Vector3(-34.8, 0, -117.3)]
const AXE_TO_GATE: Array[Vector3] = [Vector3(-33.8, 0, -114.5), Vector3(-35, 0, -109.5), Vector3(-33.8, 0, -105), Vector3(-33.8, 0, -101), Vector3(-13, 0, -101), Vector3(-13, 0, -85.6)]
const TO_HOSPITAL: Array[Vector3] = [Vector3(17, 0, -90), Vector3(15.5, 0, -99), Vector3(15.5, 0, -102), Vector3(17, 0, -113), Vector3(17, 0, -130.5)]

var failures := 0
var shots := ""
var only := ""
var part := ""
var main: Node
var stage: City
var player: Player


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd cuida delas
	Progress.save_path = "user://teste_cidade.save"
	seed(5)
	main = load("res://scenes/cidade.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	stage = main.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	await _wait(5)
	if shots:
		await _take_shots()
		quit()
		return
	if part in ["", "caminho"]:
		await _test_route()
	if part in ["", "progresso"]:
		await _test_state()
	if part in ["", "luta"]:
		await _test_fights()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## A fase inteira andando, sem inimigos: chave, atalhos e portões na ordem certa.
func _test_route() -> void:
	_check(player.melee_found == ["sabre"] and player.gun.id == "flintlock" and player.armor == 1, "aberta direto, começa com o que se ganha na ponte")
	_check(not stage.in_combat(), "ghouls dormem no começo")
	for encounter in stage.encounters:
		encounter.process_mode = Node.PROCESS_MODE_DISABLED
	for ghoul: Ghoul in get_nodes_in_group("ghouls"):
		ghoul.collision_layer = 0

	await _walk_all(TO_AXE.slice(0, 6), "do largo à praça")
	await _walk_all([Vector3(17, 0, -81)], "praça até o portão do hospital")
	await _press("stake")
	_check(not stage.get_node("FechoPortaoHospital").opened, "portão do hospital pede a chave")
	await _walk_all([Vector3(21, 0, -76)], "até as tábuas")
	await _press("stake")
	_check(not stage.get_node("FechoTabuas").opened, "tábuas pedem o machado")
	await _walk_all([Vector3(8, 0, -72), Vector3(-9, 0, -76), Vector3(-13, 0, -81.5)], "até o atalho do cemitério")
	await _press("stake")
	_check(not stage.get_node("FechoAtalhoCemiterio").opened, "atalho não abre pelo lado da praça")
	await _teleport(Vector3(-34.8, 0.1, -117.3))
	await _wait(5)
	await _press("stake")
	_check("machado" in player.melee_found and player.weapon.id == "machado", "machado achado")
	await _walk_all(AXE_TO_GATE, "cemitério até o atalho")
	await _press("stake")
	_check(stage.get_node("FechoAtalhoCemiterio").opened, "atalho abre por dentro")
	await _wait(160)
	await _walk_all([Vector3(-13, 0, -79), Vector3(-9, 0, -76), Vector3(8, 0, -72), Vector3(23, 0, -76)], "de volta à praça")
	player.stamina = 0.0
	await _press("stake")
	await _wait(120)
	_check(stage.get_node("FechoTabuas").opened, "machado quebra as tábuas, mesmo sem fôlego")
	await _teleport(Vector3(48.0, 0.1, -76.9))
	await _wait(5)
	await _press("stake")
	_check("bacamarte" in player.guns_found and player.gun.id == "bacamarte", "bacamarte achado")
	await _teleport(stage.get_node("Chave").global_position + Vector3(-1.2, 0.1, 1.2))
	await _wait(5)
	await _press("stake")
	_check(stage.has_key, "chave achada")
	await _teleport(Vector3(40, 0.1, -62))
	await _walk_all([Vector3(28, 0, -62)], "até o atalho do mercado")
	await _press("stake")
	_check(stage.get_node("FechoAtalhoMercado").opened, "atalho do mercado abre por dentro")
	await _wait(160)
	await _walk_all([Vector3(21, 0, -62), Vector3(19, 0, -72), Vector3(17, 0, -81.2)], "de volta ao portão")
	await _press("stake")
	_check(stage.get_node("FechoPortaoHospital").opened, "chave abre o portão do hospital")
	await _wait(160)
	await _walk_all(TO_HOSPITAL, "rua do hospital até a porta")
	await _press("stake")
	_check(not stage.finished, "a porta espera a derrota do chefe")
	stage.get_node("Encontros/Linden").process_mode = Node.PROCESS_MODE_INHERIT
	await _defeat(stage.get_node("Encontros/Linden"))
	await _press("stake")
	for i in 120:
		await physics_frame
		if current_scene:
			break
	_check(current_scene and current_scene.name == "Hospital", "a porta leva ao hospital")
	var hospital: Stage = current_scene.get_node("WorldView/World")
	_check("bacamarte" in hospital.player.guns_found and "machado" in hospital.player.melee_found, "as armas vão junto")
	Progress.clear()


func _test_state() -> void:
	var bonfire: Node3D = stage.get_node("Fogueira")
	await _teleport(bonfire.global_position + Vector3(1.9, 0.1, 0))
	await _wait(5)
	await _press("stake")
	_check(bonfire.lit, "fogueira da praça acende")

	# Fugir para longe: os ghouls desistem e voltam ao lugar.
	var square: Encounter = stage.get_node("Encontros/Praca")
	square.wake()
	await _teleport(Vector3(0, 0.1, 2))
	for ghoul in square.ghouls:
		ghoul.process_mode = Node.PROCESS_MODE_DISABLED
	await _defeat_one(square)
	await _wait(200)
	_check(not square.awake and square.ghouls.size() == 2, "longe de Matteo, os que sobraram voltam a dormir")

	# Parede no meio: perto, mas do outro lado da casa.
	square.wake_distance = 40.0
	await _teleport(Vector3(0, 0.1, -22))
	await _wait(10)
	_check(not square.awake, "ghoul não desperta através das casas")

	# Perseguição em volta de um quarteirão.
	var alley: Encounter = stage.get_node("Encontros/Beco")
	await _teleport(Vector3(-36, 0.1, -72))
	alley.wake()
	var chaser := alley.ghouls[0]
	for i in 420:
		player.health = 100.0
		await physics_frame
		if chaser.flat_to(player.global_position).length() < 4.0:
			break
	_check(chaser.flat_to(player.global_position).length() < 4.0, "ghoul contorna a esquina até Matteo")

	var vial: Node3D = stage.get_node("Frasco")
	await _teleport(vial.global_position + Vector3(-1, 0.1, 0.6))
	# Ele pode ter acabado de levar um golpe de quem o perseguia.
	await _wait(40)
	await _press("stake")
	_check(player.max_heals == 4, "frasco aumenta as curas")
	player.armor = 1
	player.max_heals = 5
	Progress.keep(player)
	player.max_heals = 3
	_check(Progress.restore(player) and player.max_heals == 5, "progresso passa de uma fase para a outra")
	Progress.clear()

	player.controls_enabled = true
	player._invulnerable = 0.0
	player.health = 1.0
	player._enter(Player.State.MOVE)
	player.take_hit(chaser, GhoulMoves.ATTACKS.swipe)
	_check(player.state == Player.State.DEAD, "Matteo cai")
	for i in 420:
		await _wait(1)
		if player.state == Player.State.MOVE:
			break
	_check(player.state == Player.State.MOVE and player.flat_to(bonfire.global_position).length() < 2.5, "volta na fogueira da praça")


## Robô: luta de verdade contra cada grupo, para achar quem fique preso no cenário.
func _test_fights() -> void:
	var places := {"Karlova": Vector3(0, 0.1, -20), "Esquina": Vector3(12, 0.1, -37), "Praca": Vector3(6, 0.1, -58), "Beco": Vector3(-20, 0.1, -64),
		"BecoNorte": Vector3(-36, 0.1, -69), "Frasco": Vector3(-34, 0.1, -82), "Cemiterio": Vector3(-30, 0.1, -101), "Viela": Vector3(27, 0.1, -76),
		"Mercado": Vector3(39, 0.1, -76), "Emboscada": Vector3(52, 0.1, -64), "RuaHospital": Vector3(17, 0.1, -88)}
	for name: String in places:
		var group: Encounter = stage.get_node("Encontros/" + name)
		await _teleport(places[name])
		if group.ambush:
			group.wake()
		var left := await _fight(group)
		_check(left == 0, "robô vence o grupo %s%s" % [name, "" if left == 0 else " (sobrou em %s)" % group.ghouls[0].global_position])


func _take_shots() -> void:
	RenderingServer.render_loop_enabled = false
	for encounter in stage.encounters:
		encounter.wake_distance = 0.0
	await _shot("zona", Vector3(0, 0.1, 1), 60)
	await _wait(200)
	for shot: Array in [["largo", 0, 0], ["karlova", 0, -23], ["esquina", 11.5, -38], ["praca_sul", 11, -60], ["praca_norte", -1, -79.5], ["coluna", 8, -62], ["relogio", -13, -74],
			["beco", -23, -64], ["beco_norte", -36, -82], ["frasco", -28.5, -82], ["cemiterio", -28, -104], ["machado", -33, -116], ["atalho", -13, -87],
			["tabuas", 21, -76], ["viela", 30, -76], ["bacamarte", 48, -75.5], ["chave", 52.5, -63.5], ["portao", 17, -79.5],
			["rua_hospital", 17, -97], ["patio", 17, -119], ["hospital", 15, -130], ["guardas", 21, -79]]:
		if only in ["", shot[0]]:
			await _shot(shot[0], Vector3(shot[1], 0.1, shot[2]), 20)
	if only in ["", "avisos"]:
		await _teleport(Vector3(-34.8, 0.1, -117.3))
		await _wait(5)
		await _press("stake")
		await _shot("avisos", Vector3(-34.8, 0.1, -117.3), 5)


func _shot(name: String, at: Vector3, frames: int) -> void:
	await _teleport(at)
	player.cursor = at + Vector3(0, 0, -4)
	await _wait(frames)
	RenderingServer.render_loop_enabled = true
	await _wait(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


func _walk_all(points: Array, label: String) -> void:
	for point: Vector3 in points:
		if not await _walk_to(point):
			_check(false, "%s (parou em %s indo a %s)" % [label, player.global_position, point])
			await _teleport(point + Vector3.UP * 0.1)
			return
	_check(true, label)


func _defeat_one(encounter: Encounter) -> void:
	encounter.ghouls[0].process_mode = Node.PROCESS_MODE_INHERIT
	encounter.ghouls[0].stake()
	await _wait(80)


func _defeat(encounter: Encounter) -> void:
	for ghoul in encounter.ghouls.duplicate():
		if ghoul is Boss:
			# A estaca sozinha não mata chefe.
			ghoul.health = 1.0
		ghoul.stake()
	await _wait(160 if encounter.boss else 80)


## Devolve quantos ghouls sobraram.
func _fight(encounter: Encounter) -> int:
	for i in 60 * 90:
		if encounter.ghouls.is_empty():
			break
		player.health = 100.0
		player.stamina = 100.0
		if player.stake_candidate():
			if i % 10 == 0:
				Input.action_press("stake")
			elif i % 10 == 2:
				Input.action_release("stake")
			_steer(Vector3.ZERO)
		else:
			var near: Ghoul = encounter.ghouls[0]
			for ghoul in encounter.ghouls:
				if player.flat_to(ghoul.stake_point()).length() < player.flat_to(near.stake_point()).length():
					near = ghoul
			var away := player.flat_to(near.stake_point())
			player.cursor = near.global_position
			_steer(away.normalized() if away.length() > 1.6 else Vector3.ZERO)
			if i % 25 == 0 and near.is_active() and away.length() < 2.2:
				Input.action_press("attack")
			elif i % 25 == 2:
				Input.action_release("attack")
		await physics_frame
	_steer(Vector3.ZERO)
	for action: String in ["attack", "stake"]:
		Input.action_release(action)
	return encounter.ghouls.size()


func _walk_to(point: Vector3) -> bool:
	var frames := 60 + int(player.flat_to(point).length() * 20.0)
	for i in frames:
		var offset := player.flat_to(point)
		if offset.length() < 0.5:
			break
		_steer(offset.normalized())
		await physics_frame
	_steer(Vector3.ZERO)
	return player.flat_to(point).length() < 0.6


## Aperta as teclas de andar para ir numa direção do mundo.
func _steer(direction: Vector3) -> void:
	var wish := direction.rotated(Vector3.UP, -player.camera_rig.rotation.y)
	for pair: Array in [["move_left", -wish.x], ["move_right", wish.x], ["move_forward", -wish.z], ["move_back", wish.z]]:
		if pair[1] > 0.02:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _teleport(to: Vector3) -> void:
	player.global_position = to
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	player.camera_rig.snap_to_target()
	await physics_frame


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
