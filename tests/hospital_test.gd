extends SceneTree
## Percorre o hospital do saguão ao portão da mansão com entradas simuladas.
## godot --headless --path . --fixed-fps 60 -s tests/hospital_test.gd
## Com -- --part=caminho, chefe, estado ou luta, roda só uma parte (podem ir em paralelo).
## Com -- --shots=pasta (e sem --headless), só salva imagens; --only=nome escolhe uma.

const TO_REVOLVER: Array[Vector3] = [Vector3(-7, 0, -6.5), Vector3(-13.5, 0, -6.5), Vector3(-18, 0, -8), Vector3(-18, 0, -26), Vector3(-18.5, 0, -33.5),
	Vector3(-14.5, 0, -34.3), Vector3(-9, 0, -33.5), Vector3(0, 0, -33.5), Vector3(11, 0, -33.3), Vector3(21.5, 0, -33.5), Vector3(28.9, 0, -33.6)]
const KEY_TO_GATE: Array[Vector3] = [Vector3(30.5, 0, -47), Vector3(30.4, 0, -42), Vector3(29.6, 0, -37.5), Vector3(28.4, 0, -33.8), Vector3(21.5, 0, -33.5), Vector3(11, 0, -33.3), Vector3(0, 0, -34.8)]
const BOSS := Vector3(0, 0.1, -47)

var failures := 0
var shots := ""
var only := ""
var part := ""
var main: Node
var stage: Hospital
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
	seed(5)
	Progress.save_path = "user://teste_hospital.save"
	main = load("res://scenes/hospital.tscn").instantiate()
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
	for test: Array in [["estado", _test_state], ["chefe", _test_boss], ["luta", _test_fights], ["caminho", _test_route]]:
		if part in ["", test[0]]:
			await test[1].call()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## A fase inteira andando, sem inimigos no caminho.
func _test_route() -> void:
	_check(not stage.in_combat(), "ninguém desperto no começo")
	for encounter in stage.encounters:
		encounter.process_mode = Node.PROCESS_MODE_DISABLED
	for ghoul: Ghoul in get_nodes_in_group("ghouls"):
		ghoul.collision_layer = 0
	await _teleport(Vector3(0, 0.1, -3))
	await _walk_all([Vector3(0, 0, -11.8)], "saguão até o atalho")
	await _press("stake")
	_check(not stage.get_node("FechoAtalho").opened, "atalho não abre pelo saguão")
	await _walk_all([Vector3(-1.2, 0, -8)] + TO_REVOLVER, "saguão à sala de cirurgia")
	await _press("stake")
	_check("revolver" in player.guns_found and player.gun.id == "revolver" and player.gun.ammo == 6, "revólver achado, com 6 balas")
	_check(stage.get_node("Encontros/Emboscada").awake, "pegar o revólver dispara a emboscada")
	await _defeat(stage.get_node("Encontros/Emboscada"))
	# O caminho até as duas chaves é do partida_test.
	for key: String in ["ChaveDiretor", "Chave"]:
		await _teleport(stage.get_node(key).global_position + Vector3(0, 0.1, 1.2))
		await _wait(5)
		await _press("stake")
		await _wait(5)
	_check(stage.keys.size() == 2, "duas chaves achadas")
	await _teleport(KEY_TO_GATE[0] + Vector3(0, 0.1, 0))
	await _walk_all(KEY_TO_GATE, "de volta ao corredor")
	await _press("stake")
	_check(stage.get_node("FechoPortaoPatio").opened, "chave abre o pátio")
	await _walk_all([Vector3(0, 0, -15.9)], "corredor até o atalho")
	await _press("stake")
	_check(stage.get_node("FechoAtalho").opened, "atalho abre por dentro")
	await _wait(160)
	await _walk_all([Vector3(0, 0, -8), Vector3(3.5, 0, -6), Vector3(0, 0, -8), Vector3(0, 0, -21), Vector3(0, 0, -21.5), Vector3(6, 0, -21.5), Vector3(7, 0, -19.3), Vector3(11, 0, -19.3), Vector3(11.6, 0, -21)], "atalho, saguão e botica")
	await _press("stake")
	_check(player.max_heals == 4, "frasco aumenta as curas")
	await _walk_all([Vector3(11, 0, -19.3), Vector3(7, 0, -19.3), Vector3(6, 0, -21.5), Vector3(0, 0, -21.5), Vector3(0, 0, -34), Vector3(0, 0, -44)], "botica ao pátio")
	stage.get_node("Encontros/Lobisomem").process_mode = Node.PROCESS_MODE_INHERIT
	if not player.armor == 2:
		await _kill_boss()
	await _wait(160)
	await _walk_all([Vector3(3, 0, -50), Vector3(3, 0, -60), Vector3(0, 0, -64), Vector3(0, 0, -72.5)], "pátio ao portão da mansão")
	_steer(Vector3.FORWARD)
	await _wait(25)
	_steer(Vector3.ZERO)
	_check(stage.finished, "passar do portão encerra a fase")
	await _wait(60)
	_check(current_scene != null and current_scene.scene_file_path == Progress.FOREST, "e abre a floresta")


func _kill_boss() -> void:
	var boss: Encounter = stage.get_node("Encontros/Lobisomem")
	boss.wake()
	boss.ghouls[0].health = 5.0
	boss.ghouls[0].take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 300:
		player.health = 100.0
		await physics_frame
		if boss.defeated:
			break


func _test_state() -> void:
	var boss: Encounter = stage.get_node("Encontros/Lobisomem")
	var bonfire: Node3D = stage.get_node("Fogueira")
	await _teleport(bonfire.global_position + Vector3(1.9, 0.1, 0))
	await _wait(5)
	await _press("stake")
	_check(bonfire.lit, "fogueira do saguão acende")
	await _teleport(BOSS)
	await _wait(5)
	var wolf: Werewolf = boss.ghouls[0]
	_check(boss.awake and wolf.state == Ghoul.State.ROAR, "chegar perto desperta o lobisomem, com uivo")
	_check(not stage.get_node("Nevoa").opened and Music.playing() == "lobisomem" and main.hud.boss == wolf, "névoa, música e barra do chefe")
	player._invulnerable = 0.0
	player.health = 1.0
	player.take_hit(wolf, LobisomemMoves.ATTACKS.swipe)
	for i in 420:
		await physics_frame
		if player.state == Player.State.MOVE:
			break
	_check(player.flat_to(bonfire.global_position).length() < 2.5, "Matteo renasce na fogueira")
	_check(not boss.awake and boss.ghouls[0].health == 1700.0 and stage.get_node("Nevoa").opened and main.hud.boss == null and Music.playing() == "exploracao", "o chefe recomeça inteiro e a névoa some")

	await _teleport(BOSS)
	await _wait(5)
	wolf = boss.ghouls[0]
	wolf.ai_enabled = false
	wolf.posture = 259.0
	wolf.take_hit(player, player.weapon.attacks[player.weapon.light])
	_check(wolf.state == Ghoul.State.BROKEN and wolf.can_be_staked(), "postura quebrada abre para a estaca")
	var before := wolf.health
	wolf.hold_for_stake()
	wolf.stake()
	_check(wolf.health == before - wolf.stake_damage and wolf.state == Ghoul.State.HOP, "a estaca fere, mas ele não morre")
	wolf._enter(Ghoul.State.CHASE)
	wolf.global_position = Vector3(9.5, 0, -50)
	await _teleport(Vector3(13, 0.1, -50))
	player._invulnerable = 2.0
	wolf.face(Vector3.RIGHT)
	wolf.start_attack("charge")
	for i in 90:
		await physics_frame
		if wolf.state == Ghoul.State.PARRIED:
			break
	_check(wolf.state == Ghoul.State.PARRIED and wolf.posture > 50.0, "investida contra a parede o deixa tonto")
	wolf._enter(Ghoul.State.CHASE)
	wolf.health = wolf.max_health * 0.5
	wolf.ai_enabled = true
	wolf.take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 120:
		await physics_frame
		if wolf.enraged:
			break
	_check(wolf.enraged and wolf.state == Ghoul.State.ROAR, "na metade da vida, uiva e muda de fase")
	await _kill_boss()
	_check(boss.defeated and player.armor == 2, "vencê-lo reforça a armadura")
	_check(stage.get_node("PortaoMansao").opened and stage.get_node("Nevoa").opened, "portão da mansão aberto, névoa desfeita")
	_check(is_instance_valid(wolf) and wolf.visible, "o corpo do lobisomem fica no chão")
	await _wait(60)
	await _teleport(bonfire.global_position + Vector3(1.9, 0.1, 0))
	await _wait(10)
	await _press("stake")
	await _wait(120)
	_check(boss.ghouls.is_empty() and not boss.awake, "vencido, não volta ao descansar")
	boss.defeated = false
	boss.reset()
	stage.get_node("PortaoMansao").opened = false


## Robôs contra o chefe: um que só bate e um que esquiva. Confere golpes e mede a luta.
func _test_boss() -> void:
	var boss: Encounter = stage.get_node("Encontros/Lobisomem")
	for careful: bool in [false, true]:
		await _teleport(BOSS)
		await _wait(5)
		boss.wake()
		var wolf: Werewolf = boss.ghouls[0]
		var used := {}
		var hits := 0
		var damage := 0.0
		var crashes := 0
		var frames := 0
		var last := Ghoul.State.ROAR
		var last_attack_time := 0.0
		while not boss.defeated and frames < 60 * 300:
			frames += 1
			if player.health < 100.0:
				hits += 1
				damage += 100.0 - player.health
			player.health = 100.0
			if wolf.state == Ghoul.State.ATTACK:
				if last != Ghoul.State.ATTACK or wolf.state_time < last_attack_time:
					used[wolf.attack_name] = used.get(wolf.attack_name, 0) + 1
				last_attack_time = wolf.state_time
			elif wolf.state == Ghoul.State.PARRIED and last == Ghoul.State.ATTACK:
				crashes += 1
			last = wolf.state
			_boss_bot(wolf, careful, frames)
			await physics_frame
			if absf(wolf.global_position.x) > 14.0 or wolf.global_position.z < -66.0 or wolf.global_position.z > -41.0:
				_check(false, "lobisomem saiu do pátio em %s" % wolf.global_position)
				break
		_steer(Vector3.ZERO)
		for action: String in ["attack", "stake", "dodge"]:
			Input.action_release(action)
		print("       robô %s: %.0f s, %d golpes levados (%.0f de dano), batidas na parede: %d, golpes: %s" % [
			"cuidadoso" if careful else "apressado", frames / 60.0, hits, damage, crashes, used])
		_check(boss.defeated, "robô %s vence o lobisomem" % ("cuidadoso" if careful else "apressado"))
		if careful:
			_check(used.size() == 5, "ele usa os cinco golpes")
		player.armor = 1
		boss.defeated = false
		await _wait(30)
		boss.reset()


func _boss_bot(wolf: Werewolf, careful: bool, frame: int) -> void:
	for action: String in ["attack", "stake", "dodge"]:
		Input.action_release(action)
	if wolf.is_gone():
		return
	var away := player.flat_to(wolf.global_position)
	player.cursor = wolf.global_position
	var aim := away.normalized()
	if player.stake_candidate():
		if frame % 10 == 0:
			Input.action_press("stake")
		_steer(aim if away.length() > 1.6 else Vector3.ZERO)
		return
	if careful and wolf.state == Ghoul.State.ATTACK:
		for span: Array in wolf._attack.hits:
			if absf(wolf.state_time - (span[0] - 0.08)) < 0.02 and away.length() < 5.0:
				_steer(aim.rotated(Vector3.UP, 1.4))
				Input.action_press("dodge")
				return
	# O cuidadoso se afasta de tempos em tempos, como quem vai recarregar.
	if careful and frame % 600 > 400:
		_steer(-aim if away.length() < 7.0 else Vector3.ZERO)
		return
	_steer(aim if away.length() > 1.9 else Vector3.ZERO)
	if frame % 22 == 0 and away.length() < 2.3 and player.stamina > 25.0:
		Input.action_press("attack")


## Robô contra cada grupo de ghouls, para achar quem fique preso no cenário.
func _test_fights() -> void:
	var places := {"Entrada": Vector3(-13.5, 0.1, -7), "Enfermaria": Vector3(-18, 0.1, -16), "CorredorOeste": Vector3(-20, 0.1, -33.5), "CorredorLeste": Vector3(1, 0.1, -33.5),
		"Botica": Vector3(6.5, 0.1, -21), "Cirurgia": Vector3(25, 0.1, -33.5), "Emboscada": Vector3(28.5, 0.1, -33.6), "Necroterio": Vector3(30.5, 0.1, -46)}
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
	stage.get_node("Fogueira").ignite()
	if only in ["", "zona"]:
		await _shot("zona", Vector3(0, 0.1, -2), 60)
	await _wait(200)
	main.hud.clear_messages()
	for shot: Array in [["saguao", 0, -6], ["enfermaria", -18, -8], ["enfermaria_norte", -18, -20], ["corredor_oeste", -11, -33.5], ["corredor_leste", 11, -33.5],
			["eixo", 0, -20], ["botica", 9, -19], ["cirurgia", 28.5, -32.5], ["necroterio", 30.5, -49], ["portao_patio", 0, -34.6], ["patio", 0, -49], ["patio_norte", 0, -61]]:
		if only in ["", shot[0]]:
			await _shot(shot[0], Vector3(shot[1], 0.1, shot[2]), 20)
	if only in ["", "revolver"]:
		await _teleport(Vector3(28.6, 0.1, -33.6))
		await _wait(5)
		await _press("stake")
		await _shot("revolver", Vector3(28.6, 0.1, -33.6), 5)
	for shot: Array in [["uivo", "", 70], ["garras", "claws", 92], ["salto", "pounce", 64], ["investida", "charge", 55], ["impacto", "slam", 64], ["quebrado", "broken", 40], ["morte", "death", 150]]:
		if only not in ["", "chefe", shot[0]]:
			continue
		await _shot_boss(shot[0], shot[1], shot[2])


func _shot_boss(name: String, attack: String, frames: int) -> void:
	var boss: Encounter = stage.get_node("Encontros/Lobisomem")
	boss.defeated = false
	stage._reset_encounters()
	main.hud.clear_messages()
	player.health = 100.0
	player._enter(Player.State.MOVE)
	await _teleport(Vector3(1.5, 0.1, -49))
	boss.wake()
	var wolf: Werewolf = boss.ghouls[0]
	wolf.position = Vector3(-1.5, 0, -53.5) if attack in ["pounce", "charge"] else Vector3(0, 0, -51.5)
	wolf.reset_physics_interpolation()
	wolf.face(wolf.flat_to(player.global_position))
	if attack == "broken":
		wolf._break()
	elif attack == "death":
		wolf.health = 1.0
		wolf.take_hit(player, player.weapon.attacks.light1)
	elif attack:
		wolf.start_attack(attack)
	player.read_mouse = false
	player.cursor = wolf.global_position
	await _wait(frames)
	RenderingServer.render_loop_enabled = true
	await _wait(2)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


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
