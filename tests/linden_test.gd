extends SceneTree
## Van Der Linden, o chefe da cidade: entrada, golpes, virote devolvido, armadilhas, recarga, segunda fase, morte e a porta do hospital.
## godot --headless --path . --fixed-fps 60 -s tests/linden_test.gd
## Com -- --part=golpes, luta ou luta_branca, roda só uma parte. --semente=N: outro acaso.
## Com -- --shots=pasta (e sem --headless), só salva imagens; --only=nome,nome escolhe.

const START := Vector3(17, 0.1, -114.6)

var failures := 0
var shots := ""
var only := ""
var part := ""
var luck := 5
var main: Node
var stage: City
var player: Player
var boss: Encounter
## Golpes vistos nas lutas do robô.
var seen := {}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
		elif arg.begins_with("--semente="):
			luck = int(arg.trim_prefix("--semente="))
	RenderingServer.render_loop_enabled = shots.is_empty()
	_run()


func _run() -> void:
	ItemScene.enabled = false
	seed(luck)
	Progress.save_path = "user://teste_linden%s.save" % part
	change_scene_to_file(Progress.CITY)
	await _wait(3)
	main = current_scene
	stage = main.get_node("WorldView/World")
	player = stage.player
	boss = stage.get_node("Encontros/Linden")
	player.read_mouse = false
	await _wait(5)
	if shots:
		await _take_shots()
		quit()
		return
	if part in ["", "golpes"]:
		await _test_moves()
	for shooting: bool in [true, false]:
		if part == "" or part == ("luta" if shooting else "luta_branca"):
			await _test_duel(shooting)
	if part == "":
		_check(LindenMoves.ATTACKS.keys().all(func(attack: String) -> bool: return seen.has(attack)), "nas duas lutas, ele usa todos os golpes")
	DirAccess.remove_absolute(Progress.save_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _fresh(linden: Linden, away := 7.0) -> void:
	Linden.clear_field(self)
	linden._reloading = false
	linden._left = 3
	linden._enter(Ghoul.State.CHASE)
	linden.ai_enabled = false
	linden.velocity = Vector3.ZERO
	linden.global_position = Vector3(17, 0, -126)
	linden.face(Vector3.BACK)
	player._enter(Player.State.MOVE)
	player.health = player.max_health
	player.stamina = player.max_stamina
	player._invulnerable = 0.0
	player._parry_wait = 0.0
	await _teleport(Vector3(17, 0.1, -126 + away))
	await _wait(20)


func _test_moves() -> void:
	var bonfire: Bonfire = stage.get_node("FogueiraHospital")
	await _teleport(bonfire.global_position + Vector3(1.9, 0.1, 0))
	await _wait(5)
	await _press("stake")
	_check(bonfire.lit, "a fogueira antes da luta acende")
	await _wait(120)
	_check(not stage.in_combat(), "e ninguém ataca quem está nela")
	var linden: Linden = boss.ghouls[0]
	_check(linden.take_hit(player, Gun.new("flintlock").hit_at(3.0)) == Fighter.HitResult.EVADED and not boss.awake, "da rua, nenhum tiro o acerta nem o desperta")
	await _teleport(START)
	await _wait(5)
	_check(boss.awake and not stage.get_node("Nevoa").opened and not stage.get_node("Nevoa2").opened and main.hud.boss == linden and Music.playing() == "cacador",
		"entrar no pátio começa a luta: névoa, música e barra")

	for attack: String in LindenMoves.ATTACKS:
		var away := 1.9 if attack in ["slash", "kick"] else 7.0
		await _fresh(linden, away)
		linden.start_attack(attack)
		await _wait(200 if attack != "traps" else 60)
		if attack != "traps":
			_check(player.health < player.max_health, "%s acerta quem fica parado (%.0f)" % [attack, player.max_health - player.health])

	# Aparar devolve o virote.
	await _fresh(linden)
	var before := linden.health
	linden.start_attack("twin")
	player.cursor = linden.global_position
	var pressed := false
	for i in 90:
		Input.action_release("parry")
		for bolt: HunterBolt in get_nodes_in_group(HunterBolt.GROUP):
			if not pressed and bolt.global_position.distance_to(player.global_position) < 4.0:
				pressed = true
				Input.action_press("parry")
		await physics_frame
		if linden.health < before:
			break
	Input.action_release("parry")
	_check(player.health == player.max_health and linden.health <= before - 40.0, "aparado, o virote volta e o fere")

	# O tiro marcado erra quem sai da linha.
	await _fresh(linden)
	linden.start_attack("pierce")
	await _wait(60)
	_steer(Vector3.RIGHT)
	await _wait(40)
	_steer(Vector3.ZERO)
	await _wait(20)
	_check(player.health == player.max_health, "sair da linha marcada evita o tiro longo")

	# Armadilhas.
	await _fresh(linden)
	linden.start_attack("traps")
	await _wait(100)
	var traps := get_nodes_in_group(HunterTrap.GROUP)
	_check(traps.size() == 3 and traps.all(func(trap: HunterTrap) -> bool: return trap.is_ready()), "três armadilhas abertas no chão")
	await _teleport(traps[0].global_position + Vector3.UP * 0.1)
	await _wait(5)
	_check(player.health < player.max_health and get_nodes_in_group(HunterTrap.GROUP).size() == 2, "fecham em quem pisa")

	# Recarga.
	await _fresh(linden, 9.0)
	linden._left = 0
	linden.ai_enabled = true
	await _wait(5)
	_check(linden.state == Ghoul.State.DAZED and linden._reloading, "sem virotes, ajoelha para armar as bestas")
	before = linden.health
	_check(linden.take_hit(player, player.weapon.attacks[player.weapon.light]) == Fighter.HitResult.HIT and linden.state == Ghoul.State.DAZED and linden.health < before, "apanhando sem reagir")
	await _wait(145)
	_check(not linden._reloading and linden._left > 0, "e volta com elas armadas")

	# Salto de lado.
	await _fresh(linden, 2.2)
	linden.ai_enabled = true
	linden._dodge_wait = 0.0
	linden._wait = 5.0
	before = linden.health
	player.cursor = linden.global_position
	await _press("attack")
	await _wait(8)
	_check(linden.state == Ghoul.State.HOP and linden._side != Vector3.ZERO, "salta de lado quando Matteo golpeia")
	await _wait(40)

	# Segunda fase.
	await _fresh(linden)
	linden.ai_enabled = true
	linden.health = linden.max_health * 0.5
	linden.take_hit(player, player.weapon.attacks[player.weapon.light])
	for i in 120:
		await physics_frame
		if linden.enraged:
			break
	_check(linden.enraged and linden.state == Ghoul.State.ROAR, "na metade da vida, começa a segunda fase")
	await _wait(140)
	_check(linden.state != Ghoul.State.ROAR, "e ele volta a lutar")

	# Morrer recomeça tudo.
	await _fresh(linden)
	linden.start_attack("rain")
	await _wait(70)
	player.health = 1.0
	player._invulnerable = 0.0
	player.take_hit(linden, Linden.PIERCE)
	for i in 420:
		await physics_frame
		if player.state == Player.State.MOVE and not stage.busy:
			break
	_check(player.flat_to(bonfire.global_position).length() < 2.5, "Matteo renasce na fogueira da rua")
	linden = boss.ghouls[0]
	_check(linden.health == linden.max_health and not boss.awake and stage.get_node("Nevoa").opened and main.hud.boss == null
		and get_nodes_in_group(HunterTrap.GROUP).is_empty() and get_nodes_in_group(BoltRain.GROUP).is_empty(), "Linden recomeça inteiro, sem nada dele no chão")


## Robô que apara, esquiva e bate, contra o chefe inteiro.
func _test_duel(shooting: bool) -> void:
	boss.defeated = false
	stage._reset_encounters()
	player.health = player.max_health
	await _teleport(START)
	await _wait(5)
	var linden: Linden = boss.ghouls[0]
	var used := {}
	var hits := 0
	var damage := 0.0
	var frames := 0
	var last := ""
	while not boss.defeated and frames < 60 * 400:
		frames += 1
		if player.health < player.max_health:
			hits += 1
			damage += player.max_health - player.health
		player.health = player.max_health
		var now := linden.attack_name if linden.state == Ghoul.State.ATTACK else "reload" if linden._reloading else str(Ghoul.State.find_key(linden.state)) if linden.state != Ghoul.State.CHASE else ""
		if now and now != last:
			used[now] = used.get(now, 0) + 1
		last = now
		_bot(linden, frames, shooting)
		await physics_frame
		var at := linden.global_position
		if at.x < 1.5 or at.x > 32.5 or at.z < -134.5 or at.z > -111.5 or at.y < -0.5:
			_check(false, "Linden saiu do pátio em %s" % at)
			break
	_steer(Vector3.ZERO)
	for action: String in ["attack", "stake", "dodge", "shoot", "parry"]:
		Input.action_release(action)
	print("       %s tiros: %.0f s, %d golpes levados (%.0f de dano): %s" % ["com" if shooting else "sem", frames / 60.0, hits, damage, used])
	_check(boss.defeated, "o robô vence")
	# Uma luta só pode acabar sem algum deles, por sorteio.
	seen.merge(used)
	_check(LindenMoves.ATTACKS.keys().filter(func(attack: String) -> bool: return used.has(attack)).size() >= 5, "ele varia os golpes")
	await _wait(60)
	_check(stage.get_node("Nevoa").opened and main.hud.boss == null and get_nodes_in_group(HunterTrap.GROUP).is_empty(), "a névoa se abre e as armadilhas somem")


func _bot(linden: Linden, frame: int, shooting: bool) -> void:
	for action: String in ["attack", "stake", "dodge", "shoot", "parry"]:
		Input.action_release(action)
	if linden.is_gone():
		return
	var away := player.flat_to(linden.global_position)
	var aim := away.normalized()
	player.cursor = linden.global_position
	if player.stake_candidate():
		if frame % 10 == 0:
			Input.action_press("stake")
		_steer(aim if away.length() > 1.6 else Vector3.ZERO)
		return
	for bolt: HunterBolt in get_nodes_in_group(HunterBolt.GROUP):
		if not bolt._returned and not bolt._spent and bolt.global_position.distance_to(player.global_position) < 3.2:
			Input.action_press("parry" if bolt.hit.parryable else "dodge")
			return
	if linden.state == Ghoul.State.ATTACK and linden.attack_name in ["slash", "kick"] and away.length() < 3.0:
		for span: Array in linden._attack.hits:
			if absf(span[0] - linden.state_time - 0.12) < 0.02:
				Input.action_press("parry" if linden._attack.parryable else "dodge")
				return
	# Contorna armadilhas e círculos.
	for thing: Node3D in get_nodes_in_group(HunterTrap.GROUP) + get_nodes_in_group(BoltRain.GROUP):
		var gap := -player.flat_to(thing.global_position)
		if gap.length() < 1.9:
			aim = (aim + gap.normalized() * 1.5 + gap.normalized().cross(Vector3.UP)).normalized()
			_steer(aim)
			return
	if shooting and frame % 200 == 0 and away.length() > 3.0:
		player.gun.refill()
		Input.action_press("shoot")
	_steer(aim if away.length() > 1.6 else Vector3.ZERO)
	if frame % 25 == 0 and away.length() < 2.3:
		Input.action_press("attack")


func _take_shots() -> void:
	var linden: Linden = boss.ghouls[0]
	await _wait(300)
	main.hud.clear_messages()
	if _wants("fogueira"):
		stage.get_node("FogueiraHospital").ignite()
		await _teleport(Vector3(17.5, 0.1, -110))
		await _wait(20)
		await _save("fogueira")
	await _teleport(START)
	await _wait(5)
	for shot: Array in [["twin", 72], ["fan", 66], ["pierce", 72], ["slash", 30], ["kick", 34], ["traps", 90], ["reload", 50], ["enrage", 80], ["rain", 125]]:
		if not _wants(shot[0]):
			continue
		linden.enraged = shot[0] in ["enrage", "rain"]
		await _fresh(linden, 2.2 if shot[0] in ["slash", "kick"] else 6.0)
		player._invulnerable = 9.0
		match shot[0]:
			"reload": linden._reload()
			"enrage": linden._start_rage()
			_: linden.start_attack(shot[0])
		await _wait(shot[1])
		await _save(shot[0])


func _wants(name: String) -> bool:
	return only.is_empty() or name in only.split(",")


func _save(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	await _wait(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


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
