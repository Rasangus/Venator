extends SceneTree
## Confere as variações dos ghouls: golpes, regras comuns (aviso vermelho, estaca, amostra, corpo) e a
## particularidade de cada uma. Depois um robô luta contra elas.
## godot --headless --path . --fixed-fps 60 -s tests/variacoes_test.gd [-- --part=regras|luta|fases]
## Com -- --shots=pasta (e sem --headless), só salva imagens; --only=nome escolhe uma variação.

const NAMES := ["cacador", "mega", "sombrio", "gargula", "mordomo", "cozinheiro", "criada", "besteiro"]
const HEAVY := {"damage": 42.0, "posture": 38.0, "stop": 0.0, "push": 0.0, "heavy": true}
const LIGHT := {"damage": 18.0, "posture": 12.0, "stop": 0.0, "push": 0.0, "heavy": false}
const SHOT := {"damage": 32.0, "posture": 20.0, "stop": 0.0, "push": 0.0, "heavy": false, "shot": true}

var failures := 0
var shots := ""
var only := ""
var part := ""
var main: Node
var arena: Arena
var player: Player
var ghoul: Ghoul


func _initialize() -> void:
	Cutscene.enabled = false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
		elif arg.begins_with("--part="):
			part = arg.trim_prefix("--part=")
	_run()


func _run() -> void:
	seed(11)
	main = load("res://scenes/arena.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	await physics_frame
	arena = main.world
	player = arena.player
	player.read_mouse = false
	if shots:
		await _take_shots()
		quit()
		return
	if part in ["", "regras"]:
		for file: String in NAMES:
			await _check_rules(file)
		await _check_hunter()
		await _check_mega()
		await _check_shadow()
		await _check_gargoyle()
		await _check_crossbow()
		await _check_butler()
		await _check_cook()
		await _check_maid()
	if part in ["", "luta"]:
		for file: String in NAMES:
			await _bot_fight([file])
		await _bot_fight(["cacador", "cacador", "gargula"])
		await _bot_fight(["mordomo", "besteiro"])
	if part in ["", "fases"]:
		main.free()
		for stage: String in ["ponte", "cidade", "hospital", "floresta", "mansao"]:
			await _check_stage(stage)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## O que vale para todas.
func _check_rules(file: String) -> void:
	await _reset(file, 1.6)
	for attack: String in ghoul._attacks():
		_check(ghoul._clips().has(attack), "%s: %s tem animação" % [file, attack])
	var reds := ghoul._attacks().keys().filter(func(a: String) -> bool: return not ghoul._attacks()[a].parryable)
	_check(not reds.is_empty(), "%s: tem golpe carregado" % file)
	var red: String = reds[0]

	# Fica vermelho, e o tiro nesse momento vale stun em dobro.
	ghoul.start_attack(red)
	var blinked := false
	for i in 14:
		await _wait(1)
		blinked = blinked or ghoul.model._flash > 0.0
	_check(ghoul.is_warning() and blinked, "%s: %s pisca em vermelho" % [file, red])
	ghoul.take_hit(player, SHOT)
	_check(ghoul._stun == 40.0 or ghoul.state == Ghoul.State.FLINCH, "%s: tiro no aviso dá stun em dobro" % file)

	# Quem fica parado apanha de cada golpe aparável; quem apara, não.
	for attack: String in ghoul._attacks():
		if not ghoul._attacks()[attack].parryable:
			continue
		await _reset(file, 1.5)
		ghoul.start_attack(attack)
		await _wait(ceili(ghoul._attack.hits[0][1] * 60.0) + 3)
		_check(player.health < player.max_health, "%s: %s acerta quem fica parado" % [file, attack])
		await _reset(file, 1.5)
		ghoul.start_attack(attack)
		await _wait(roundi(ghoul._attack.hits[0][0] * 60.0) - 6)
		await _tap("parry")
		await _wait(22)
		_check(player.health == player.max_health and ghoul.state in [Ghoul.State.PARRIED, Ghoul.State.BROKEN], "%s: %s pode ser aparado" % [file, attack])

	# Cai, se levanta sem a estaca, e com ela morre, dá amostra e deixa o corpo.
	await _reset(file, 1.6)
	ghoul.model.carry = {}
	ghoul.health = 1.0
	ghoul.ai_enabled = false
	ghoul.take_hit(player, HEAVY)
	_check(ghoul.state == Ghoul.State.DOWN, "%s: cai sem vida" % file)
	player.global_position = ghoul.global_position + Vector3(0, 0, 9)
	await _wait(roundi((ghoul.down_time + Ghoul.RISE_TIME) * 60.0) + 10)
	_check(ghoul.is_active() and ghoul.health >= ghoul.rise_health, "%s: se levanta sem a estaca" % file)
	ghoul.health = 1.0
	ghoul.take_hit(player, HEAVY)
	await _wait(200)
	player.global_position = ghoul.stake_point() + Vector3(0, 0, 1.6)
	var samples := player.samples
	await _tap("stake")
	await _wait(150)
	_check(is_instance_valid(ghoul) and ghoul.is_gone() and ghoul.visible and ghoul.collision_layer == 0, "%s: estaca mata e o corpo fica" % file)
	var gain := 3 if file == "mega" else 1
	_check(player.samples == samples + gain, "%s: amostras ao morrer: %d" % [file, gain])


func _check_hunter() -> void:
	await _reset("cacador", 1.5)
	ghoul.start_attack("bite")
	await _wait(85)
	_check(ghoul.flat_to(player.global_position).length() > 2.3, "caçador recua depois de morder (%.1f m)" % ghoul.flat_to(player.global_position).length())
	ghoul.take_hit(player, LIGHT)
	var hurt := ghoul.health
	await _wait(120)
	_check(ghoul.health == hurt, "caçador não regenera logo depois de apanhar")
	await _wait(150)
	_check(ghoul.health > hurt + 8.0, "sem apanhar, regenera (%d para %d)" % [hurt, ghoul.health])
	var fastest := 0.0
	for file: String in ["", "_domestico"] + NAMES.map(func(each: String) -> String: return "_" + each):
		var other: Ghoul = load("res://scenes/ghoul%s.tscn" % file).instantiate()
		fastest = maxf(fastest, other.run_speed)
		other.free()
	_check(fastest == ghoul.run_speed, "caçador é o mais rápido")


func _check_mega() -> void:
	await _reset("mega", 2.8)
	ghoul.face(Vector3.FORWARD) # de costas
	ghoul.start_attack("slam")
	await _wait(75)
	_check(player.health < 100.0, "mega: a pancada pega em volta, até atrás")
	_check(ghoul.max_health > 3.0 * 160.0, "mega tem mais do triplo da vida do comum")


func _check_shadow() -> void:
	await _reset("sombrio", 3.0)
	var shadow: ShadowGhoul = ghoul
	_check(shadow.is_seen() and shadow.model.visible, "sombrio é visível de perto")
	shadow.global_position = player.global_position + Vector3(0, 0, -8)
	await _wait(3)
	_check(not shadow.is_seen() and not shadow.model.visible, "de longe, some")
	_check(player._find_lock(shadow.global_position) == null, "invisível, não pode ser travado")
	shadow.ai_enabled = true
	shadow._blink_wait = 0.0
	shadow._wait = 0.0
	await _wait(3)
	var gap := shadow.flat_to(player.global_position).length()
	_check(shadow.state == Ghoul.State.ROAR and gap < 3.0 and shadow.model.visible, "teleporta-se para perto e aparece (%.1f m)" % gap)
	# Muitos teleportes: sempre em chão firme, à vista e no mesmo nível.
	var bad := 0
	for i in 60:
		if shadow._blink(ShadowGhoul.NEAR if i % 2 else ShadowGhoul.FAR):
			var at := shadow.global_position
			if shadow.floor_at(at) == Vector3.INF or absf(at.y - player.global_position.y) > 0.6 or shadow.wall_between(player.global_position):
				bad += 1
			await _wait(1)
	_check(bad == 0, "60 teleportes, nenhum fora do chão ou atrás de parede")


func _check_gargoyle() -> void:
	await _reset("gargula", 2.0)
	var gargoyle: GargoyleGhoul = ghoul
	gargoyle.ai_enabled = true
	gargoyle._wait = 99.0
	await _wait(60)
	_check(gargoyle.is_airborne() and gargoyle.model.position.y > 1.2, "gárgula voa (%.1f m)" % gargoyle.model.position.y)
	gargoyle.take_hit(player, HEAVY)
	_check(gargoyle.health == gargoyle.max_health, "no alto, a arma branca não a alcança")
	gargoyle.take_hit(player, SHOT)
	await _wait(25)
	_check(gargoyle.health < gargoyle.max_health and not gargoyle.is_airborne(), "um tiro a derruba")
	await _reset("gargula", 6.0)
	gargoyle = ghoul
	gargoyle.ai_enabled = true
	gargoyle._wait = 99.0
	await _wait(60)
	gargoyle.start_attack("spit")
	await _wait(130)
	_check(player.health < 100.0, "cospe sangue de longe (vida %d)" % player.health)
	# Com a cabeça dela: sem nenhum tiro, desce ao alcance do sabre de tempos em tempos.
	gargoyle._wait = 0.0
	var low := 0
	for i in 60 * 14:
		player.health = 100.0
		await _wait(1)
		if not gargoyle.is_airborne() and gargoyle.flat_to(player.global_position).length() < 2.6:
			low += 1
	_check(low > 60, "sem tiros, ainda desce ao alcance do sabre (%.1f s em 14)" % (low / 60.0))


func _check_crossbow() -> void:
	await _reset("besteiro", 7.0)
	ghoul.start_attack("shoot")
	await _wait(100)
	_check(player.health == 80.0, "virote acerta de longe (vida %d)" % player.health)
	await _reset("besteiro", 7.0)
	ghoul.start_attack("shoot")
	await _wait(30)
	ghoul.take_hit(player, {"damage": 45.0, "posture": 30.0, "stop": 0.0, "push": 0.0, "heavy": true, "shot": true})
	await _wait(60)
	_check(player.health == 100.0, "tiro enquanto ele mira cancela o disparo")


func _check_butler() -> void:
	await _reset("mordomo", 1.6)
	var butler: ButlerGhoul = ghoul
	butler.ai_enabled = true
	butler._wait = 99.0
	await _wait(2)
	var full := butler.health
	butler.take_hit(player, LIGHT)
	_check(butler.health == full and butler.posture > 0.0, "mordomo bloqueia golpe leve de frente")
	butler.take_hit(player, SHOT)
	_check(butler.health == full, "mordomo bloqueia tiro de frente")
	butler.face(-butler.flat_to(player.global_position))
	butler.take_hit(player, LIGHT)
	_check(butler.health < full, "pelas costas o golpe entra")
	butler.face(butler.flat_to(player.global_position))
	full = butler.health
	butler.take_hit(player, SHOT.merged({"bolt": true}))
	_check(butler.health < full, "virote atravessa a bandeja")
	butler.face(butler.flat_to(player.global_position))
	full = butler.health
	butler.take_hit(player, HEAVY)
	_check(butler.health < full and butler.state == Ghoul.State.FLINCH and not butler.is_guarding(), "golpe pesado derruba a guarda")
	await _wait(40)
	full = butler.health
	butler.take_hit(player, LIGHT)
	_check(butler.health < full, "com a guarda aberta, golpe leve entra")


func _check_cook() -> void:
	await _reset("cozinheiro", 1.6)
	ghoul.start_attack("combo")
	await _wait(130)
	_check(player.health <= 60.0, "cozinheiro: a sequência pega mais de uma vez (vida %d)" % player.health)
	_check(player.health > 0.0, "a sequência não mata sozinha")


func _check_maid() -> void:
	await _reset("criada", 1.7)
	ghoul.ai_enabled = true
	ghoul._wait = 99.0
	await _wait(3)
	await _tap("attack")
	await _wait(25)
	_check(ghoul.health == ghoul.max_health, "criada salta do primeiro golpe")
	ghoul._wait = 99.0
	ghoul.global_position = player.global_position + Vector3(0, 0, -1.6)
	player.cursor = ghoul.global_position
	await _wait(20)
	await _tap("attack")
	await _wait(25)
	_check(ghoul.health < ghoul.max_health, "logo depois, ela não salta de novo")


## Um jogador razoável, como o de combat_test: apara o que dá, esquiva do vermelho e revida.
func _bot_fight(files: Array) -> void:
	await _reset(files[0], 6.0)
	for i in range(1, files.size()):
		_spawn(files[i], Vector3(-3.0 + 6.0 * (i % 2), 0, -6.0))
	var group := get_nodes_in_group("ghouls")
	for other: Ghoul in group:
		other.ai_enabled = true
	player.armor = 1
	var frames := 0
	var hits := 0
	var last := player.health
	var used := {}
	while frames < 60 * 100 and player.state != Player.State.DEAD and not get_nodes_in_group("ghouls").is_empty():
		frames += 1
		await physics_frame
		if player.health < last - 6.0:
			hits += 1
		last = player.health
		var near := player._find_lock(player.global_position)
		var move := Vector2.ZERO
		if player.stake_candidate():
			_tap("stake")
		elif near:
			player.cursor = near.global_position
			var gap := player.flat_to(near.global_position)
			var threat := near.state == Ghoul.State.ATTACK
			if threat:
				used[near.attack_name] = true
				var left: float = near._attack.hits[0][0] - near.state_time
				if near.is_warning() and absf(left - 0.07) < 0.01:
					_tap("dodge")
				elif near._attack.parryable and near._hit_index < 0 and absf(left - 0.1) < 0.01 and randf() < 0.7:
					_tap("parry")
			if gap.length() > 2.1:
				var to := gap.normalized().rotated(Vector3.UP, -player.camera_rig.rotation.y)
				move = Vector2(to.x, to.z)
			elif not threat and player.stamina > 30.0 and frames % 20 == 0:
				var guarded := near is ButlerGhoul and (near as ButlerGhoul).is_guarding()
				if guarded:
					Input.action_press("sprint")
				await _tap("attack")
				Input.action_release("sprint")
		else:
			for other: Ghoul in get_nodes_in_group("ghouls"):
				var to := player.flat_to(other.stake_point())
				if to.length() > 1.6:
					var way := to.normalized().rotated(Vector3.UP, -player.camera_rig.rotation.y)
					move = Vector2(way.x, way.z)
		_steer(move)
	_steer(Vector2.ZERO)
	var won := get_nodes_in_group("ghouls").is_empty()
	print("robô   %s: %s em %.0f s, %d golpes sofridos, vida %d, golpes vistos: %s" % [
		"+".join(files), "venceu" if won else ("morreu" if player.state == Player.State.DEAD else "TEMPO ESGOTADO"),
		frames / 60.0, hits, player.health, ", ".join(used.keys())])
	_check(frames < 60 * 100, "luta contra %s termina" % "+".join(files))


## Nos mapas de verdade, com buracos e paredes: ninguém cai nem sai do chão do mapa.
func _check_stage(file: String) -> void:
	main = load("res://scenes/%s.tscn" % file).instantiate()
	root.add_child(main)
	var stage: Stage = main.world
	player = stage.player
	player.read_mouse = false
	await _wait(20)
	var blinks := 0
	var tries := 0
	var lost: Array[String] = []
	var groups := stage.encounters.filter(func(group: Encounter) -> bool: return not group.boss)
	for group: Encounter in groups.slice(0, 5):
		var marker: Marker3D = group.get_children().filter(func(child: Node) -> bool: return child is Marker3D)[0]
		group._clear()
		await _wait(2)
		player.global_position = marker.global_position + Vector3.UP * 0.1
		player.reset_physics_interpolation()
		await _wait(5)
		var made: Array[Ghoul] = []
		for name: String in ["sombrio", "gargula", "besteiro", "cacador"]:
			var one: Ghoul = load("res://scenes/ghoul_%s.tscn" % name).instantiate()
			one.target = player
			one.max_attackers = 4
			group.add_child(one)
			one.global_position = player.global_position + Vector3.DOWN * 50.0
			for k in 48:
				var at := player.global_position + Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 12.0) * (1.6 + 0.8 * (k / 12))
				one.global_position.y = player.global_position.y
				if (one as GhoulVariation).is_free_spot(at):
					one.global_position = at
					break
			if one.flat_to(player.global_position).length() < 1.0:
				one.free() # sem lugar para mais um
				continue
			made.append(one)
		for i in 60 * 8:
			player.health = player.max_health
			player.state = Player.State.MOVE
			await _wait(1)
			if i % 24 == 0:
				tries += 1
				blinks += int((made[0] as ShadowGhoul)._blink(ShadowGhoul.NEAR if i % 48 else ShadowGhoul.FAR))
		for one in made:
			if absf(one.global_position.y - player.global_position.y) > 0.6 or not _over_floor(one):
				lost.append("%s em %s %s (Matteo em %s)" % [one.name, group.name, one.global_position, player.global_position])
			one.free()
	_check(lost.is_empty(), "%s: ninguém cai do mapa %s" % [file, ", ".join(lost)])
	_check(blinks > tries / 3, "%s: o sombrio acha onde aparecer (%d de %d)" % [file, blinks, tries])
	main.free()
	await _wait(2)


# --- Imagens ---

func _take_shots() -> void:
	RenderingServer.render_loop_enabled = false
	main.hud.visible = false
	if only in ["", "fila"]:
		await _reset(NAMES[0], 0.0)
		_clear()
		var all := ["cacador", "sombrio", "gargula", "mega", "mordomo", "cozinheiro", "criada", "besteiro"]
		var side: Vector3 = player.camera_rig.global_basis.x
		for i in all.size():
			var one := _spawn(all[i], side * (i % 4 - 2.2) * 2.0 + player.camera_rig.global_basis.z * Vector3(1, 0, 1).normalized() * (-4.6 if i < 4 else 1.4))
			one.ai_enabled = false
			one.face(player.camera_rig.global_basis.z * Vector3(1, 0, 1))
			if one is ButlerGhoul or one is GargoyleGhoul:
				one._wait = 99.0
				one.ai_enabled = true
				one.circle_speed = 0.0
				one.run_speed = 0.0
				one.turn_rate = 0.0
		player.model.hide()
		for one: Ghoul in get_nodes_in_group("ghouls"):
			if one is ShadowGhoul:
				one.veil_distance = Vector2(99, 99)
		await _wait(75)
		await _snap("fila")
	for file: String in NAMES:
		if only not in ["", file]:
			continue
		await _reset(file, 2.2)
		var facing: Vector3 = player.camera_rig.global_basis.x * Vector3(1, 0, 1)
		for attack: String in ghoul._attacks():
			var info: Dictionary = ghoul._attacks()[attack]
			var moments := [info.hits[0][0] * 0.55, info.hits[0][0] - 0.06]
			for span: Array in info.hits:
				moments.append(span[1])
			moments.append(info.total - 0.1)
			for i in moments.size():
				await _reset(file, 3.0)
				ghoul.global_position = player.global_position - facing.normalized() * 2.0
				ghoul.face(facing)
				player._invulnerable = 99.0
				if ghoul is GargoyleGhoul:
					ghoul.ai_enabled = true
					ghoul.circle_speed = 0.0
					ghoul._wait = 99.0
					await _wait(60)
				ghoul.start_attack(attack)
				await _wait(roundi(moments[i] * 60.0))
				await _snap("%s_%s_%d" % [file, attack, i])
		await _reset(file, 3.0)
		ghoul.global_position = player.global_position - facing.normalized() * 2.0
		ghoul.face(facing)
		ghoul.ai_enabled = true
		ghoul.circle_speed = 0.0
		ghoul.health = 1.0
		player._invulnerable = 99.0
		ghoul._wait = 99.0
		await _wait(60)
		await _snap(file + "_z_anda")
		ghoul._set_solid(false)
		ghoul._fall()
		await _wait(45)
		await _snap(file + "_z_caido")


func _snap(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


# --- Apoio ---

func _clear() -> void:
	for other: Ghoul in get_nodes_in_group("ghouls"):
		other.remove_from_group("ghouls")
		other.queue_free()
	for child in arena.get_children():
		if child is Ghoul or child is BloodBolt:
			child.queue_free()


func _spawn(file: String, offset: Vector3) -> Ghoul:
	var made: Ghoul = load("res://scenes/ghoul%s.tscn" % ("_" + file if file else "")).instantiate()
	made.target = player
	made.position = player.global_position + offset
	arena.add_child(made)
	made.face(made.flat_to(player.global_position))
	return made


func _reset(file: String, distance: float) -> void:
	player.armor = 0
	arena.start()
	arena._remaining = 99 # a arena não recomeça sozinha
	_clear()
	ghoul = _spawn(file, Vector3(0, 0, -distance))
	ghoul.ai_enabled = false
	player.face(Vector3.FORWARD)
	player.cursor = ghoul.global_position
	player.samples = 0
	await _wait(4)


func _steer(move: Vector2) -> void:
	for pair: Array in [["move_left", -move.x], ["move_right", move.x], ["move_forward", -move.y], ["move_back", move.y]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _tap(action: String) -> void:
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


## No meio de um salto ele não toca o chão, mas continua sobre o mapa.
func _over_floor(one: Ghoul) -> bool:
	var at := one.global_position
	return one.is_on_floor() or not one.get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, at + Vector3.DOWN, 1)).is_empty()
