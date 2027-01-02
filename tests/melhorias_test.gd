extends SceneTree
## Amostras, painel de melhorias e perda ao morrer, na Ponte Carlos.
## godot --headless --path . --fixed-fps 60 -s tests/melhorias_test.gd
## Com -- --shots=pasta (e sem --headless), só salva imagens; com --only=painel ou chao, só uma.

var failures := 0
var shots := ""
var only := ""
var main: Node
var stage: Bridge
var player: Player


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	# Precisa de --fixed-fps: sem desenhar, os quadros de espera passam rápido.
	RenderingServer.render_loop_enabled = shots == ""
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd cuida delas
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
	await _test_gain()
	await _test_panel()
	_test_numbers()
	await _test_growth()
	_test_bosses()
	await _test_loss()
	_test_progress()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_gain() -> void:
	var first: Encounter = stage.get_node("Encontros/Primeiro")
	await _teleport(Vector3(-1, 0.1, -10.5))
	await _wait(5)
	var ghoul := first.ghouls[0]
	ghoul.ai_enabled = false
	for i in 2:
		ghoul.health = 1.0
		ghoul.take_hit(player, player.weapon.attacks[player.weapon.light])
		await _wait(5)
		_check(ghoul.state == Ghoul.State.DOWN and player.samples == 0, "ghoul caído ainda não rende amostra (%d)" % (i + 1))
		if i == 0:
			await _wait(380)
			_check(ghoul.is_active(), "ele se levanta")
	await _wait(40)
	await _teleport(ghoul.stake_point() + Vector3(0.9, 0.1, 0))
	await _press("stake")
	await _wait(100)
	_check(player.samples == 1, "a estaca rende uma amostra, uma vez só (%d)" % player.samples)
	var boss: Ghoul = load("res://scenes/lobisomem.tscn").instantiate()
	_check(boss.samples == 5, "lobisomem rende cinco amostras")
	boss.free()


func _test_panel() -> void:
	var panel: UpgradePanel = main.hud.upgrades
	await _teleport(Vector3(-0.5, 0.1, -46))
	await _wait(5)
	await _press("stake")
	_check(not panel.visible, "acender a fogueira não abre o painel")
	await _wait(5)
	player.samples = 11
	await _press("stake")
	await _wait(175)
	_check(panel.visible and stage.busy and not player.controls_enabled, "descansar abre o painel")
	await _press("stake")
	_check(player.skills.vida == 1 and player.samples == 6, "E gasta 5 amostras em Vida")
	_check(is_equal_approx(player.max_health, 105.0) and is_equal_approx(player.health, 105.0), "Vida: +5%, e já vem cheia")
	await _press("move_back")
	await _press("stake")
	_check(player.skills.vigor == 1 and is_equal_approx(player.max_stamina, 105.0), "Vigor: +5% de fôlego")
	await _press("stake")
	_check(player.skills.vigor == 1 and player.samples == 1, "sem 5 amostras não compra")
	await _press("dodge")
	await _wait(4)
	_check(not panel.visible and not stage.busy and player.controls_enabled and player.state != Player.State.DODGE,
		"Espaço sai do painel sem esquivar")


func _test_numbers() -> void:
	player.skills.forca = 2
	player.skills.agilidade = 3
	player.skills.mente = 2
	var hit := player._strengthened({"damage": 20.0, "posture": 10.0})
	_check(is_equal_approx(hit.damage, 22.0) and is_equal_approx(hit.posture, 11.0), "Força 2: +10% de dano e de stun")
	hit = player._sharpened({"damage": 20.0, "posture": 10.0})
	_check(is_equal_approx(hit.damage, 23.0) and is_equal_approx(hit.posture, 12.0), "tiro: Agilidade 3 dá +15% de dano, e Mente 2, +20% de stun")
	# Pelos golpes de verdade.
	var ghoul: Ghoul = load("res://scenes/ghoul.tscn").instantiate()
	ghoul.target = player
	ghoul.ai_enabled = false
	stage.add_child(ghoul)
	ghoul.global_position = player.global_position + Vector3(0, 0, -1.5)
	player.equip_gun("revolver")
	player.cursor = ghoul.global_position
	player.face(Vector3.FORWARD)
	player.gun.ammo = 6
	var expected := player._sharpened(player.gun.hit_at(1.5))
	player._fire()
	_check(is_equal_approx(ghoul.max_health - ghoul.health, expected.damage) and is_equal_approx(ghoul.posture, expected.posture),
		"tiro usa Agilidade e Mente (%.1f de dano)" % (ghoul.max_health - ghoul.health))
	var before := ghoul.health
	player._start_attack("light_1" if player.weapon.attacks.has("light_1") else player.weapon.light)
	player.state_time = player._attack.hit[0]
	player._process_attack(0.0)
	_check(is_equal_approx(before - ghoul.health, player._attack.damage * 1.1), "sabre usa Força (%.1f de dano)" % (before - ghoul.health))
	player._enter(Player.State.MOVE)
	ghoul.remove_from_group("ghouls")
	ghoul.queue_free()


## O preço de cada ponto, a cura e o ritmo dos golpes, com todas as armas.
func _test_growth() -> void:
	var before := player.skills.duplicate()
	player.skills.vigor = 0
	var costs := []
	player.samples = 5 * 10 + 10 * 10 + 15
	while player.samples > 0:
		costs.append(player.skill_cost("vigor"))
		if not player.raise_skill("vigor"):
			break
	_check(costs.count(5) == 10 and costs.count(10) == 10 and costs[-1] == 15 and player.skills.vigor == 21,
		"a cada 10 pontos na habilidade, o preço sobe 5 (%s)" % [costs])
	_check(player.skill_cost("mente") == 5, "sem encarecer as outras")
	player.skills.mente = 4
	player.health = 10.0
	player.heals = 1
	await _press("heal")
	await _wait(70)
	_check(is_equal_approx(player.health, 10.0 + 45.0 * 1.2), "Mente 4: cura +20%% (%.1f)" % player.health)

	var ghoul: Ghoul = load("res://scenes/ghoul.tscn").instantiate()
	ghoul.target = player
	ghoul.ai_enabled = false
	ghoul.max_health = 100000.0
	ghoul.stun_limit = INF
	ghoul.max_posture = INF
	stage.add_child(ghoul)
	for points: int in [0, 10, 60]:
		player.skills.agilidade = points
		var wrong := []
		for id: String in PlayerMoves.WEAPONS:
			player.equip_melee(id)
			for attack: String in player.weapon.attacks:
				await _teleport(Vector3(0, 0.1, -46))
				ghoul.global_position = player.global_position + Vector3(0, 0, -1.9)
				player.cursor = ghoul.global_position
				player.face(Vector3.FORWARD)
				player.stamina = 100.0
				ghoul.health = ghoul.max_health
				player._start_attack(attack)
				var total: float = player._attack.total / (1.0 + 0.05 * points)
				var frames := 0
				while player.state == Player.State.ATTACK and frames < 300:
					await physics_frame
					frames += 1
				var taken := ghoul.max_health - ghoul.health
				if absf(taken - player._attack.damage * player.bonus("forca")) > 0.1 \
						or absf(frames / 60.0 - total - player._attack.stop) > 0.06:
					wrong.append("%s %s: %.1f de dano, %.2f s de %.2f" % [id, attack, taken, frames / 60.0, total])
		_check(wrong.is_empty(), "Agilidade %d: cada golpe acerta uma vez e dura o que deve %s" % [points, wrong if wrong else ""])
	ghoul.remove_from_group("ghouls")
	ghoul.queue_free()
	player.equip_melee("sabre")
	player.skills = before
	player.apply_skills()


func _test_bosses() -> void:
	for file: String in ["lobisomem", "vampiro", "jonathan", "matriarca"]:
		var boss: Boss = load("res://scenes/%s.tscn" % file).instantiate()
		boss.target = player
		boss.ai_enabled = false
		stage.add_child(boss)
		var whole := boss.max_health
		var parries := ceilf(boss.max_posture / boss.parry_posture)
		boss.match_level(0)
		_check(boss.max_health == whole and boss.might == 1.0, "%s: sem pontos, como antes" % file)
		boss.health = whole / 2
		boss.match_level(20)
		boss.match_level(20)
		_check(is_equal_approx(boss.max_health, whole * 1.3) and is_equal_approx(boss.health, whole * 0.65) and is_equal_approx(boss.might, 1.15)
			and ceilf(boss.max_posture / boss.parry_posture) == parries, "%s: nível 20 dá +30%% de vida e +15%% de dano" % file)
		player._enter(Player.State.MOVE)
		player._invulnerable = 0.0
		player.health = player.max_health
		player.armor = 0
		player.take_hit(boss, {"damage": 20.0, "push": 0.0, "parryable": false})
		_check(is_equal_approx(player.max_health - player.health, 23.0), "%s: o golpe pesa mais" % file)
		boss.remove_from_group("ghouls")
		boss.queue_free()
	player._enter(Player.State.MOVE)
	player.health = player.max_health


func _test_loss() -> void:
	# Morte comum.
	player.samples = 7
	await _teleport(Vector3(1, 0.1, -42))
	await _wait(5)
	player.die()
	_check(player.samples == 0 and not stage.lost_samples.visible, "morrer tira as amostras")
	await _wait(420)
	_check(stage.lost_samples.visible and stage.lost_samples.amount == 7
		and player.flat_to(stage.lost_samples.global_position).length() > 0.5, "elas ficam onde ele morreu")
	_check(player.skills.vida == 1 and is_equal_approx(player.health, 105.0), "os pontos ficam")
	_check(await _walk_to(stage.lost_samples.global_position), "dá para voltar lá")
	await _wait(3)
	_check(stage.nearby == stage.lost_samples, "E recupera")
	await _press("stake")
	_check(player.samples == 7 and stage.lost_samples == null, "amostras recuperadas")

	# Queda no buraco: ficam no chão firme ao lado.
	await _teleport(Vector3(2.8, 0.1, -89))
	await _walk_to(Vector3(-4, 0, -89), 120)
	_check(player.is_falling_to_death(), "Matteo cai no buraco")
	await _wait(420)
	var drop: SampleDrop = stage.lost_samples
	_check(drop.amount == 7 and absf(drop.global_position.y) < 0.5, "amostras na beira (%s)" % drop.global_position)
	await _teleport(Vector3(2.8, 0.1, -89))
	_check(await _walk_to(drop.global_position, 200) and player.state != Player.State.DEAD, "dá para pisar onde elas estão sem cair")

	# Morrer de novo perde as antigas.
	player.samples = 2
	player.die()
	await _wait(450)
	_check(stage.lost_samples.amount == 2 and not is_instance_valid(drop), "segunda morte perde as antigas e deixa as novas")
	player.die()
	await _wait(450)
	_check(stage.lost_samples == null and player.samples == 0, "morrer sem amostras também perde as antigas")


func _test_progress() -> void:
	player.samples = 4
	Progress.keep(player)
	var other: Player = load("res://scenes/player.tscn").instantiate()
	other.camera_rig = player.camera_rig
	stage.add_child(other)
	Progress.restore(other)
	_check(other.samples == 4 and other.skills == player.skills and is_equal_approx(other.max_health, 105.0)
		and is_equal_approx(other.health, 105.0), "amostras e pontos passam de fase")
	other.skills.vida = 9
	_check(player.skills.vida == 1, "cada fase tem sua cópia dos pontos")
	Progress.clear()


func _take_shots() -> void:
	await _teleport(Vector3(-0.5, 0.1, -46))
	await _wait(10)
	await _press("stake")
	player.samples = 13
	player.skills.forca = 2
	if only != "chao":
		await _press("stake")
		await _wait(175)
		await _press("move_back")
		await _press("move_back")
		await _wait(30)
		await _shot("painel")
		await _press("dodge")
		await _wait(5)
	if only != "painel":
		await _teleport(Vector3(0, 0.1, -42))
		await _wait(5)
		player.die()
		await _wait(480)
		await _teleport(Vector3(1.2, 0.1, -42))
		await _wait(5)
		await _shot("chao")


func _shot(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	await _wait(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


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
