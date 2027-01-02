extends SceneTree
## Cenas da história: começam, param o jogo, acabam, podem ser puladas e não se repetem.
## godot --headless --path . --fixed-fps 60 -s tests/historia_test.gd -- --cena=abertura (ou matriarca, linden, lobisomem, lobisomem_fim, jonathan, jonathan_furia, jonathan_fim, vampiro, vampiro_furia, final)
## Com --shots=pasta (e sem --headless), salva duas imagens de cada plano; com --gif, uma a cada 12 quadros; com --pt, em português.

const PLACES := {"abertura": "ponte", "matriarca": "ponte", "linden": "cidade", "lobisomem": "hospital", "lobisomem_fim": "hospital", "jonathan": "floresta", "jonathan_furia": "floresta", "jonathan_fim": "floresta",
	"vampiro": "mansao", "vampiro_furia": "mansao", "final": "mansao"}

var failures := 0
var id := "abertura"
var shots := ""
var gif := false
var locale := ""
var main: Node
var stage: Stage
var player: Player


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cena="):
			id = arg.trim_prefix("--cena=")
		elif arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg == "--pt":
			locale = "pt_BR"
		elif arg == "--gif":
			gif = true
	_run()


func _run() -> void:
	Progress.save_path = "user://teste_historia.save"
	Progress.clear()
	if id == "matriarca":
		Progress.seen_scenes["abertura"] = true
	# Só desenha os quadros salvos; exige --fixed-fps.
	RenderingServer.render_loop_enabled = false
	main = load("res://scenes/%s.tscn" % PLACES[id]).instantiate()
	root.add_child(main)
	await physics_frame
	if locale:
		TranslationServer.set_locale(locale)
	stage = main.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	await _wait(3)
	if id != "abertura":
		await _wait(40)
		await _trigger()
	_check(paused and stage.busy and Progress.seen_scenes.has(id), "a cena começa e o jogo para")
	var length := 0.0
	for shot: Dictionary in StoryScene.SCENES[id]:
		length += shot.time
	var frames := 0
	var at := player.global_position
	while _playing() and frames < 60 * 30:
		if shots and frames % (12 if gif else 8) == 0:
			var scene: StoryScene = stage.find_children("*", "StoryScene", false, false)[0]
			var along: float = scene.time / scene._shot.time
			if gif or absf(along - 0.45) < 4.1 / 60.0 / scene._shot.time or absf(along - 0.85) < 4.1 / 60.0 / scene._shot.time:
				await _save("%s_%03d" % [id, frames])
				frames += 3
		await physics_frame
		frames += 1
	_check(absf(frames / 60.0 - length) < 0.5, "dura o previsto (%.1f s de %.1f)" % [frames / 60.0, length])
	await _wait(3)
	if id == "lobisomem_fim":
		_check(stage.find_children("*", "ItemScene", false, false).size() == 1, "o chapéu vem logo depois")
		while paused:
			Input.action_press("dodge")
			await _wait(2)
			Input.action_release("dodge")
			await _wait(2)
	_check(not paused and main.hud.visible and player.visible and player.camera_rig.camera.near == 1.0, "e devolve o jogo")
	if id == "abertura":
		_check(player.flat_to(Vector3(0, 0, 2)).length() < 0.1 and stage.get_tree().get_nodes_in_group("ghouls").size() > 0, "Matteo no começo da ponte")
	elif id == "final":
		await _wait(90)
		_check(current_scene is Ending, "e a tela final vem depois")
	elif id == "lobisomem_fim":
		var stefan: Werewolf = stage._stefan
		_check(stefan.human.visible and not stefan.model.visible and stefan.state == Ghoul.State.DYING, "Stefan fica no chão como homem")
		await _wait(200)
		_check(stefan.human.visible and player.armor == 2, "e continua lá, depois do chapéu")
	elif id == "jonathan_fim":
		var jonathan: Warlock = stage._jonathan
		_check(jonathan.visible and jonathan.is_gone() and jonathan.model._clip == JonathanMoves.CLIPS.death, "Jonathan continua caído")
	else:
		var boss: Boss = stage._boss.ghouls[0]
		if boss is Werewolf:
			_check(boss.model.visible and not boss.human.visible, "Stefan já é o lobisomem")
		_check(boss.visible and boss.state == Ghoul.State.CHASE and boss.ai_enabled, "o chefe parte para a luta")
		if id == "jonathan_furia":
			_check(boss.enraged and boss.is_airborne(), "já no ar")
		elif id == "vampiro_furia":
			_check(boss.enraged and not boss.model.sword.visible, "já sem o sabre")
		else:
			await _test_second_try()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _playing() -> bool:
	return paused and stage.find_children("*", "StoryScene", false, false).any(func(scene: StoryScene) -> bool: return not scene._closing)


func _trigger() -> void:
	if id == "final":
		stage.light_dawn(stage.get_node("Clima"), stage, 0.01)
		player.armor = 2
		await _teleport(Vector3(0, 0.1, stage.EXIT_Z + 1.0))
		await _wait(5)
		player.global_position.z = stage.EXIT_Z - 0.1
		await _wait(2)
		return
	var boss: Boss = stage._boss.ghouls[0]
	if id.ends_with("_furia"):
		Progress.seen_scenes[id.trim_suffix("_furia")] = true
	elif id.ends_with("_fim"):
		Progress.seen_scenes[id.trim_suffix("_fim")] = true
	elif boss is Werewolf:
		_check(boss.human.visible and not boss.model.visible, "antes da luta, Stefan é humano")
	# Chega andando, no meio de um golpe.
	await _teleport(Vector3(0, 0.1, Bridge.BOSS_Z + 0.5) if id == "matriarca" else Vector3(17, 0.1, City.COURT_Z + 0.5) if id == "linden" else boss.global_position + Vector3(0, 0, stage._boss.wake_distance + 0.5))
	player.strike(Vector3.FORWARD)
	for i in 60:
		player.global_position.z -= 0.05
		await physics_frame
		if stage._boss.awake:
			break
	if id.ends_with("_fim"):
		boss.health = 1.0
		boss.stake()
		for i in 240:
			player.health = 100.0
			await physics_frame
			if paused:
				break
	if id.ends_with("_furia"):
		boss.health = boss.max_health * 0.5
		boss.take_hit(player, player.weapon.attacks[player.weapon.light])
		for i in 120:
			player.health = 100.0
			await physics_frame
			if paused:
				break


## Na segunda tentativa, sem cena. Depois, de novo do zero, para pular.
func _test_second_try() -> void:
	stage._reset_encounters()
	await _wait(5)
	_check(stage._boss.awake and not paused, "na segunda tentativa, sem cena")
	stage._reset_encounters()
	Progress.clear()
	await _wait(2)
	_check(paused, "em outra partida, toca de novo")
	await _wait(30)
	Input.action_press("dodge")
	await _wait(2)
	Input.action_release("dodge")
	await _wait(4)
	_check(not paused and player.state == Player.State.MOVE and stage._boss.ghouls[0].state == Ghoul.State.CHASE, "Espaço pula, sem esquivar")


func _save(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	await _wait(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	RenderingServer.render_loop_enabled = false


func _teleport(to: Vector3) -> void:
	player.global_position = to
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	player.camera_rig.snap_to_target()
	await physics_frame


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
