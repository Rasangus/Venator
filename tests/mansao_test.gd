extends SceneTree
## Percorre a mansão do jardim ao final do jogo com entradas simuladas.
## godot --headless --path . --fixed-fps 60 -s tests/mansao_test.gd
## Com -- --part=caminho, chefe, estado, guarda ou luta, roda só uma parte (podem ir em paralelo).
## Com -- --shots=pasta (e sem --headless), só salva imagens; --only=nome escolhe uma.

const TO_DOOR: Array[Vector3] = [Vector3(0, 0, -5), Vector3(0, 0, -8.3)]
const TO_HALL: Array[Vector3] = [Vector3(3.4, 0, -9), Vector3(3.4, 0, -13), Vector3(0, 0, -17), Vector3(0, 0, -29)]
const TO_GALLERY: Array[Vector3] = [Vector3(-18.5, 0, -56), Vector3(-17, 0, -53.5), Vector3(-7.5, 0, -53.5), Vector3(-3, 0, -51), Vector3(0, 0, -46.6)]
const TO_CRYPT: Array[Vector3] = [Vector3(0, 0, -38), Vector3(3, 0, -34.5), Vector3(8, 0, -35.5), Vector3(16, 0, -36.8), Vector3(23.5, 0, -37.5), Vector3(23.5, 0, -49.5), Vector3(21.5, 0, -52), Vector3(21.5, 0, -58.2)]
const CRYPT_TO_GALLERY: Array[Vector3] = [Vector3(21.5, 0, -56), Vector3(15.5, 0, -54), Vector3(13.6, 0, -54)]
const TO_BALLROOM: Array[Vector3] = [Vector3(8, 0, -54), Vector3(7.5, 0, -51), Vector3(3, 0, -51), Vector3(0, 0, -54), Vector3(0, 0, -59.6)]
const BOSS := Vector3(0, 0.1, -72)

var failures := 0
var shots := ""
var only := ""
var part := ""
var main: Node
var stage: Mansion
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
	Progress.save_path = "user://teste_mansao.save"
	change_scene_to_file(Progress.MANSION)
	await _wait(3)
	main = current_scene
	stage = main.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	await _wait(5)
	if shots:
		await _take_shots()
		quit()
		return
	for test: Array in [["estado", _test_state], ["guarda", _test_guards], ["chefe", _test_boss], ["luta", _test_fights], ["caminho", _test_route]]:
		if part in ["", test[0]]:
			await test[1].call()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## A fase inteira andando, sem inimigos no caminho, até o menu.
func _test_route() -> void:
	_check(not stage.in_combat(), "ninguém desperto no começo")
	for encounter in stage.encounters:
		encounter.process_mode = Node.PROCESS_MODE_DISABLED
	for ghoul: Ghoul in get_nodes_in_group("ghouls"):
		ghoul.collision_layer = 0
	await _teleport(Vector3(0, 0.1, 0))
	await _walk_all(TO_DOOR, "portão ao cavaleiro")
	await _press("stake")
	_check("claymore" in player.melee_found and player.weapon.id == "claymore", "claymore achada")
	var reception: Encounter = stage.get_node("Encontros/Recepcao")
	_check(reception.awake and not stage.get_node("PortaEntrada").opened, "pegá-la desperta os criados da porta")
	reception.process_mode = Node.PROCESS_MODE_INHERIT
	await _defeat(reception)
	_check(stage.get_node("PortaEntrada").opened, "vencê-los abre a porta")
	await _wait(150)
	await _walk_all(TO_HALL, "jardim ao saguão")
	await _walk_all([Vector3(-2.5, 0, -33.4), Vector3(0, 0, -36), Vector3(0, 0, -42.3)], "saguão até o atalho")
	await _press("stake")
	_check(not stage.get_node("FechoAtalhoSaguao").opened, "atalho não abre pelo saguão")
	await _take_half("BrasaoAposentos", 1)
	await _teleport(Vector3(-22, 0.1, -56))
	await _walk_all(TO_GALLERY, "cozinha à galeria")
	await _press("stake")
	_check(stage.get_node("FechoAtalhoSaguao").opened, "atalho abre pela galeria")
	await _wait(150)
	await _walk_all([Vector3(0, 0, -59.6)], "fundo da galeria")
	await _press("stake")
	_check(not stage.get_node("FechoPortaSalao").opened, "com uma metade, o salão não abre")
	await _walk_all([Vector3(0, 0, -46.6)] + TO_CRYPT, "galeria, saguão, biblioteca e cripta")
	await _take_half("BrasaoCapela", 2)
	await _teleport(Vector3(21.5, 0.1, -58.2))
	await _walk_all(CRYPT_TO_GALLERY, "cripta até o atalho")
	await _press("stake")
	_check(stage.get_node("FechoAtalhoCripta").opened, "atalho da cripta abre por dentro")
	await _wait(150)
	await _walk_all(TO_BALLROOM, "galeria até a porta do salão")
	await _press("stake")
	_check(stage.get_node("FechoPortaSalao").opened, "o brasão abre o salão")
	await _wait(150)
	await _teleport(Vector3(23.5, 0.1, -37.5))
	await _walk_all([Vector3(23.5, 0, -41.3), Vector3(28.4, 0, -41.3)], "canto da biblioteca")
	await _press("stake")
	_check(player.max_heals == 4, "frasco aumenta as curas")
	await _teleport(Vector3(0, 0.1, -59.6))
	await _walk_all([Vector3(0, 0, -68)], "entrada do salão")
	stage.get_node("Encontros/Vampiro").process_mode = Node.PROCESS_MODE_INHERIT
	await _kill_boss()
	await _wait(160)
	await _walk_all([Vector3(3.5, 0, -74), Vector3(3.5, 0, -86), Vector3(0, 0, -89), Vector3(0, 0, -97)], "salão ao terraço")
	var played := Progress.played
	_steer(Vector3.FORWARD)
	await _wait(35)
	_steer(Vector3.ZERO)
	_check(stage.finished, "o terraço encerra o jogo")
	await _wait(60)
	await _wait(60)
	_check(current_scene is Ending and Music.playing() == "menu", "a tela final aparece")
	_check(Progress.played >= played and played > 30.0, "com o tempo jogado (%s)" % Ending._clock(Progress.played))
	await _wait(300)
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_SPACE
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)
	await _wait(200)
	_check(current_scene is MainMenu and Progress.played == 0.0, "uma tecla volta ao menu")


func _kill_boss() -> void:
	var boss: Encounter = stage.get_node("Encontros/Vampiro")
	boss.wake()
	boss.ghouls[0].health = 5.0
	boss.ghouls[0].take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 400:
		player.health = 100.0
		await physics_frame
		if boss.defeated:
			break


func _test_state() -> void:
	var boss: Encounter = stage.get_node("Encontros/Vampiro")
	var bonfire: Node3D = stage.get_node("Fogueira")
	await _teleport(bonfire.global_position + Vector3(1.9, 0.1, 0))
	await _wait(5)
	await _press("stake")
	_check(bonfire.lit, "fogueira do saguão acende")
	await _teleport(BOSS)
	await _wait(5)
	var vampire: Vampire = boss.ghouls[0]
	_check(boss.awake and not stage.get_node("Nevoa").opened and Music.playing() == "vampiro" and main.hud.boss == vampire, "chegar perto desperta o vampiro: névoa, música e barra")
	player._invulnerable = 0.0
	player.health = 1.0
	player.take_hit(vampire, VampiroMoves.ATTACKS.combo)
	for i in 420:
		await physics_frame
		if player.state == Player.State.MOVE:
			break
	_check(player.flat_to(bonfire.global_position).length() < 2.5 and Progress.deaths == 1, "Matteo renasce na fogueira, e a morte conta")
	_check(not boss.awake and boss.ghouls[0].health == 2300.0 and stage.get_node("Nevoa").opened and Music.playing() == "exploracao", "o chefe recomeça inteiro e a névoa some")

	await _teleport(BOSS)
	await _wait(5)
	vampire = boss.ghouls[0]
	vampire.ai_enabled = false
	vampire.posture = 269.0
	vampire.take_hit(player, player.weapon.attacks[player.weapon.light])
	_check(vampire.state == Ghoul.State.BROKEN and vampire.can_be_staked(), "postura quebrada abre para a estaca")
	var before := vampire.health
	vampire.hold_for_stake()
	vampire.stake()
	_check(vampire.health == before - vampire.stake_damage and not vampire.is_gone(), "a estaca fere, mas ele não morre")

	# Leque de sangue: acerta parado, passa por quem esquiva.
	for dodging: bool in [false, true]:
		vampire._enter(Ghoul.State.CHASE)
		vampire.global_position = Vector3(0, 0, -80)
		await _teleport(Vector3(0, 0.1, -74))
		player._enter(Player.State.MOVE)
		player.health = 100.0
		player._invulnerable = 0.0
		vampire.face(Vector3.BACK)
		vampire.start_attack("cast")
		for i in 130:
			player.stamina = 100.0
			for bolt in boss.find_children("*", "BloodBolt", false, false):
				if dodging and bolt.velocity.normalized().dot(Vector3.BACK) > 0.99 and player.flat_to(bolt.global_position).length() < 1.9 and player.state == Player.State.MOVE and not bolt._spent:
					_steer(Vector3.RIGHT)
					Input.action_press("dodge")
			await physics_frame
		_steer(Vector3.ZERO)
		Input.action_release("dodge")
		_check((player.health < 100.0) != dodging, "o sangue %s" % ("não acerta quem esquiva" if dodging else "acerta quem fica parado"))

	# Névoa: sem corpo, nada o acerta, e ele reaparece perto.
	vampire._enter(Ghoul.State.CHASE)
	vampire.start_attack("mist")
	await _wait(15)
	before = vampire.health
	_check(vampire.take_hit(player, player.weapon.attacks[player.weapon.light]) == Fighter.HitResult.EVADED and vampire.health == before and not vampire.model.visible, "em névoa, nada o acerta")
	await _wait(40)
	_check(vampire.model.visible and vampire.collision_layer == 4 and vampire.flat_to(player.global_position).length() < 4.0, "a névoa o traz para perto")

	vampire._enter(Ghoul.State.CHASE)
	vampire.health = vampire.max_health * 0.5
	vampire.ai_enabled = true
	vampire.take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 120:
		await physics_frame
		if vampire.enraged:
			break
	_check(vampire.enraged and vampire.state == Ghoul.State.ROAR, "na metade da vida, ele se transforma")
	await _wait(100)
	_check(not vampire.model.sword.visible, "e larga o sabre")
	await _kill_boss()
	_check(boss.defeated and stage.get_node("PortaTerraco").opened and stage.get_node("Nevoa").opened and main.hud.boss == null, "vencê-lo abre o terraço")
	_check(is_instance_valid(vampire) and vampire.visible and vampire.model.visible, "o corpo do vampiro fica no chão")
	await _wait(60)
	boss.defeated = false
	boss.reset()
	stage.get_node("PortaTerraco").opened = false


## Regeneração de Dietrich e os cavaleiros que ele chama na segunda fase.
func _test_guards() -> void:
	var boss: Encounter = stage.get_node("Encontros/Vampiro")
	await _teleport(BOSS)
	await _wait(5)
	boss.wake()
	var vampire: Vampire = boss.ghouls[0]
	var blow: Dictionary = player.weapon.attacks[player.weapon.light]
	player._invulnerable = 999.0
	vampire.health = vampire.max_health * 0.8
	vampire.take_hit(player, blow)
	var hurt := vampire.health
	await _wait(int(vampire.regen_delay * 60) - 30)
	_check(vampire.health == hurt, "ferido, ele não se cura antes de %.0f s" % vampire.regen_delay)
	await _wait(30 + 180)
	_check(vampire.health > hurt + vampire.regen and vampire.health <= vampire.max_health, "sem apanhar, recupera vida devagar (%.0f em 3 s)" % (vampire.health - hurt))
	vampire.health -= 1.0
	hurt = vampire.health
	await _wait(120)
	_check(vampire.health <= hurt, "qualquer perda de vida, até a do fogo, recomeça a espera")
	_check(boss.minions.is_empty(), "na primeira fase, luta sozinho")

	vampire.health = vampire.max_health * 0.5 + 1.0
	vampire.take_hit(player, blow)
	for i in 900:
		player.health = 100.0
		await physics_frame
		if not boss.minions.is_empty():
			break
	_check(boss.minions.size() == 2 and boss.minions.all(func(minion: Ghoul) -> bool: return minion is KnightGhoul), "na segunda fase, chama dois cavaleiros")
	var knights := boss.minions.duplicate()
	_check(knights.all(func(knight: Ghoul) -> bool: return absf(knight.global_position.x) < 15.5 and knight.global_position.z < -65.5 and knight.global_position.z > -90.5), "que surgem dentro do salão")
	for i in 900:
		player.health = 100.0
		player._invulnerable = 999.0
		await physics_frame
	_check(vampire.health <= vampire.max_health * 0.5 + 0.01, "na segunda fase, a cura não passa da metade da vida")
	_check(boss.minions.size() == 2, "chama só uma vez")
	# Um cavaleiro morto na estaca não volta e não acaba a luta.
	knights[0].health = 1.0
	knights[0].take_hit(player, blow)
	_check(knights[0].state == Ghoul.State.DOWN, "sem vida, o cavaleiro cai e espera a estaca")
	knights[0].stake()
	await _wait(90)
	_check(boss.minions.size() == 1 and not boss.defeated, "vencer um cavaleiro não acaba a luta")
	var samples := player.samples
	await _kill_boss()
	await _wait(120)
	_check(boss.defeated and boss.minions.is_empty() and knights[1].is_gone(), "sem Dietrich, o outro cai também")
	_check(player.samples == samples + vampire.samples, "e só Dietrich rende amostras")
	# Morrer na luta leva os cavaleiros embora.
	boss.defeated = false
	boss.reset()
	boss.wake()
	boss.summon(boss.ghouls[0].guard, Vector3(4, 0, -80))
	await _wait(5)
	stage._reset_encounters()
	await _wait(5)
	_check(boss.minions.is_empty() and get_nodes_in_group("ghouls").filter(func(ghoul: Ghoul) -> bool: return ghoul is KnightGhoul).is_empty(), "recomeçar a luta os faz sumir")
	boss.defeated = false
	player._invulnerable = 0.0


## Robôs contra o chefe: um que só bate e um que esquiva. Confere golpes e mede a luta.
func _test_boss() -> void:
	var boss: Encounter = stage.get_node("Encontros/Vampiro")
	for careful: bool in [false, true]:
		await _teleport(BOSS)
		await _wait(150)
		# A vitória anterior abriu a porta do terraço: fecha, para a luta ficar no salão.
		stage.get_node("PortaTerraco").opened = false
		stage.get_node("PortaTerraco/Collision").disabled = false
		await _wait(5)
		boss.wake()
		var vampire: Vampire = boss.ghouls[0]
		var used := {}
		var hits := 0
		var damage := 0.0
		var frames := 0
		var broken := 0
		var last := ""
		while not boss.defeated and frames < 60 * 400:
			frames += 1
			if player.health < 100.0:
				hits += 1
				damage += 100.0 - player.health
			player.health = 100.0
			var now := ""
			match vampire.state:
				Ghoul.State.ATTACK: now = vampire.attack_name
				Ghoul.State.HOP: now = "mist" if vampire._in_mist else "recuo"
				Ghoul.State.BROKEN: now = "quebrado"
			if now and now != last:
				used[now] = used.get(now, 0) + 1
			last = now
			_boss_bot(vampire, careful, frames)
			await physics_frame
			if absf(vampire.global_position.x) > 16.0 or vampire.global_position.z < -91.0 or vampire.global_position.z > -64.5:
				_check(false, "vampiro saiu do salão em %s" % vampire.global_position)
				break
		_steer(Vector3.ZERO)
		for action: String in ["attack", "stake", "dodge"]:
			Input.action_release(action)
		print("       robô %s: %.0f s, %d golpes levados (%.0f de dano): %s" % [
			"cuidadoso" if careful else "apressado", frames / 60.0, hits, damage, used])
		_check(boss.defeated, "robô %s vence o vampiro" % ("cuidadoso" if careful else "apressado"))
		if careful:
			_check(VampiroMoves.ATTACKS.keys().all(func(attack: String) -> bool: return used.has(attack)) and used.has("mist"), "ele usa todos os golpes")
		boss.defeated = false
		await _wait(30)
		boss.reset()


func _boss_bot(vampire: Vampire, careful: bool, frame: int) -> void:
	for action: String in ["attack", "stake", "dodge"]:
		Input.action_release(action)
	if vampire.is_gone():
		return
	var away := player.flat_to(vampire.global_position)
	player.cursor = vampire.global_position
	var aim := away.normalized()
	if player.stake_candidate():
		if frame % 10 == 0:
			Input.action_press("stake")
		_steer(aim if away.length() > 1.6 else Vector3.ZERO)
		return
	if careful and vampire.state == Ghoul.State.ATTACK:
		for span: Array in vampire._attack.hits:
			if absf(vampire.state_time - (span[0] - 0.08)) < 0.02 and away.length() < 5.0:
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
	var places := {"JardimOeste": Vector3(-10.5, 0.1, -10), "JardimLeste": Vector3(10.4, 0.1, -7.5), "Recepcao": Vector3(0, 0.1, -16), "Saguao": Vector3(0, 0.1, -33),
		"Jantar": Vector3(-15.5, 0.1, -35.5), "JantarFome": Vector3(-20, 0.1, -30), "Cozinheiro": Vector3(-25.5, 0.1, -50), "Cozinha": Vector3(-17.5, 0.1, -51),
		"Galeria": Vector3(0, 0.1, -48), "GaleriaFome": Vector3(2, 0.1, -50), "Biblioteca": Vector3(15, 0.1, -35.5), "BibliotecaFundo": Vector3(29.6, 0.1, -33),
		"CriptaGuarda": Vector3(23.5, 0.1, -45), "Cripta": Vector3(21.5, 0.1, -58)}
	for name: String in places:
		var group: Encounter = stage.get_node("Encontros/" + name)
		await _teleport(places[name])
		if group.ambush:
			group.wake()
		var since := Progress.played
		var left := await _fight(group)
		_check(left == 0, "robô vence o grupo %s em %.0f s%s" % [name, Progress.played - since, "" if left == 0 else " (sobrou em %s)" % group.ghouls[0].global_position])


func _take_shots() -> void:
	RenderingServer.render_loop_enabled = false
	for encounter in stage.encounters:
		encounter.wake_distance = 0.0
	stage.get_node("Fogueira").ignite()
	if only in ["", "zona"]:
		await _shot("zona", Vector3(0, 0.1, 0), 60)
	await _wait(200)
	main.hud.clear_messages()
	for shot: Array in [["claymore", 1.5, -7.6], ["fachada", 0, -18], ["saguao", 0, -32], ["saguao_norte", 0, -39], ["jantar", -16, -36.5], ["jantar_oeste", -26, -38], ["cozinha", -23, -51], ["galeria", 0, -51],
			["biblioteca", 23.5, -36.5], ["cripta", 21.5, -52], ["brasao", 21.5, -58], ["porta_salao", 0, -58.5], ["salao", 0, -74], ["salao_norte", 0, -85]]:
		if only in ["", shot[0]]:
			await _shot(shot[0], Vector3(shot[1], 0.1, shot[2]), 20)
	for shot: Array in [["saudacao", "", 20], ["combo", "combo", 52], ["estocada", "thrust", 40], ["capa", "cape_spin", 46], ["sangue", "cast", 66], ["nevoa", "mist", 10],
			["transformacao", "transform", 110], ["garras", "claw_dash", 36], ["mergulho", "dive", 52], ["invocacao", "summon", 62], ["cavaleiros", "summon", 128], ["espadas", "summon", 260], ["morte", "death", 160], ["quebrado", "broken", 40]]:
		if only in ["", "chefe", shot[0]]:
			await _shot_boss(shot[0], shot[1], shot[2])
	if only in ["", "terraco"]:
		var boss: Encounter = stage.get_node("Encontros/Vampiro")
		if not boss.defeated:
			boss.reset()
			await _teleport(Vector3(0, 0.1, -72))
			await _kill_boss()
		await _wait(500)
		main.hud.clear_messages()
		await _shot("terraco", Vector3(0, 0.1, -96.5), 20)
	if only in ["", "final"]:
		Progress.played = 1534.0
		Progress.finish()
		await _wait(700)
		await _snap("final")


func _shot_boss(name: String, attack: String, frames: int) -> void:
	var boss: Encounter = stage.get_node("Encontros/Vampiro")
	boss.defeated = false
	stage._reset_encounters()
	main.hud.clear_messages()
	player.health = 100.0
	player._enter(Player.State.MOVE)
	await _teleport(Vector3(1.5, 0.1, -75))
	boss.wake()
	var vampire: Vampire = boss.ghouls[0]
	vampire.position = Vector3(-1, 0, -79.5 if attack in ["dive", "cast", "claw_dash", "thrust"] else -77.4)
	vampire.reset_physics_interpolation()
	vampire.face(vampire.flat_to(player.global_position))
	if attack in ["claw_dash", "dive"]:
		vampire.enraged = true
		vampire.model.sword.hide()
	if attack == "broken":
		vampire._break()
	elif attack == "transform":
		vampire._start_rage()
	elif attack == "summon":
		vampire.enraged = true
		vampire.model.sword.hide()
		vampire._wait = 0.0
	elif attack == "death":
		vampire.health = 1.0
		vampire.take_hit(player, player.weapon.attacks.light1)
	elif attack:
		vampire.start_attack(attack)
	player.cursor = vampire.global_position
	await _wait(frames)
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


## O caminho até as metades é do partida_test.
func _take_half(half: String, count: int) -> void:
	var ambush: Encounter = stage.get_node("Encontros/" + {"BrasaoAposentos": "AposentosEmboscada", "BrasaoCapela": "ProfanaEmboscada"}[half])
	await _teleport(stage.get_node(half).global_position + Vector3(0, 0.1, 1.2))
	await _wait(5)
	await _press("stake")
	_check(stage.halves == count and ambush.awake, "%s achado, com emboscada" % half)
	await _defeat(ambush)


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
