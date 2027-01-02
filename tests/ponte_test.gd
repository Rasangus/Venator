extends SceneTree
## Percorre a fase da Ponte Carlos do início ao fim com entradas simuladas.
## godot --headless --path . --fixed-fps 60 -s tests/ponte_test.gd
## Com -- --part=caminho, progresso ou luta, roda só uma parte (podem ir em paralelo).
## Com -- --shots=pasta (e sem --headless), só salva imagens da fase; com --avisos, só as dos avisos na tela; com --only=a,b, só essas.

const PATH: Array[Vector3] = [Vector3(0, 0, -12), Vector3(-1.8, 0, -24), Vector3(-1.8, 0, -36), Vector3(0.5, 0, -46),
	Vector3(0.5, 0, -62), Vector3(0, 0, -70), Vector3(2.8, 0, -82), Vector3(2.8, 0, -95), Vector3(-0.6, 0, -103),
	Vector3(0.3, 0, -112), Vector3(0, 0, -128)]

var failures := 0
var shots := ""
var part := ""
var only_messages := false
var only := ""
var main: Node
var stage: Bridge
var player: Player


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
		elif arg == "--avisos":
			only_messages = true
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd cuida delas
	Progress.save_path = "user://teste_ponte.save"
	seed(5)
	main = load("res://scenes/ponte.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	stage = main.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	await _wait(3)
	if shots:
		await _take_shots()
		quit()
		return

	if part in ["", "caminho"]:
		await _test_path()
	if part in ["", "progresso"]:
		await _test_progress()
	if part in ["", "luta"]:
		await _test_fights()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_path() -> void:
	_check(player.melee_found == ["sabre"] and player.gun == null and player.armor == 0, "começa só com o sabre, sem sobretudo")
	var ghouls := get_nodes_in_group("ghouls").size()
	_check(ghouls == stage.find_children("*", "Marker3D").filter(func(marker: Node) -> bool: return marker.get_parent() is Encounter).size() and ghouls > 20, "todos os ghouls da fase (%d)" % ghouls)
	_check(not main.hud.hints.is_empty(), "dica de movimento aparece")
	await _wait(120)
	_check(not stage.in_combat(), "ghouls dormem até Matteo chegar perto")

	# O caminho todo, sem inimigos.
	var held := stage.encounters
	for encounter in held:
		encounter.process_mode = Node.PROCESS_MODE_DISABLED
	for ghoul: Ghoul in get_nodes_in_group("ghouls"):
		ghoul.collision_layer = 0
	stage._boss.defeated = true
	var reached := true
	for point in PATH.slice(0, 4):
		reached = reached and await _walk_to(point)
	_check(reached, "caminho livre do início ao desabamento (z %.1f)" % player.global_position.z)
	await _teleport(PATH[6] + Vector3(0, 0.1, 0))
	for point in PATH.slice(7):
		reached = reached and await _walk_to(point)
	_check(reached, "caminho livre da volta da ilha ao portão (z %.1f)" % player.global_position.z)
	await _walk_to(Vector3(0, 0, -140), 180)
	_check(player.global_position.z > -131.0, "portão fechado segura Matteo (z %.1f)" % player.global_position.z)
	await _teleport(Vector3(2.8, 0.1, -89))
	await _walk_to(Vector3(-4, 0, -89), 120)
	_check(player.state == Player.State.DEAD and player.global_position.y < -4.0 and not player.model.visible, "cair no buraco mata Matteo no rio")
	await _wait(420)
	_check(player.state != Player.State.DEAD and player.model.visible and player.health == player.max_health
		and player.global_position.distance_to(player.spawn_point) < 1.0, "volta ao ponto de descanso depois da queda")
	await _teleport(Vector3(2.8, 0.1, -78))
	stage._boss.defeated = false
	for encounter in held:
		encounter.process_mode = Node.PROCESS_MODE_INHERIT
	stage._reset_encounters()
	await _wait(3)
	var lost: Ghoul = stage.get_node("Encontros/Alvo").ghouls[0]
	lost.global_position = Vector3(-3, -5.5, -89)
	await _wait(90)
	_check(not lost.visible and stage.get_node("Encontros/Alvo").ghouls.is_empty(), "ghoul que cai no rio conta como vencido")


func _test_progress() -> void:
	var first: Encounter = stage.get_node("Encontros/Primeiro")
	var carriage: Encounter = stage.get_node("Encontros/Carruagem")
	await _teleport(Vector3(-1, 0.1, -10.5))
	await _wait(5)
	_check(first.awake and not carriage.awake, "só o primeiro ghoul desperta")
	await _defeat(first)
	_check(player.armor == 0, "ghouls não dão o sobretudo")
	await _teleport(Vector3(-2, 0.1, -26))
	await _wait(5)
	await _defeat(carriage)
	await _teleport(stage.get_node("Sobretudo").global_position + Vector3(1.1, 0.1, 0))
	await _wait(5)
	await _press("stake")
	await _wait(5)
	_check(main.hud._notices.any(func(notice: Dictionary) -> bool: return notice.text == "Sobretudo"), "item obtido sai em aviso pequeno")
	_check(player.armor == 1, "sobretudo ao lado da primeira fogueira")

	await _teleport(Vector3(-0.5, 0.1, -46))
	await _wait(5)
	_check(stage.nearby is Bonfire, "fogueira pode ser usada")
	await _press("stake")
	_check(stage.get_node("Fogueira").lit and player.global_position.z < -44.0, "E acende a fogueira")
	await _wait(5)
	player.health = 30.0
	player.heals = 0
	var total := stage.find_children("*", "Marker3D").filter(func(marker: Node) -> bool: return marker.get_parent() is Encounter).size()
	await _press("stake")
	await _wait(175)
	_check(player.health == 100.0 and player.heals == 3 and get_nodes_in_group("ghouls").size() == total,
		"descansar cura e traz os ghouls de volta")
	await _press("dodge")
	await _wait(5)
	_check(not stage.busy, "Espaço fecha o painel de melhorias")

	var flintlock: Node3D = stage.get_node("Flintlock")
	await _teleport(flintlock.global_position + Vector3(1, 0.1, 0))
	await _wait(5)
	await _press("stake")
	_check(player.gun and player.gun.id == "flintlock" and not flintlock.enabled, "flintlock achada no corpo")
	player.cursor = Vector3(0.8, 0, -78)
	await _teleport(Vector3(0.8, 0.1, -66))
	var target: Encounter = stage.get_node("Encontros/Alvo")
	_check(not target.awake, "dá para mirar no ghoul antes que ele desperte")
	await _press("shoot")
	await _wait(30)
	_check(target.awake and player.gun.ammo == 0, "tiro acerta e desperta o ghoul")
	_check(main.hud.hints.size() == 3, "dica da recarga depois do tiro")

	player._invulnerable = 0.0
	player.health = 1.0
	player.take_hit(target.ghouls[0], GhoulMoves.ATTACKS.swipe)
	_check(player.state == Player.State.DEAD and main.hud.death_text == "", "Matteo cai, e o texto espera")
	await _wait(135)
	_check(main.hud.death_text != "", "texto da morte depois da queda")
	await _wait(230)
	_check(main.hud.death_text == "", "texto da morte some")
	_check(player.state == Player.State.MOVE and player.global_position.distance_to(stage.get_node("Fogueira").global_position) < 2.5,
		"volta na fogueira")
	_check(player.gun != null and player.armor == 1 and not target.awake, "armas e sobretudo ficam; ghouls voltam a dormir")


func _test_fights() -> void:
	# Robô: luta de verdade contra um grupo, para achar quem fique preso no cenário.
	for name: String in ["Alvo", "Passagem"]:
		var group: Encounter = stage.get_node("Encontros/" + name)
		await _teleport({"Alvo": Vector3(0, 0.1, -71), "Passagem": Vector3(2.8, 0.1, -90)}[name])
		var left := await _fight(group)
		_check(left == 0, "robô vence o grupo %s" % name)
	# A luta com a Matriarca está em tests/matriarca_test.gd; aqui, só o que vem depois dela.
	await _teleport(Vector3(0, 0.1, -113))
	await _wait(5)
	_check(stage._boss.awake and not stage.get_node("Nevoa").opened and not stage.get_node("PortaoCidade").opened, "a Matriarca desperta e a névoa fecha")
	stage._boss.ghouls[0].health = 0.0
	stage._boss.ghouls[0]._fall()
	await _wait(200)
	_check(stage.get_node("PortaoCidade").opened and stage.get_node("Nevoa").opened, "portão abre ao vencer a Matriarca")
	await _wait(160)
	await _walk_to(Vector3(0, 0, -128))
	await _walk_to(Vector3(0, 0, -137), 200)
	await _wait(60)
	_check(current_scene != null and current_scene.name == "Cidade", "atravessar o portão leva à cidade")


func _take_shots() -> void:
	RenderingServer.render_loop_enabled = false
	await _shot("inicio", Vector3(0, 0.1, 2), 90)
	await _wait(200)
	stage.notice("Sobretudo", "Matteo sofre 25% menos dano", "sobretudo")
	await _shot("item_sobretudo", Vector3(-1.5, 0.1, -36), 5)
	main.hud.clear_messages()
	stage.notice("Flintlock", "Um tiro, depois quatro estágios de recarga", "flintlock")
	await _shot("item_flintlock", Vector3(-1.4, 0.1, -58), 5)
	main.hud.clear_messages()
	main.hud.death_text = "Matteo caiu"
	await _shot("morte", Vector3(-1.4, 0.1, -58), 5)
	main.hud.clear_messages()
	if only_messages:
		return
	await _shot("dicas", Vector3(0, 0.1, -4), 5)
	await _shot("primeiro", Vector3(-1, 0.1, -9.2), 10)
	await _shot("carruagem", Vector3(-1.5, 0.1, -24.8), 10)
	await _teleport(Vector3(-0.5, 0.1, -46))
	await _wait(5)
	await _press("stake")
	await _wait(170)
	await _shot("fogueira", Vector3(-0.5, 0.1, -46), 20)
	await _shot("flintlock", Vector3(-1.4, 0.1, -58), 10)
	await _shot("buraco", Vector3(2.8, 0.1, -88), 2)
	await _shot("barricadas", Vector3(0, 0.1, -108), 10)
	await _shot("portao", Vector3(0, 0.1, -123), 20)
	stage.get_node("PortaoCidade").open()
	await _shot("saida", Vector3(0, 0.1, -128), 160)
	await _shot("queda", Vector3(-3, 0.1, -88), 26)
	await _shot("respingo", Vector3(-3, -4.6, -89), 40)
	await _wait(500)
	player.health = 1.0
	await _teleport(Vector3(0, 0.1, -38))
	player.die()
	await _shot("morto", Vector3(0, 0.1, -38), 110)


func _shot(name: String, at: Vector3, frames: int) -> void:
	if only and name not in only.split(","):
		return
	await _teleport(at)
	player.health = 100.0
	player.cursor = at + Vector3(0, 0, -4)
	await _wait(frames)
	RenderingServer.render_loop_enabled = true
	await _wait(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


func _defeat(encounter: Encounter) -> void:
	for ghoul in encounter.ghouls.duplicate():
		ghoul.stake()
	await _wait(80)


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


func _walk_to(point: Vector3, frames := 420) -> bool:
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
