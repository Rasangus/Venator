extends SceneTree
## Confere as armas brancas, as de fogo e a recarga em estágios, com entradas simuladas.
## godot --headless --path . --fixed-fps 60 -s tests/weapons_test.gd
## Com -- --shots=pasta [--only=arma] (e sem --headless), salva imagens de cada arma.

var failures := 0
var shots := ""
var only := ""
var arena: Arena
var player: Player
var ghoul: Ghoul


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	if shots:
		_take_shots()
	else:
		_run()


func _run() -> void:
	seed(7)
	arena = load("res://scenes/arena_world.tscn").instantiate()
	root.add_child(arena)
	await physics_frame
	await physics_frame
	player = arena.player
	player.read_mouse = false

	# Armas brancas: [arma, distância, dano leve, dano pesado].
	for test: Array in [["sabre", 1.8, 18, 42], ["machado", 1.8, 38, 64], ["claymore", 2.9, 50, 84]]:
		await _reset(test[1])
		player.equip_melee(test[0])
		await _press("attack")
		await _wait(75)
		_check(ghoul.health == 100.0 - test[2], "%s: golpe leve tira %d (vida %d)" % [test[0], test[2], ghoul.health])
		await _reset(test[1])
		Input.action_press("sprint")
		await _press("attack")
		Input.action_release("sprint")
		await _wait(100)
		_check(ghoul.health == 100.0 - test[3], "%s: golpe pesado tira %d (vida %d)" % [test[0], test[3], ghoul.health])

	# Golpes leves até o ghoul levar stun (ou se ajoelhar).
	var to_stun := {}
	for id: String in PlayerMoves.WEAPONS:
		await _reset(1.7)
		ghoul.health = 1000.0
		var moves: Dictionary = PlayerMoves.WEAPONS[id]
		var move: String = moves.light
		to_stun[id] = 0
		while ghoul.state == Ghoul.State.CHASE and to_stun[id] < 20:
			ghoul.take_hit(player, moves.attacks[move])
			move = moves.attacks[move].next
			to_stun[id] += 1
	_check(to_stun == {"sabre": 5, "machado": 2, "claymore": 3}, "golpes leves até o stun: %s" % to_stun)

	var to_break := {}
	for id: String in ["sabre", "machado", "claymore"]:
		await _reset(1.7)
		player.equip_melee(id)
		ghoul.max_health = 1000.0
		ghoul.health = 1000.0
		var frames := 0
		while ghoul.state != Ghoul.State.BROKEN and frames < 1200:
			player.stamina = 100.0
			player.global_position = ghoul.global_position + Vector3(0, 0, 1.7)
			player.cursor = ghoul.global_position
			if frames % 4 == 0:
				Input.action_press("attack")
			else:
				Input.action_release("attack")
			frames += 1
			await physics_frame
		Input.action_release("attack")
		to_break[id] = frames / 60.0
	_check(to_break.machado < to_break.sabre * 0.7 and to_break.machado < to_break.claymore * 0.7,
		"machado desequilibra antes (sabre %.1f s, machado %.1f s, claymore %.1f s)" % [to_break.sabre, to_break.machado, to_break.claymore])

	var far := {}
	for id: String in ["machado", "claymore"]:
		await _reset(4.4)
		player.equip_melee(id)
		await _press("attack")
		await _wait(75)
		far[id] = ghoul.health
	_check(far.machado == 100.0 and far.claymore < 100.0, "claymore alcança onde o machado não chega (vida %d e %d)" % [far.claymore, far.machado])

	for id: String in ["machado", "claymore"]:
		await _reset(1.8)
		player.equip_melee(id)
		await _press("attack")
		await _wait(8)
		await _press("dodge")
		_check(player.state == Player.State.DODGE, "%s: esquiva cancela o golpe" % id)
		await _wait(60)
		_check(ghoul.health == 100.0, "%s: golpe cancelado não acerta" % id)
	await _reset(1.8)
	player.equip_gun("bacamarte")
	await _press("shoot")
	await _wait(4)
	await _press("dodge")
	await _wait(40)
	_check(ghoul.health == 100.0 and player.gun.ammo == 1, "esquiva cancela o tiro sem gastar a bala")

	# Troca de armas pelos botões de verdade.
	await _reset(6.0)
	player.equip_melee("sabre")
	player.equip_gun("flintlock")
	await _wheel(MOUSE_BUTTON_WHEEL_DOWN)
	_check(player.weapon.id == "machado", "roda para baixo passa ao machado")
	await _wheel(MOUSE_BUTTON_WHEEL_UP)
	_check(player.weapon.id == "sabre", "roda para cima volta ao sabre")
	_check(_visible_weapons() == 1, "só uma arma branca na mão")
	await _press("next_gun")
	_check(player.gun.id == "bacamarte", "X passa ao bacamarte")

	# Tiros.
	await _reset(8.0)
	player.equip_gun("flintlock")
	await _press("shoot")
	await _wait(50)
	_check(ghoul.health == 55.0 and player.gun.ammo == 0, "flintlock tira 45 a 8 m (vida %d)" % ghoul.health)
	await _press("shoot")
	await _wait(20)
	_check(player.state == Player.State.MOVE and ghoul.health == 55.0, "sem bala não atira")
	await _reset(1.8)
	player.equip_gun("bacamarte")
	await _press("shoot")
	await _wait(60)
	_check(ghoul.health == 5.0, "bacamarte tira 95 de perto (vida %d)" % ghoul.health)
	await _reset(5.0)
	await _press("shoot")
	await _wait(60)
	_check(ghoul.health > 50.0 and ghoul.health < 100.0, "bacamarte perde força a 5 m (vida %d)" % ghoul.health)
	await _reset(8.0)
	await _press("shoot")
	await _wait(60)
	_check(ghoul.health == 100.0, "bacamarte não alcança 8 m")
	await _reset(8.0)
	player.equip_gun("revolver")
	for i in 3:
		await _press("shoot")
		await _wait(30)
	_check(ghoul.health == 4.0 and player.gun.ammo == 3, "revólver: 3 tiros de 32, sobram 3 balas (vida %d)" % ghoul.health)

	# Tiro no aviso vermelho: stun em dobro, que interrompe o golpe.
	for test: Array in [["leap", "flintlock", 60.0, true], ["swipe", "flintlock", 30.0, false], ["leap", "revolver", 30.0, false]]:
		await _reset(5.0)
		player.equip_gun(test[1])
		ghoul.start_attack(test[0])
		await _wait(12)
		await _press("shoot")
		while player.state == Player.State.SHOOT and not player._done:
			await physics_frame
		_check(is_equal_approx(ghoul.posture, test[2]) and (ghoul.state == Ghoul.State.FLINCH) == test[3],
			"%s durante %s: stun %d%s" % [test[1], test[0], ghoul.posture, ", interrompe" if test[3] else ""])
	await _reset(2.0)
	ghoul.start_attack("leap")
	await _wait(5)
	ghoul.take_hit(player, PlayerMoves.WEAPONS.sabre.attacks.light1)
	_check(is_equal_approx(ghoul.posture, 12.0), "arma branca no aviso não dobra")
	await _reset(5.0)
	player.equip_gun("revolver")
	ghoul.start_attack("leap")
	await _wait(44)
	for i in 2:
		ghoul.take_hit(player, player.gun.hit_at(5.0))
	_check(ghoul.state == Ghoul.State.FLINCH, "dois tiros de revólver no aviso interrompem até no fim do preparo")

	# Mosquete e besta.
	await _reset(12.0)
	player.equip_gun("mosquete")
	ghoul.health = 160.0
	await _press("shoot")
	await _wait(60)
	_check(ghoul.health == 10.0, "mosquete tira 150 a 12 m (vida %d)" % ghoul.health)
	var strongest := 0.0
	for id: String in Gun.TABLE:
		if id not in ["mosquete", "besta"]:
			strongest = maxf(strongest, Gun.TABLE[id].damage)
	_check(Gun.TABLE.mosquete.damage > strongest, "mosquete é a arma de fogo mais forte")

	for creature: String in ["ghoul", "ghoul_domestico"]:
		await _reset(9.0)
		player.equip_gun("besta")
		ghoul.queue_free()
		ghoul.remove_from_group("ghouls")
		ghoul = load("res://scenes/%s.tscn" % creature).instantiate()
		ghoul.target = player
		ghoul.ai_enabled = false
		arena.add_child(ghoul)
		ghoul.global_position = player.global_position + Vector3(0, 0, -9)
		var samples := player.samples
		await _wait(3)
		await _press("shoot")
		await _wait(30)
		_check(ghoul.state == Ghoul.State.DYING and player.samples > samples, "virote mata %s na hora e rende amostra" % creature)
		await _wait(360)
		_check(ghoul.state == Ghoul.State.DYING, "%s não se levanta" % creature)
	ghoul.queue_free()
	for creature: String in ["lobisomem", "vampiro"]:
		await _reset(12.0)
		var boss: Boss = load("res://scenes/%s.tscn" % creature).instantiate()
		boss.target = player
		boss.ai_enabled = false
		arena.add_child(boss)
		boss.take_hit(player, player.gun.hit_at(5.0))
		_check(boss.max_health - boss.health == 240.0 and boss.is_active(), "virote tira 240 do %s sem matar" % creature)
		boss.health = 100.0
		boss.take_hit(player, player.gun.hit_at(5.0))
		_check(not boss.is_active(), "virote acaba com o %s sem vida" % creature)
		boss.free()
	await _reset(9.0)
	player.equip_gun("besta")
	await _press("shoot")
	await _wait(5)
	await _press("dodge")
	await _wait(40)
	_check(ghoul.health == 100.0 and player.gun.ammo == 1, "esquiva cancela a besta sem gastar o virote")

	await _test_aim_assist()

	# Recarga: acertar a faixa, esperar e errar.
	var fast := await _reload_stage("flintlock", "hit")
	var slow := await _reload_stage("flintlock", "wait")
	var jam := await _reload_stage("flintlock", "miss")
	var bolt := 0.0
	for i in 2:
		bolt += await _reload_stage("besta", "hit")
	_check(bolt > fast * 4.0 * 1.8, "besta demora bem mais: %.1f s, contra %.1f s da flintlock" % [bolt, fast * 4.0])
	_check(fast < slow and slow < jam, "acertar %.2f s < esperar %.2f s < errar %.2f s" % [fast, slow, jam])

	for id: String in Gun.TABLE:
		await _reset(12.0)
		player.equip_gun(id)
		player.gun.ammo = 0
		var stages: int = Gun.TABLE[id].stages.size()
		for i in stages:
			_check(player.gun.stage == i and not player.gun.can_fire(), "%s: estágio %d (%s)" % [id, i + 1, player.gun.stage_name()])
			await _press("reload")
			await _hit_zone()
		_check(player.gun.ammo == Gun.TABLE[id].capacity and player.gun.can_fire(), "%s: %d estágios deixam a arma cheia" % [id, stages])

	# Um estágio por vez, salvo entre esquivas e trocas de arma.
	await _reset(12.0)
	player.equip_gun("flintlock")
	player.gun.ammo = 0
	await _press("reload")
	await _hit_zone()
	await _wait(60)
	_check(player.state == Player.State.MOVE and player.gun.stage == 1, "para depois de um estágio")
	await _press("reload")
	await _wait(10)
	await _press("dodge")
	await _wait(40)
	_check(player.gun.stage == 1 and not player.gun.running, "esquivar perde só o estágio em andamento")
	for i in player.guns_found.size():
		await _press("next_gun")
	_check(player.gun.id == "flintlock" and player.gun.stage == 1, "o estágio continua salvo ao trocar de arma")

	await _reset(1.8)
	player.gun.ammo = 0
	ghoul.start_attack("swipe")
	await _press("reload")
	await _wait(80)
	_check(player.health < 100.0 and player.gun.stage == 0 and player.state == Player.State.MOVE, "levar golpe interrompe o estágio")

	await _reset(12.0)
	var free := await _walk()
	await _reset(12.0)
	player.gun.ammo = 0
	await _press("reload")
	var loading := await _walk()
	_check(loading < free * 0.5 and loading > 0.2, "recarregar deixa lento (%.1f m contra %.1f m)" % [loading, free])

	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## Segundos que um estágio leva quando o jogador acerta, espera ou erra.
func _reload_stage(id: String, how: String) -> float:
	await _reset(12.0)
	player.equip_gun(id)
	player.gun.ammo = 0
	await _press("reload")
	var frames := 2
	while player.gun.running:
		var gun := player.gun
		if how == "miss" and frames == 6:
			Input.action_press("reload")
		elif how == "hit" and gun.progress > gun.zone_start + gun.data.zone * 0.5:
			Input.action_press("reload")
		frames += 1
		await physics_frame
	Input.action_release("reload")
	await physics_frame
	return frames / 60.0


func _hit_zone() -> void:
	var gun := player.gun
	while gun.running and gun.progress < gun.zone_start + gun.data.zone * 0.4:
		await physics_frame
	await _press("reload")
	await _wait(2)


func _walk() -> float:
	var from := player.global_position
	Input.action_press("move_right")
	await _wait(40)
	Input.action_release("move_right")
	return from.distance_to(player.global_position)


func _visible_weapons() -> int:
	var count := 0
	for held: Node3D in player.get_node(player.melee_hand).get_children():
		count += int(held.visible and not held.is_queued_for_deletion())
	return count


func _take_shots() -> void:
	seed(3)
	var main: Node = load("res://scenes/arena.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	root.size = Vector2i(1280, 720)
	arena = main.get_node("WorldView/World")
	player = arena.player
	player.read_mouse = false
	RenderingServer.render_loop_enabled = false
	await _wait(5)
	for id: String in PlayerMoves.WEAPONS:
		if only and only != id:
			continue
		var moves: Dictionary = PlayerMoves.WEAPONS[id].attacks
		await _reset(2.0)
		player.equip_melee(id)
		await _wait(30)
		await _shot(id + "_0")
		for attack: String in [player.weapon.light, moves[player.weapon.light].next, player.weapon.heavy]:
			for moment: float in [moves[attack].hit[0] - 0.08, moves[attack].hit[1]]:
				await _reset(2.0)
				player._start_attack(attack)
				await _wait(roundi(moment * 60) - 1)
				await _shot("%s_%s_%d" % [id, attack, roundi(moment * 100)])
	for id: String in Gun.TABLE:
		if only and only != id:
			continue
		await _reset(3.0)
		player.equip_gun(id)
		player._start_shoot()
		await _wait(roundi(Gun.TABLE[id].fire * 60) - 2)
		await _shot(id + "_mira")
		await _wait(3)
		await _shot(id + "_tiro")
		await _reset(3.0)
		ghoul.start_attack("leap")
		player._start_shoot()
		await _wait(roundi(Gun.TABLE[id].fire * 60) + 5)
		await _shot(id + "_aviso")
		await _reset(6.0)
		player.gun.ammo = 0
		player.gun.stage = Gun.TABLE[id].stages.size() / 2
		await _press("reload")
		await _wait(36)
		await _shot(id + "_recarga")
	await _press("reload")
	await _wait(6)
	await _shot("trava")
	quit()


func _shot(file: String) -> void:
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(file + ".png"))
	RenderingServer.render_loop_enabled = false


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


func _wheel(button: MouseButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
	await _wait(3)


func _press(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1


## Com a mira solta, o tiro se corrige para o inimigo mais próximo a até 5 graus de cada lado.
func _test_aim_assist() -> void:
	var ray: Vector3 = -player.camera_rig.camera.global_basis.z
	for id: String in Gun.TABLE:
		var reach: float = Gun.TABLE[id].range
		var missed := 0
		var shots := 0
		var before := 0
		# O cursor no corpo do inimigo, como o jogador o vê, dos pés à cabeça e em toda volta.
		for turn in 8:
			for share: float in [0.35, 0.9]:
				for height: float in [0.1, 0.9, 1.5]:
					await _reset(reach * share)
					player.equip_gun(id)
					player.gun.refill()
					var away := Vector3.FORWARD.rotated(Vector3.UP, TAU * turn / 8.0) * reach * share
					ghoul.global_position = player.global_position + away
					if player.wall_between(ghoul.global_position):
						continue
					player.cursor = ghoul.global_position + Vector3.UP * height - ray * (height / ray.y)
					shots += 1
					if rad_to_deg(player.flat_to(player.cursor).angle_to(away)) >= 14.0:
						before += 1
					player._start_shoot()
					await _wait(roundi(Gun.TABLE[id].fire * 60) + 3)
					if ghoul.health == 100.0:
						missed += 1
		_check(missed == 0, "%s: cursor no corpo acerta em qualquer direção (%d erros em %d; antes, %d)" % [id, missed, shots, before])

	for side: float in [-1.0, 1.0]:
		# A beira do corpo fica a mais ou menos 2 graus do centro, a 10 m.
		for degrees: float in [6.5, 12.0]:
			await _reset(10.0)
			player.equip_gun("revolver")
			player.cursor = player.global_position + Vector3(0, 0, -10).rotated(Vector3.UP, deg_to_rad(degrees * side))
			# Conta a mira no chão e na altura da arma: por isso os dois lados não são iguais.
			var off: float = player._off_aim(ghoul, player.flat_to(ghoul.global_position))
			player._start_shoot()
			await _wait(12)
			_check((ghoul.health < 100.0) == (off <= 5.0), "tiro a %.0f graus (%.1f da beira do corpo): %s" % [degrees * side, off, "acerta" if ghoul.health < 100.0 else "passa"])

	await _reset(10.0)
	var near: Ghoul = ghoul
	var far: Ghoul = load("res://scenes/ghoul.tscn").instantiate()
	far.ai_enabled = false
	far.target = player
	arena.add_child(far)
	far.health = 100.0
	near.global_position = player.global_position + Vector3(0, 0, -8).rotated(Vector3.UP, deg_to_rad(5))
	far.global_position = player.global_position + Vector3(0, 0, -12).rotated(Vector3.UP, deg_to_rad(-5))
	await _wait(2)
	player.cursor = player.global_position + Vector3(0, 0, -5)
	player._start_shoot()
	await _wait(12)
	_check(near.health < 100.0 and far.health == 100.0, "entre dois, o tiro vai no mais próximo")
	await _wait(40)
	var left := near.health
	player.gun.refill()
	player.cursor = far.global_position
	player._start_shoot()
	await _wait(12)
	_check(far.health < 100.0 and near.health == left, "com o cursor em cima do outro, vai nele")
	far.free()
