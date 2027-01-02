extends SceneTree
## Confere as regras do combate com entradas simuladas, sem IA, e depois deixa um robô lutar.
## godot --headless --path . --fixed-fps 60 -s tests/combat_test.gd

var failures := 0
var arena: Arena
var player: Player
var ghoul: Ghoul


func _initialize() -> void:
	_run()


func _run() -> void:
	seed(7)
	arena = load("res://scenes/arena_world.tscn").instantiate()
	root.add_child(arena)
	await physics_frame
	await physics_frame
	player = arena.player
	player.read_mouse = false

	await _reset(1.6)
	await _press("attack")
	await _wait(30)
	_check(ghoul.health == 82.0, "golpe leve acerta uma vez (vida %d)" % ghoul.health)
	_check(player.stamina < 100.0, "golpe gasta fôlego")

	await _reset(1.6)
	for i in 3:
		await _press("attack")
		await _wait(24)
	await _wait(20)
	_check(ghoul.health == 37.0, "sequência de três golpes (vida %d)" % ghoul.health)

	await _reset(1.8)
	Input.action_press("sprint")
	await _press("attack")
	Input.action_release("sprint")
	await _wait(60)
	_check(ghoul.health == 58.0 and ghoul.posture > 30.0, "golpe pesado (vida %d)" % ghoul.health)

	await _reset(1.8)
	Input.action_press("sprint")
	await _press("attack")
	Input.action_release("sprint")
	await _wait(15)
	await _press("dodge")
	_check(player.state == Player.State.DODGE, "esquiva cancela o golpe pesado no meio")
	await _wait(60)
	_check(ghoul.health == 100.0, "golpe cancelado não acerta")

	await _reset(1.8)
	Input.action_press("sprint")
	await _press("attack")
	Input.action_release("sprint")
	await _press("attack")
	await _wait(75)
	_check(ghoul.health == 40.0, "clique cedo no golpe pesado não se perde (vida %d)" % ghoul.health)

	await _reset(8.0)
	await _press("attack")
	Input.action_press("move_left")
	await _wait(18)
	_check(player.state == Player.State.MOVE, "andar encerra a recuperação do golpe")
	Input.action_release("move_left")

	await _reset(1.8)
	player.cursor = player.global_position + Vector3(0, 0, 5)
	await _press("attack")
	await _wait(30)
	_check(ghoul.health == 100.0 and player.facing().z > 0.9, "golpe sai na direção do cursor")

	await _reset(1.8)
	ghoul.start_attack("swipe")
	await _wait(60)
	_check(player.health == 82.0, "garra acerta quem fica parado (vida %d)" % player.health)

	for level: int in [1, 2]:
		await _reset(1.8)
		player.armor = level
		ghoul.start_attack("swipe")
		await _wait(60)
		_check(is_equal_approx(player.health, 100.0 - 18.0 * [1.0, 0.75, 0.6][level]),
			"armadura nível %d reduz o dano (vida %.1f)" % [level, player.health])
	player.armor = 0

	await _reset(1.8)
	ghoul.start_attack("swipe")
	await _wait(28)
	Input.action_press("move_left")
	await _press("dodge")
	await _wait(40)
	Input.action_release("move_left")
	_check(player.health == 100.0, "esquiva lateral evita a garra")

	await _reset(1.8)
	ghoul.start_attack("swipe")
	await _wait(29)
	await _press("parry")
	await _wait(16)
	_check(player.health == 100.0 and ghoul.state == Ghoul.State.PARRIED, "aparar na hora certa")

	await _reset(1.8)
	ghoul.start_attack("swipe")
	await _wait(18)
	await _press("parry")
	await _wait(27)
	_check(player.health == 100.0 and ghoul.state == Ghoul.State.PARRIED, "aparar com folga antes do golpe")

	await _reset(1.8)
	ghoul.start_attack("swipe")
	await _press("parry")
	await _wait(60)
	_check(player.health < 100.0, "aparar cedo demais falha")

	# Prioridade: o aparar sai no quadro seguinte, seja qual for a ação em curso.
	for id: String in player.melee_found.duplicate():
		player.equip_melee(id)
		for heavy: bool in [false, true]:
			var attack: Dictionary = player.weapon.attacks[player.weapon.heavy if heavy else player.weapon.light]
			var late := roundi(attack.total * 60) - 3
			var slow := 0
			# Do preparo à recuperação.
			for frame: int in range(2, late, 5):
				await _reset(8.0)
				player._parry_wait = 0.0
				player._start_attack(player.weapon.heavy if heavy else player.weapon.light)
				await _wait(frame)
				await _press("parry")
				if player.state != Player.State.PARRY:
					slow += 1
			_check(slow == 0, "%s: aparar corta o golpe %s em qualquer ponto (%d atrasos)" % [id, "pesado" if heavy else "leve", slow])
	player.equip_melee("sabre")
	for action: String in ["tiro", "recarga", "cura", "fogo_grego", "agua_benta", "cruz", "esquiva", "impacto"]:
		await _reset(1.8)
		player._parry_wait = 0.0
		player.health = 50.0
		player.fires = 2
		player.waters = 2
		player.cross_wait = 0.0
		player.gun.refill()
		match action:
			"tiro": player._start_shoot()
			"recarga":
				player.gun.ammo = 0
				player._press_reload()
			"cura": player._enter(Player.State.HEAL, "heal")
			"cruz": player._enter(Player.State.CROSS, "cross")
			"esquiva": player._start_dodge()
			"impacto": player.freeze(0.3)
			_: player._start_throw(action)
		await _wait(3)
		_check(action == "impacto" or player.state != Player.State.MOVE, "%s começou" % action)
		await _press("parry")
		_check(player.state == Player.State.PARRY, "aparar corta na hora: " + action)
		_check(player.health == 50.0 and player.fires == 2 and player.waters == 2 and player.heals == player.max_heals and player._marker == null, "%s: cortar não gasta nada" % action)
	player.gun.refill()

	# Um golpe pesado errado não impede de aparar a garra que chega.
	await _reset(1.8)
	ghoul.start_attack("swipe")
	await _wait(20)
	player._parry_wait = 0.0
	player._start_attack(player.weapon.heavy)
	await _wait(9)
	await _press("parry")
	await _wait(16)
	_check(player.health == 100.0 and ghoul.state == Ghoul.State.PARRIED, "no meio do golpe pesado, apara a garra")

	# Apertar sem parar: o aparar cobre só uma parte pequena do tempo.
	await _reset(8.0)
	var covered := 0
	for i in 240:
		if i % 6 == 0:
			await _press("parry")
		else:
			await _wait(1)
		if player.state == Player.State.PARRY:
			covered += 1
	_check(covered > 10 and covered < 40, "aparar repetido não protege (%d de 240 quadros)" % covered)
	await _wait(70)
	await _press("parry")
	await _wait(2)
	_check(player.state == Player.State.PARRY, "passada a pausa, apara de novo")

	await _reset(5.0)
	ghoul.start_attack("leap")
	await _wait(50)
	await _press("parry")
	await _wait(30)
	_check(player.health == 72.0, "salto não pode ser aparado (vida %d)" % player.health)

	await _reset(1.8)
	ghoul.posture = 80.0
	ghoul.start_attack("swipe")
	await _wait(29)
	await _press("parry")
	await _wait(40)
	_check(ghoul.state == Ghoul.State.BROKEN and player.stake_candidate() == ghoul, "aparar quebra a postura")
	var broken := ghoul
	await _press("stake")
	await _wait(150)
	_check(_is_corpse(broken) and player.state == Player.State.MOVE, "estaca mata o ghoul ajoelhado e o corpo fica")

	await _reset(1.6)
	ghoul.health = 10.0
	await _press("attack")
	await _wait(40)
	_check(ghoul.state == Ghoul.State.DOWN, "sem vida, o ghoul cai")
	await _wait(390)
	_check(ghoul.is_active() and ghoul.health == ghoul.rise_health, "sem estaca, ele se levanta")
	ghoul.health = 10.0
	player.cursor = ghoul.global_position
	player.global_position = ghoul.global_position + Vector3(0, 0, 1.6)
	await _press("attack")
	await _wait(50)
	var fallen := ghoul
	await _press("stake")
	await _wait(150)
	_check(_is_corpse(fallen), "estaca mata o ghoul caído e o corpo fica")
	await _reset(1.8)
	await _wait(2)
	_check(not is_instance_valid(fallen), "recomeçar a luta limpa os corpos")

	await _reset(8.0)
	player.health = 30.0
	await _press("heal")
	await _wait(70)
	_check(player.health == 75.0 and player.heals == 2, "cura recupera vida e gasta um frasco")
	await _press("lock_on")
	_check(player.lock_target == ghoul, "Q trava no ghoul")
	await _press("lock_on")
	_check(player.lock_target == null, "Q de novo solta")

	await _reset(1.8)
	player.health = 5.0
	ghoul.start_attack("swipe")
	await _wait(60)
	_check(player.state == Player.State.DEAD, "Matteo morre sem vida")
	_check(player.health == 0.0 and player._melee_mount.visible, "cai de joelhos ainda com a arma")
	await _wait(70)
	_check(not player._melee_mount.visible and is_instance_valid(player._dropped_weapon), "a arma cai da mão")
	for i in 360:
		if player.state == Player.State.MOVE:
			break
		await _wait(1)
	_check(player.state == Player.State.MOVE and player.health == 100.0, "a luta recomeça")

	player.armor = 0
	for count: int in [1, 3]:
		await _bot_fight(count)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _is_corpse(body: Ghoul) -> bool:
	return is_instance_valid(body) and body.visible and body.is_gone() and not body.is_in_group("ghouls") \
			and body.model.scale.x > 0.99 and body.collision_layer == 0


## Um jogador razoável: trava, apara ou esquiva quando vê o ataque e revida.
func _bot_fight(count: int) -> void:
	arena.ghoul_count = count
	arena.start()
	await _wait(2)
	var frames := 0
	var hits_taken := 0
	var last_health := player.health
	var attacks := 0
	var seen := {}
	while arena.restart_in < 0.0 and frames < 60 * 90:
		frames += 1
		await physics_frame
		if player.health < last_health:
			hits_taken += 1
		last_health = player.health
		var near := player._find_lock(player.global_position)
		for other: Ghoul in get_nodes_in_group("ghouls"):
			if other.state == Ghoul.State.ATTACK and not seen.has([other, frames - roundi(other.state_time * 60)]):
				if other.state_time < 0.02:
					attacks += 1
		var move := Vector2.ZERO
		if player.stake_candidate():
			_tap("stake")
		elif near:
			player.cursor = near.global_position
			var distance := player.flat_to(near.global_position).length()
			var threat := near.state == Ghoul.State.ATTACK
			if threat and near.attack_name == "leap" and absf(near.state_time - 0.8) < 0.01:
				_tap("dodge")
			elif threat and near.attack_name != "leap" and near.state_time > 0.47 and near.state_time < 0.5 and randf() < 0.6:
				_tap("parry")
			elif distance > 2.1:
				var to := player.flat_to(near.global_position).normalized().rotated(Vector3.UP, -player.camera_rig.rotation.y)
				move = Vector2(to.x, to.z)
			elif not threat and player.stamina > 30.0 and frames % 20 == 0:
				_tap("attack")
		_steer(move)
	_steer(Vector2.ZERO)
	var won := player.state != Player.State.DEAD and arena.restart_in >= 0.0
	print("robô   %d ghoul(s): %s em %.0f s, %d ataques, %d golpes sofridos, vida %d" % [
		count, "venceu" if won else ("morreu" if arena.restart_in >= 0.0 else "TEMPO ESGOTADO"), frames / 60.0, attacks, hits_taken, player.health])
	_check(arena.restart_in >= 0.0, "luta contra %d termina" % count)
	if won:
		_check(player.armor == 1, "vencer dá o sobretudo")


func _steer(move: Vector2) -> void:
	for pair: Array in [["move_left", -move.x], ["move_right", move.x], ["move_forward", -move.y], ["move_back", move.y]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _reset(distance: float) -> void:
	arena.ghoul_count = 1
	arena.start()
	ghoul = get_first_node_in_group("ghouls")
	ghoul.ai_enabled = false
	ghoul.health = 100.0 # valor redondo, para conferir o dano de cada golpe
	ghoul.global_position = player.global_position + Vector3(0, 0, -distance)
	ghoul.face(Vector3.BACK)
	ghoul.reset_physics_interpolation()
	player.face(Vector3.FORWARD)
	player.cursor = ghoul.global_position
	await _wait(4)


func _tap(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)


func _press(action: String) -> void:
	await _tap(action)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
