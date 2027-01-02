extends SceneTree
## A luta com a Matriarca, na Ponte Carlos.
## godot --headless --path . --fixed-fps 60 -s tests/matriarca_test.gd
## Com -- --shots=pasta (e sem --headless), salva imagens de cada golpe; com --only=a,b, só essas.

var failures := 0
var shots := ""
var only := ""
var stage: Bridge
var player: Player
var group: Encounter
var boss: Matriarch


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	_run()


func _run() -> void:
	ItemScene.enabled = false
	Progress.save_path = "user://teste_matriarca.save"
	seed(5)
	var main: Node = load("res://scenes/ponte.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	stage = main.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	group = stage.get_node("Encontros/Matriarca")
	await _wait(3)
	if shots:
		await _take_shots()
		quit()
		return
	await _test_entry()
	await _test_attacks()
	await _test_rage()
	await _test_retry()
	await _test_fight()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_entry() -> void:
	boss = group.ghouls[0]
	await _place(Vector3(0, 0.1, -107))
	await _wait(60)
	_check(not group.awake and stage.get_node("Nevoa").opened, "ela dorme enquanto Matteo está na fogueira")
	boss.take_hit(player, PlayerMoves.WEAPONS.sabre.attacks.heavy)
	_check(boss.health == boss.max_health, "dormindo, não se fere")
	await _place(Vector3(0, 0.1, -113))
	await _wait(5)
	_check(group.awake and Music.playing() == "matriarca" and not stage.get_node("Nevoa").opened and not stage.get_node("NevoaGuarita").opened, "ela desperta, a música dela toca e a névoa fecha as duas saídas")
	_check(stage.hud.boss == boss and boss.state == Ghoul.State.ROAR, "barra de vida grande, e ela se ergue")
	await _wait(200)
	_check(boss.state != Ghoul.State.ROAR, "começa a lutar")


func _test_attacks() -> void:
	var start := boss.global_position
	# Golpe, lugar a partir dela (X = para a ponte), e se acerta quem fica parado.
	for line: Array in [["slam_r", Vector3(5, 0, 2), true], ["slam_l", Vector3(8, 0, -2), true], ["sweep", Vector3(5, 0, 0), true], ["crush", Vector3(5, 0, 5), true],
			["grab", Vector3(5, 0, 1), true], ["slam_r", Vector3(5, 0, 10.2), false], ["spit", Vector3(5, 0, 10.2), true]]:
		var hurt := await _strike(line[0], line[1])
		_check(hurt == line[2], "%s em %s: %s" % [line[0], line[1], "acerta" if line[2] else "não alcança"])
	_check(boss.global_position == start, "não sai do lugar")

	await _ready_for("slam_r", Vector3(5, 0, 2))
	while boss.state_time < 0.9:
		await physics_frame
	player.face(Vector3.LEFT)
	player._enter(Player.State.PARRY, "parry")
	await _wait(25)
	_check(boss.posture > 0.0 and player.health == player.max_health, "a pancada pode ser aparada (postura %.0f)" % boss.posture)

	# As armas: mão apoiada, mão que bateu e, de longe da mureta, nada.
	boss.posture = 0.0
	for spot: Array in [["mão apoiada do sul", Vector3(2.0, 0, 4.3), Vector3(0.5, 0, 4.3), true], ["mão apoiada do norte", Vector3(2.0, 0, -4.3), Vector3(0.5, 0, -4.3), true],
			["meio da ponte", Vector3(7, 0, 0), Vector3(0, 0, 0), false]]:
		boss._enter(Ghoul.State.CHASE)
		boss._wait = 99.0
		await _place(boss.global_position + spot[1])
		await _wait(50)
		_check((await _swing(boss.global_position + spot[2])) == spot[3], "sabre: %s%s" % [spot[0], "" if spot[3] else " não alcança"])
	await _ready_for("slam_r", Vector3(7, 0, 1))
	while boss.state_time < 1.1:
		await physics_frame
	player._enter(Player.State.MOVE)
	await _place(boss._mark + Vector3(1.9, 0, 0))
	_check(await _swing(boss._mark), "sabre: mão que acabou de bater")

	player._enter(Player.State.MOVE)
	player.relics_found = ["fogo_grego", "agua_benta", "cruz"]
	player.waters = 1
	for relic: Array in [["holy_water", 80.0, 90], ["cross", 300.0, 230]]:
		await _place(boss.global_position + Vector3(4.0, 0, 4.3))
		boss._enter(Ghoul.State.CHASE)
		boss._wait = 99.0
		player.cursor = boss.global_position + Vector3(0.8, 0, 4.3)
		var before := boss.health
		await _press(relic[0])
		await _wait(relic[2])
		_check(absf(before - boss.health - relic[1]) < 26.0, "%s na mão apoiada: tira %.0f (tirou %.0f)" % [relic[0], relic[1], before - boss.health])

	# Com a luz na mão apoiada, larga o golpe, protege o rosto e só volta a atacar no escuro.
	player.cross_wait = 0.0
	boss.health = boss.max_health
	await _place(boss.global_position + Vector3(4.0, 0, 4.3))
	player.cursor = boss.global_position + Vector3(0.8, 0, 4.3)
	boss.start_attack("sweep")
	await _press("cross")
	await _wait(40)
	var cowered := true
	for i in 130:
		await physics_frame
		cowered = cowered and boss.state == Ghoul.State.COWER
	_check(cowered, "na luz da cruz, larga o golpe e protege o rosto")
	await _wait(60)
	_check(boss.state != Ghoul.State.COWER, "sem a luz, volta à luta")

	boss.posture = 999.0
	boss._break()
	await _wait(75)
	_check(player.flat_to(boss.stake_point()).length() < 30.0 and boss.stake_point().x > boss.global_position.x + 1.5, "cai com a cabeça na ponte (%s)" % boss.stake_point())
	await _place(boss.stake_point() + Vector3(1.4, 0, 0))
	await _wait(3)
	_check(player.stake_candidate() == boss, "postura quebrada abre para a estaca")
	var full := boss.health
	await _press("stake")
	await _wait(90)
	_check(boss.health <= full - boss.stake_damage + 1.0 and boss.health > 0.0, "a estaca fere muito, sem matar")


func _swing(at: Vector3) -> bool:
	var full := boss.health
	player.stamina = 100.0
	player.cursor = at
	await _press("attack")
	await _wait(20)
	return boss.health < full


func _test_rage() -> void:
	player.health = 100.0
	await _place(boss.global_position + Vector3(5, 0.1, 7))
	boss.health = boss.max_health * 0.5 + 5.0
	boss._enter(Ghoul.State.CHASE)
	boss.take_hit(player, PlayerMoves.WEAPONS.sabre.attacks.light1)
	await _wait(5)
	_check(boss.enraged and boss.state == Ghoul.State.ROAR, "com metade da vida, grita")
	await _wait(170)
	_check(group.minions.size() == 2 and group.minions.all(func(ghoul: Ghoul) -> bool: return ghoul is MegaGhoul), "dois mega ghouls")
	_check(group.minions.all(func(ghoul: Ghoul) -> bool: return absf(ghoul.global_position.y) < 0.3 and absf(ghoul.global_position.x) < 5.0), "pousam na ponte")
	player.health = 1000.0
	await _wait(240)
	_check(group.minions.all(func(ghoul: Ghoul) -> bool: return absf(ghoul.global_position.y) < 0.3), "e ficam nela")
	# Ela morre com um deles de pé.
	group.minions[0].stake()
	boss.health = 1.0
	boss.take_hit(player, PlayerMoves.WEAPONS.sabre.attacks.light1)
	await _wait(400)
	_check(group.defeated and get_nodes_in_group("ghouls").all(func(ghoul: Ghoul) -> bool: return ghoul.get_parent() != group), "morta ela, o que sobrou cai junto")
	_check(stage.get_node("PortaoCidade").opened and stage.get_node("Nevoa").opened and stage.get_node("NevoaGuarita").opened, "portão aberto, névoa desfeita")


## Morrer na luta a traz de volta inteira, dormindo, sem os mega ghouls.
func _test_retry() -> void:
	group.defeated = false
	stage.get_node("PortaoCidade").opened = false
	stage._reset_encounters()
	await _wait(3)
	boss = group.ghouls[0]
	await _place(Vector3(0, 0.1, -113))
	await _wait(200)
	boss.health = 100.0
	boss._check_rage()
	await _wait(260)
	_check(group.minions.size() == 2, "segunda tentativa: chama os mega ghouls de novo")
	player.health = 1.0
	player.die()
	await _wait(420)
	_check(player.state != Player.State.DEAD and group.minions.is_empty() and not group.awake and stage.get_node("Nevoa").opened \
		and group.ghouls[0].health == group.ghouls[0].max_health and stage.hud.boss == null, "morrer desfaz a luta")


## Um robô que bate sem parar e não morre, para medir a luta.
func _test_fight() -> void:
	await _wait(60)
	boss = group.ghouls[0]
	await _place(Vector3(0, 0.1, -113))
	var hits := 0
	var damage := 0.0
	var frames := 0
	while not group.defeated and frames < 60 * 300:
		frames += 1
		if player.health < 100.0:
			hits += 1
			damage += 100.0 - player.health
			player.health = 100.0
		player.stamina = maxf(player.stamina, 30.0)
		var near: Ghoul = boss
		for ghoul: Ghoul in group.minions:
			if player.flat_to(_target(ghoul)).length() < player.flat_to(_target(near)).length() - near.girth:
				near = ghoul
		var away := player.flat_to(_target(near))
		var gap := away.length() - (near.girth if near.state != Ghoul.State.BROKEN else 0.0)
		player.cursor = _target(near)
		if player.stake_candidate():
			_hold("stake", frames % 10 == 0)
			_steer(Vector3.ZERO)
		else:
			_hold("stake", false)
			_steer(away.normalized() if gap > 1.5 else Vector3.ZERO)
			_hold("attack", frames % 25 < 2 and near.is_active() and gap < 2.2)
		await physics_frame
	for action: String in ["attack", "stake"]:
		Input.action_release(action)
	_steer(Vector3.ZERO)
	_check(group.defeated, "robô vence em %.0f s, com %d golpes levados (%.1f barras de vida)" % [frames / 60.0, hits, damage / 100.0])


func _target(ghoul: Ghoul) -> Vector3:
	return ghoul.stake_point() if ghoul.state in [Ghoul.State.BROKEN, Ghoul.State.DOWN] else ghoul.touch_point(player.global_position)


## Matteo parado nesse lugar, a partir dela, quando o golpe começa.
func _ready_for(attack: String, spot: Vector3) -> void:
	player._enter(Player.State.MOVE)
	player._invulnerable = 0.0
	player.health = 100.0
	boss._enter(Ghoul.State.CHASE)
	boss._wait = 99.0
	await _place(boss.global_position + spot + Vector3.UP * 0.1)
	await _wait(30)
	boss.start_attack(attack)


func _strike(attack: String, spot: Vector3) -> bool:
	await _ready_for(attack, spot)
	var hurt := false
	for i in 190:
		hurt = hurt or player.health < 100.0
		if boss.state != Ghoul.State.ATTACK:
			boss._wait = 99.0
		await physics_frame
	return hurt


func _take_shots() -> void:
	RenderingServer.render_loop_enabled = false
	boss = group.ghouls[0]
	await _wait(300)
	stage.hud.clear_messages()
	stage.hud.hints.clear()
	await _place(Vector3(0.5, 0.1, -107.5))
	await _wait(60)
	await _shot("fogueira")
	await _place(Vector3(0.5, 0.1, -116))
	while boss.state != Ghoul.State.ROAR:
		await physics_frame
	for at: float in [0.9, 2.0]:
		while boss.state_time < at:
			await physics_frame
		await _shot("surge_%d" % roundi(at * 100))
	await _wait(100)
	for line: Array in [["slam_r", Vector3(5, 0, 2), [0.8, 1.1]], ["slam_l", Vector3(7, 0, -3), [1.1]], ["sweep", Vector3(5, 0, 2), [0.9, 1.15]], ["crush", Vector3(6, 0, 0), [1.2, 1.45]], ["grab", Vector3(5, 0, 0), [0.9, 1.2]], ["spit", Vector3(6, 0, 6), [1.0, 1.9]]]:
		if only and line[0] not in only.split(","):
			continue
		await _ready_for(line[0], line[1])
		for at: float in line[2]:
			while boss.state == Ghoul.State.ATTACK and boss.state_time < at:
				await physics_frame
			await _shot("%s_%d" % [line[0], roundi(at * 100)])
		await _wait(150)
	if only and only.split(",").size() > 0 and not ["grito", "onda", "postura", "morta"].any(func(name: String) -> bool: return name in only):
		return
	boss._enter(Ghoul.State.CHASE)
	boss._wait = 99.0
	await _place(boss.global_position + Vector3(6, 0.1, 5))
	player.health = 1000.0
	boss.health = boss.max_health * 0.49
	boss._check_rage()
	while boss.state != Ghoul.State.ROAR:
		await physics_frame
	for at: float in [1.2, 1.8, 2.5]:
		while boss.state_time < at:
			await physics_frame
		await _shot("grito_%d" % roundi(at * 100))
	for ghoul in group.minions.duplicate():
		ghoul.stake()
	await _wait(60)
	await _ready_for("crush", Vector3(7, 0, 4))
	while boss.state_time < 1.55:
		await physics_frame
	await _shot("onda")
	await _wait(100)
	boss._break()
	await _wait(75)
	await _place(boss.stake_point() + Vector3(1.4, 0, 0))
	await _shot("postura")
	boss.health = 1.0
	boss._enter(Ghoul.State.CHASE)
	boss.take_hit(player, PlayerMoves.WEAPONS.sabre.attacks.light1)
	await _wait(100)
	await _shot("morta_100")
	await _wait(100)
	await _shot("morta_200")


func _shot(name: String) -> void:
	if only and name.get_slice("_", 0) not in only.split(",") and name not in only.split(","):
		return
	RenderingServer.render_loop_enabled = true
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


func _place(to: Vector3) -> void:
	player.global_position = to
	player.velocity = Vector3.ZERO
	player.cursor = to + Vector3(0, 0, -4)
	player.reset_physics_interpolation()
	player.camera_rig.snap_to_target()
	await physics_frame


func _steer(direction: Vector3) -> void:
	var wish := direction.rotated(Vector3.UP, -player.camera_rig.rotation.y)
	for pair: Array in [["move_left", -wish.x], ["move_right", wish.x], ["move_forward", -wish.z], ["move_back", wish.z]]:
		_hold(pair[0], pair[1] > 0.3)


func _hold(action: String, down: bool) -> void:
	if down:
		Input.action_press(action)
	else:
		Input.action_release(action)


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
