extends SceneTree
## Floresta: fetiches, raízes, atalhos, Jonathan nas duas fases e a passagem para a mansão.
## godot --headless --path . --fixed-fps 60 -s tests/floresta_test.gd
## Com -- --part=fetiches, chefe, luta, luta_branca ou fim, roda só uma parte (podem ir em paralelo). O percurso inteiro é do partida_test.
## Com -- --shots=pasta (e sem --headless), só salva imagens; --only=nome,nome escolhe.

const BOSS := Vector3(0, 0.1, -104)

var failures := 0
var shots := ""
var only := ""
var part := ""
var main: Node
var stage: Forest
var player: Player
var boss: Encounter


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	# Só desenha na hora de salvar: sem placa de vídeo, cada quadro custa caro. Exige --fixed-fps.
	RenderingServer.render_loop_enabled = shots.is_empty()
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd e historia_test.gd cuidam delas
	seed(5)
	Progress.save_path = "user://teste_floresta%s.save" % part
	change_scene_to_file(Progress.FOREST)
	await _wait(3)
	main = current_scene
	stage = main.get_node("WorldView/World")
	player = stage.player
	boss = stage.get_node("Encontros/Jonathan")
	player.read_mouse = false
	await _wait(5)
	if shots:
		await _take_shots()
		quit()
		return
	for test: Array in [["fetiches", _test_fetishes], ["chefe", _test_boss], ["luta", _test_duel], ["luta_branca", _test_duel], ["fim", _test_end]]:
		if part == test[0] or (part == "" and test[0] != "luta_branca"):
			await test[1].call()
	DirAccess.remove_absolute(Progress.save_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_fetishes() -> void:
	_check(not stage.in_combat(), "ninguém desperto no começo")
	var roots: Roots = stage.get_node("FechoRaizes")
	await _teleport(Vector3(0, 0.1, -53.6))
	await _wait(5)
	await _press("stake")
	_check(not roots.opened and main.hud.current_notice() == "Três fetiches alimentam estas raízes", "as raízes não cedem sozinhas")
	for name: String in ["Charco", "Serraria", "Capela"]:
		var fetish: Fetish = stage.get_node("Fetiches/" + name)
		await _teleport(fetish.global_position + Vector3(0, 0.1, 1.5))
		await _wait(5)
		await _press("stake")
		var ambush: Encounter = stage.get_node("Encontros/Fetiche" + name)
		_check(not fetish.enabled and ambush.awake, "fetiche %s queima e desperta a emboscada" % name)
		_check(roots.opened == (name == "Capela"), "raízes %s" % ("caídas" if name == "Capela" else "ainda de pé"))
		for ghoul in ambush.ghouls.duplicate():
			ghoul.stake()
		await _wait(80)
	await _wait(120)
	await _teleport(Vector3(0, 0.1, -54))
	_steer(Vector3.FORWARD)
	await _wait(60)
	_steer(Vector3.ZERO)
	_check(player.global_position.z < -57.0, "e a trilha do norte fica livre")


func _start_boss() -> Warlock:
	await _teleport(BOSS)
	await _wait(5)
	return boss.ghouls[0]


func _fresh(jonathan: Warlock) -> void:
	jonathan._enter(Ghoul.State.CHASE)
	jonathan.ai_enabled = false
	jonathan.global_position = Vector3(0, 0, -113)
	jonathan._air_posture = 0.0
	player._enter(Player.State.MOVE)
	player.health = 100.0
	player._invulnerable = 0.0
	player._parry_wait = 0.0
	await _teleport(Vector3(0, 0.1, -106))


func _test_boss() -> void:
	var bonfire: Node3D = stage.get_node("Fogueira")
	await _teleport(bonfire.global_position + Vector3(1.9, 0.1, 0))
	await _wait(5)
	await _press("stake")
	_check(bonfire.lit, "fogueira da encruzilhada acende")
	var jonathan := await _start_boss()
	_check(boss.awake and not stage.get_node("Nevoa").opened and main.hud.boss == jonathan and Music.playing() == "lobisomem", "chegar perto desperta Jonathan: névoa, música e barra")
	await _fresh(jonathan)
	for attack: String in ["bolt", "roots"]:
		await _fresh(jonathan)
		jonathan.start_attack(attack)
		await _wait(190)
		_check(player.health < 100.0, "%s acerta quem fica parado" % attack)
		await _fresh(jonathan)
		jonathan.start_attack(attack)
		for i in 190:
			# Foge da marca que brota primeiro.
			var run := Vector3.ZERO
			for root: Node in get_nodes_in_group(RootStrike.GROUP):
				var gap: Vector3 = root.flat_gap(player)
				if gap.length() < RootStrike.RADIUS + 0.8:
					run = gap.normalized() if gap.length() > 0.1 else Vector3.LEFT
					break
			_steer(run)
			await physics_frame
		_steer(Vector3.ZERO)
		if attack == "roots":
			_check(player.health == 100.0, "e quem sai da marca escapa das raízes")

	# No ar.
	await _fresh(jonathan)
	jonathan.health = jonathan.max_health * 0.5
	jonathan.ai_enabled = true
	jonathan.take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 120:
		await physics_frame
		if jonathan.enraged:
			break
	_check(jonathan.enraged and jonathan.state == Ghoul.State.ROAR, "na metade da vida, ele se transforma")
	await _wait(170)
	_check(jonathan.is_airborne(), "e levanta voo")
	await _fresh(jonathan)
	await _wait(60)
	var before := jonathan.health
	_check(jonathan.take_hit(player, player.weapon.attacks[player.weapon.light]) == Fighter.HitResult.EVADED and jonathan.health == before, "no ar, a arma branca não o alcança")
	for shot in 2:
		jonathan.take_hit(player, Gun.new("flintlock").hit_at(3.0))
	_check(jonathan.health < before and jonathan.state == Ghoul.State.DAZED, "dois tiros de flintlock o derrubam")
	await _wait(60)
	before = jonathan.health
	_check(not jonathan.is_airborne() and jonathan.take_hit(player, player.weapon.attacks[player.weapon.light]) == Fighter.HitResult.HIT and jonathan.health < before, "no chão, a arma branca fere")

	# Arremesso: acerta parado; aparado, volta.
	for parry: bool in [false, true]:
		await _fresh(jonathan)
		await _wait(70)
		jonathan.start_attack("throw")
		_check(jonathan._held_things.size() == 1 and get_nodes_in_group(Hurled.GROUP).any(func(thing: Node) -> bool: return thing.has_meta("gasto")), "arranca um objeto da clareira")
		var thing: Hurled = jonathan._held_things[0]
		before = jonathan.health
		player.cursor = jonathan.global_position
		var pressed := false
		for i in 200:
			Input.action_release("parry")
			if parry and not pressed and is_instance_valid(thing) and thing._phase == Hurled.Phase.FLYING and thing.prop.global_position.distance_to(player.global_position) < 3.6:
				pressed = true
				Input.action_press("parry")
			await physics_frame
			if not is_instance_valid(thing):
				break
		if parry:
			_check(player.health == 100.0 and jonathan.health <= before - 90.0 and jonathan.state == Ghoul.State.DAZED, "aparado, o objeto volta e o derruba")
		else:
			_check(player.health < 100.0, "o objeto acerta quem fica parado")
	await _fresh(jonathan)
	await _wait(70)
	jonathan.start_attack("volley")
	_check(jonathan._held_things.size() == 4, "ergue quatro objetos")
	await _wait(20)
	jonathan._knock_down()
	_check(jonathan._held_things.is_empty(), "derrubado, larga o que segurava")
	await _fresh(jonathan)
	await _wait(70)
	jonathan.start_attack("slam")
	await _wait(75)
	_check(player.health < 100.0 and not jonathan.is_airborne(), "o mergulho acerta quem não sai da marca")
	await _wait(40)
	_check(jonathan.state == Ghoul.State.DAZED, "e ele fica de joelhos")

	# Morrer no meio de um arremesso devolve a clareira.
	await _fresh(jonathan)
	await _wait(70)
	jonathan.start_attack("volley")
	await _wait(30)
	player.health = 1.0
	player._invulnerable = 0.0
	player.take_hit(jonathan, Hurled.ONE)
	for i in 420:
		await physics_frame
		if player.state == Player.State.MOVE:
			break
	await _wait(10)
	_check(player.flat_to(bonfire.global_position).length() < 2.5, "Matteo renasce na fogueira")
	_check(boss.ghouls[0].health == 2000.0 and not boss.awake and stage.get_node("Nevoa").opened and get_nodes_in_group(Hurled.LOOSE).is_empty(), "Jonathan recomeça inteiro")
	_check(get_nodes_in_group(Hurled.GROUP).all(func(thing: Node3D) -> bool: return thing.visible and not thing.has_meta("gasto") and thing.get_node("Collision").disabled == false and thing.position.y == 0.0), "e o que ele quebrou volta ao lugar")


## Robô cuidadoso contra Jonathan inteiro: esquiva, atira quando ele voa e bate quando ele cai.
func _test_duel() -> void:
	for shooting: bool in [true, false]:
		if part == ("luta_branca" if shooting else "luta"):
			continue
		boss.defeated = false
		stage._reset_encounters()
		var jonathan := await _start_boss()
		jonathan.ai_enabled = true
		var used := {}
		var hits := 0
		var damage := 0.0
		var frames := 0
		var last := ""
		while not boss.defeated and frames < 60 * 400:
			frames += 1
			if player.health < 100.0:
				hits += 1
				damage += 100.0 - player.health
			player.health = 100.0
			var now := jonathan.attack_name if jonathan.state == Ghoul.State.ATTACK else str(Ghoul.State.find_key(jonathan.state)) if jonathan.state != Ghoul.State.CHASE else ""
			if now and now != last:
				used[now] = used.get(now, 0) + 1
			last = now
			_bot(jonathan, frames, shooting)
			await physics_frame
			if jonathan.flat_to(Vector3(0, 0, -110)).length() > 17.0:
				_check(false, "Jonathan saiu da clareira em %s" % jonathan.global_position)
				break
		_steer(Vector3.ZERO)
		for action: String in ["attack", "stake", "dodge", "shoot"]:
			Input.action_release(action)
		print("       %s tiros: %.0f s, %d golpes levados (%.0f de dano): %s" % ["com" if shooting else "sem", frames / 60.0, hits, damage, used])
		_check(boss.defeated, "o robô vence")
		_check(Warlock.ATTACKS.keys().all(func(attack: String) -> bool: return used.has(attack)), "ele usa todos os golpes")
		await _wait(60)


func _bot(jonathan: Warlock, frame: int, shooting: bool) -> void:
	for action: String in ["attack", "stake", "dodge", "shoot"]:
		Input.action_release(action)
	if jonathan.is_gone():
		return
	var away := player.flat_to(jonathan.global_position)
	var aim := away.normalized()
	player.cursor = jonathan.global_position
	if player.stake_candidate():
		if frame % 10 == 0:
			Input.action_press("stake")
		_steer(aim if away.length() > 1.6 else Vector3.ZERO)
		return
	if jonathan.state == Ghoul.State.ATTACK:
		for span: Array in jonathan._attack.hits:
			if absf(jonathan.state_time - (span[0] - 0.08)) < 0.02 and away.length() < 5.0:
				_steer(aim.rotated(Vector3.UP, 1.4))
				Input.action_press("dodge")
				return
	if jonathan.is_airborne() and shooting:
		# A bala volta sozinha: o teste mede a luta, não a recarga.
		if frame % 200 == 0:
			player.gun.refill()
			Input.action_press("shoot")
		_steer(aim.rotated(Vector3.UP, PI / 2) if away.length() < 7.0 else aim)
		return
	_steer(aim if away.length() > 1.9 else Vector3.ZERO)
	if frame % 22 == 0 and away.length() < 2.3 and player.stamina > 25.0:
		Input.action_press("attack")


func _test_end() -> void:
	boss.defeated = false
	stage._reset_encounters()
	await _start_boss()
	await _kill_boss()
	_check(stage.get_node("PortaoMansao").opened and stage.get_node("Nevoa").opened and main.hud.boss == null, "vencê-lo abre o portão da mansão")
	await _wait(160)
	await _teleport(Vector3(0, 0.1, -128))
	_steer(Vector3.FORWARD)
	for i in 300:
		await physics_frame
		if stage.finished:
			break
	_steer(Vector3.ZERO)
	_check(stage.finished, "passar do portão encerra a fase")
	await _wait(60)
	_check(current_scene != null and current_scene.scene_file_path == Progress.MANSION, "e abre a mansão")
	_check(Progress.load_saved() and Progress.saved_name() == "Mansão", "com o jogo salvo nela")


func _kill_boss() -> void:
	boss.wake()
	boss.ghouls[0].health = 5.0
	boss.ghouls[0].take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 400:
		player.health = 100.0
		await physics_frame
		if boss.defeated:
			break


func _take_shots() -> void:
	for encounter in stage.encounters:
		encounter.wake_distance = 0.0
	stage.get_node("Fogueira").ignite()
	if only in ["", "zona"]:
		await _shot("zona", Vector3(0, 0.1, 1.5), 60)
	await _wait(200)
	main.hud.clear_messages()
	for shot: Array in [["orla", -1, -13], ["encruzilhada", 1, -40], ["raizes", 0, -52], ["barranco", 23, -16], ["charco", -41, -47], ["charco_fundo", -50, -57], ["enforcados", -37, -87],
			["atalho", -13, -69], ["serraria", 42, -45], ["serraria_fundo", 51, -50], ["trilha", 56, -69], ["capela", 44, -91], ["cabana", -47, -18], ["norte", 1, -74], ["clareira", 0, -106], ["portao", 0, -125]]:
		if only in ["", "cenario"] or shot[0] in only.split(","):
			await _shot(shot[0], Vector3(shot[1], 0.1, shot[2]), 90)
	for shot: Array in [["feitico", "bolt", 84], ["raizes_golpe", "roots", 100], ["talho", "slash", 33], ["expansao", "burst", 57], ["subida", "transform", 95],
			["arremesso", "throw", 66], ["arremesso_voo", "throw", 88], ["rajada", "volley", 70], ["mergulho", "slam", 50], ["impacto", "slam", 62], ["ofegante", "tired", 60], ["morte", "death", 160]]:
		if only in ["", "chefe"] or shot[0] in only.split(","):
			await _shot_boss(shot[0], shot[1], shot[2])


func _shot_boss(name: String, attack: String, frames: int) -> void:
	boss.defeated = false
	stage._reset_encounters()
	var jonathan := await _start_boss()
	boss.wake()
	main.hud.clear_messages()
	jonathan.ai_enabled = false
	player.health = 100.0
	player._enter(Player.State.MOVE)
	await _teleport(Vector3(1.5, 0.1, -107))
	jonathan.position = Vector3(0, 0, -109.5 if attack in ["slash", "burst"] else -112.5)
	jonathan.reset_physics_interpolation()
	jonathan.face(jonathan.flat_to(player.global_position))
	if attack in ["throw", "volley", "slam"]:
		jonathan.enraged = true
		jonathan.ai_enabled = false
		jonathan.lift = jonathan.height
	match attack:
		"transform": jonathan._start_rage()
		"tired": jonathan._kneel(3.0)
		"death":
			jonathan.health = 1.0
			jonathan.take_hit(player, player.weapon.attacks.light1)
		_: jonathan.start_attack(attack)
	player.cursor = jonathan.global_position
	await _wait(frames)
	main.hud.clear_messages()
	await _snap(name)


func _snap(name: String) -> void:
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
