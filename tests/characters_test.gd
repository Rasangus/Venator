extends SceneTree
## Confere os modelos: ossos, ciclos, frente, pés no chão, poses por código e arma na mão.
## godot --headless --path . -s tests/characters_test.gd

const BONES := ["Hips", "Spine", "Chest", "Neck", "Head", "LeftUpperArm", "RightUpperArm", "LeftLowerArm",
	"RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg",
	"RightLowerLeg", "LeftFoot", "RightFoot"]
const WEAPONS := {"matteo": "Sabre", "ghoul_domestico": "Castical"}

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	for file in ["matteo", "ghoul", "ghoul_domestico", "lobisomem", "vampiro", "stefan", "ghoul_cacador", "ghoul_mega", "ghoul_sombrio",
			"ghoul_gargula", "ghoul_mordomo", "ghoul_cozinheiro", "ghoul_criada", "ghoul_besteiro", "ghoul_cavaleiro", "jonathan", "linden"]:
		var model: CharacterModel = load("res://scenes/characters/%s.tscn" % file).instantiate()
		root.add_child(model)
		_check(BONES.all(func(b: String) -> bool: return model.skeleton.find_bone(b) >= 0), file + ": ossos humanoides")
		for cycle in ["idle", "walk", "run"]:
			_check(model.player.has_animation(cycle)
				and model.player.get_animation(cycle).loop_mode == Animation.LOOP_LINEAR, "%s: ciclo %s" % [file, cycle])
		_check(model.mesh.mesh.surface_get_material(0) is ShaderMaterial, file + ": material do jogo")
		for s: Array in [[0.0, &"idle"], [model.walk_speed, &"walk"], [model.run_speed, &"run"]]:
			model.locomotion(s[0])
			_check(model.player.current_animation == s[1], "%s: %.1f m/s usa %s" % [file, s[0], s[1]])
		model.player.stop()
		model.skeleton.reset_bone_poses()
		_check(_bone(model, "LeftToes").z < _bone(model, "LeftFoot").z, file + ": frente em Z-")
		_check(_bone(model, "RightHand").x > 0.0, file + ": mão direita em X+")
		# Perna para a frente e braço direito para baixo, com os sinais de Node3D.rotation.
		model.turn_bone(model.skeleton.find_bone("LeftUpperLeg"), Basis(Vector3.RIGHT, PI / 2))
		_check(_bone(model, "LeftFoot").z < -0.5, file + ": turn_bone leva a perna à frente")
		model.turn_bone(model.skeleton.find_bone("RightUpperArm"), Basis(Vector3.BACK, -PI / 2))
		_check(_bone(model, "RightHand").y < _bone(model, "RightUpperArm").y - 0.3, file + ": turn_bone abaixa o braço")
		if file in WEAPONS:
			var weapon: Node3D = model.find_child(WEAPONS[file], true, false)
			await process_frame
			_check(weapon.global_position.distance_to(_bone(model, "RightHand")) < 0.25, file + ": arma na mão")
		model.queue_free()
	await _check_armor()
	await _check_steps("player", [1.5, 4.2, 6.8])
	await _check_steps("ghoul", [2.3, 5.8])
	await _check_ground("player", PlayerMoves.CLIPS)
	await _check_ground("ghoul", GhoulMoves.CLIPS)
	await _check_ground("characters/ghoul_domestico_luta", DomesticoMoves.CLIPS)
	await _check_ground("characters/lobisomem_luta", LobisomemMoves.CLIPS)
	await _check_ground("characters/vampiro_luta", VampiroMoves.CLIPS)
	await _check_steps("ghoul_cacador", [3.8, 7.6], [0.0, 90.0]) # recua aos saltos, não andando
	await _check_steps("ghoul_mega", [1.6, 4.0])
	for moves: Array in [["cacador", CacadorMoves], ["mega", MegaMoves], ["sombrio", SombrioMoves], ["mordomo", MordomoMoves],
			["cozinheiro", CozinheiroMoves], ["criada", CriadaMoves], ["besteiro", BesteiroMoves]]:
		var used: Dictionary = moves[1].CLIPS.duplicate()
		for attack: String in GhoulMoves.ATTACKS:
			used.erase(attack) # golpes do ghoul comum, que as variações não usam
		await _check_ground("ghoul_" + moves[0], used)
	await _check_ground("characters/stefan_cena", StefanMoves.CLIPS)
	await _check_ground("characters/ghoul_cavaleiro_luta", CavaleiroMoves.CLIPS)
	await _check_ground("characters/jonathan_luta", JonathanMoves.CLIPS)
	var linden: Dictionary = LindenClips.CLIPS.duplicate()
	for attack: String in GhoulMoves.ATTACKS:
		linden.erase(attack)
	await _check_ground("characters/linden_luta", linden)
	await _check_crossbows()
	await _check_matriarch()
	await _check_flight()
	print("FALHAS: %d" % failures)
	quit(mini(failures, 1))


func _check_armor() -> void:
	var matteo: MatteoBody = load("res://scenes/characters/matteo.tscn").instantiate()
	root.add_child(matteo)
	_check(matteo.skeleton.get_node("Camisa").visible, "matteo: começa sem o sobretudo")
	for level in MatteoBody.PARTS.size():
		matteo.set_armor(level)
		_check(["Camisa", "Sobretudo", "Reforco"].all(func(part: String) -> bool:
			return matteo.skeleton.get_node(part).visible == (part in MatteoBody.PARTS[level])), "matteo: armadura %d" % level)
	matteo.queue_free()


## Andando em qualquer direção, o pé apoiado não desliza.
func _check_steps(file: String, speeds: Array, headings := [0.0, 90.0, 180.0]) -> void:
	for speed: float in speeds:
		for heading: float in headings:
			var scene: Node3D = load("res://scenes/%s.tscn" % file).instantiate()
			root.add_child(scene)
			scene.set_physics_process(false)
			var model: PoseAnimator = scene.model
			var motion := Basis(Vector3.UP, deg_to_rad(heading)) * Vector3(0, 0, -speed)
			var last := {}
			var slid := 0.0
			var count := 0
			for i in 180:
				scene.position += motion / 60.0
				model.advance(1.0 / 60.0, motion)
				for side: String in ["Left", "Right"]:
					var at := _bone(model.body, side + "Toes")
					if at.y - model.ground_clearance(side + "Toes") > 0.01:
						last.erase(side)
						continue
					if last.has(side) and i > 30:
						slid += Vector2(at.x - last[side].x, at.z - last[side].z).length() * 60.0
						count += 1
					last[side] = at
			_check(count > 20 and slid / count < speed * 0.08, "%s: a %.1f m/s para %d graus o pé desliza %.2f m/s"
				% [file, speed, heading, slid / maxi(count, 1)])
			scene.free()


## A Matriarca não anda: confere a mão no ponto marcado, as de baixo presas ao parapeito, a cabeça
## ao alcance da estaca e que ela começa e termina debaixo d'água.
func _check_matriarch() -> void:
	var model: PoseAnimator = load("res://scenes/characters/matriarca_luta.tscn").instantiate()
	root.add_child(model)
	model.set_physics_process(false)
	await process_frame
	for at: Vector3 in [Vector3(0, 0, -2), Vector3(4, 0, -5), Vector3(-4, 0, -8.5)]:
		model.target = at
		for hit: Array in [["slam_r", 1.02, "r"], ["slam_r", 1.53, "r"], ["slam_l", 1.02, "l"], ["crush", 1.42, "r"], ["crush", 2.1, "l"]]:
			_hold(model, hit[0], hit[1])
			var hand: Vector3 = model.hand_transform(hit[2]).origin
			_check(Vector2(hand.x - at.x, hand.z - at.z).length() < 2.3 and hand.y > 0.0 and hand.y < 1.3,
				"matriarca: %s em %.2f s, mão em %.1v, alvo em %.1v" % [hit[0], hit[1], hand, at])
			var grip: Vector3 = model.hand_transform("plant_r").origin
			_check(absf(grip.x - 4.3) < 0.4 and grip.y > 0.8 and grip.y < 1.8, "matriarca: %s, mão de apoio no parapeito %.1v" % [hit[0], grip])
	model.target = Vector3(0, 0, -4)
	_hold(model, "broken", 3.0)
	var head: Vector3 = model.hand_transform("head").origin
	_check(head.y < 2.2 and head.y > 0.3 and head.z < -1.3, "matriarca: tombada, a cabeça fica em %.1v" % head)
	_hold(model, "rise", 0.0)
	_check(model.hand_transform("head").origin.y < -7.0, "matriarca: começa debaixo d'água")
	_hold(model, "death", 3.0)
	_check(model.hand_transform("head").origin.y < -7.0, "matriarca: afunda ao morrer")
	model.queue_free()


func _hold(model: PoseAnimator, clip: String, time: float) -> void:
	model.stop()
	for i in 60:
		model.advance(1.0 / 60.0, Vector3.ZERO)
	model.play(MatriarcaMoves.CLIPS[clip])
	for i in maxi(1, roundi(time * 60.0)):
		model.advance(1.0 / 60.0, Vector3.ZERO)


## Van Der Linden: cada tiro sai da besta certa, apontada para a frente, e a esquerda segue a mão.
func _check_crossbows() -> void:
	var model: PoseAnimator = load("res://scenes/characters/linden_luta.tscn").instantiate()
	root.add_child(model)
	for shot: Array in [["twin", 0.7, "r"], ["twin", 1.05, "l"], ["twin", 1.4, "r"], ["pierce", 1.3, "r"], ["pierce", 1.3, "l"], ["present", 1.0, "r"]]:
		model.stop()
		for i in 30:
			model.advance(1.0 / 60.0, Vector3.ZERO)
		model.play(LindenClips.CLIPS[shot[0]])
		for i in int(shot[1] * 60.0):
			model.advance(1.0 / 60.0, Vector3.ZERO)
		var bow: Node3D = model._bow(shot[2])
		var aim := bow.global_basis.y.normalized()
		_check(aim.z < -0.94 and model.muzzle(shot[2]).z < -0.8, "linden: %s mira à frente com a besta %s (%.2f)" % [shot[0], shot[2], aim.z])
	_check(model.get_node("SwordL").global_position.distance_to(_bone(model.body, "LeftHand")) < 0.25, "linden: besta na mão esquerda")
	model.set_loaded("l", false)
	_check(not model.get_node("SwordL/Virote").visible and model.get_node("Sword/Virote").visible, "linden: set_loaded esconde um virote")
	var turned := PoseAnimator.mirrored(LindenClips.CLIPS["side"])
	_check(turned[0][2].sword_l == LindenClips.CLIPS["side"][0][2].sword * Vector3(1, -1, -1), "linden: mirrored troca as bestas")
	model.queue_free()


## Jonathan: acima de meio metro flutua sozinho, na altura pedida, e volta a andar no chão.
func _check_flight() -> void:
	var model: PoseAnimator = load("res://scenes/characters/jonathan_luta.tscn").instantiate()
	root.add_child(model)
	model.set_physics_process(false)
	await process_frame
	model.lift = 1.5
	var lowest := INF
	for i in 300:
		model.advance(1.0 / 60.0, Vector3(0, 0, -4.0))
		lowest = minf(lowest, minf(_bone(model.body, "LeftToes").y, _bone(model.body, "RightToes").y))
	_check(model._clip == JonathanMoves.CLIPS["hover"] and lowest > 1.2, "jonathan: flutua em movimento (pé a %.2f m)" % lowest)
	_check(model.hand_transform("r").origin.distance_to(_bone(model.body, "RightMiddleProximal")) < 0.01, "jonathan: hand_transform segue a mão")
	model.lift = 0.0
	for i in 60:
		model.advance(1.0 / 60.0, Vector3.ZERO)
	_check(model._clip.is_empty() and _bone(model.body, "LeftToes").y < 0.08, "jonathan: pousa e volta à postura")
	model.queue_free()


## Nos golpes, o pé ou joelho mais baixo fica no chão, salvo em saltos e quedas.
func _check_ground(file: String, clips: Dictionary) -> void:
	var scene: Node = load("res://scenes/%s.tscn" % file).instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	await process_frame
	var model: PoseAnimator = scene.model if scene is Fighter else scene
	for clip: String in clips:
		var worst := 0.0
		model.play(clips[clip])
		for i in ceili(clips[clip][-1][0] * 60.0):
			model.advance(1.0 / 60.0, Vector3.ZERO)
			if absf(model._pose["root"].x) > 1.0 or model._pose["pos"].y > 0.0:
				continue
			var lowest := INF
			for side: String in ["Left", "Right"]:
				for bone: String in PoseAnimator.GROUND:
					lowest = minf(lowest, _bone(model.body, side + bone).y - model.ground_clearance(side + bone))
			worst = maxf(worst, absf(lowest))
		_check(worst < 0.03, "%s: %s apoiado no chão (%.3f m)" % [file, clip, worst])
	scene.queue_free()


func _bone(model: CharacterModel, bone: String) -> Vector3:
	return (model.skeleton.global_transform
		* model.skeleton.get_bone_global_pose(model.skeleton.find_bone(bone))).origin


func _check(ok: bool, what: String) -> void:
	print(("ok     " if ok else "FALHOU ") + what)
	if not ok:
		failures += 1
