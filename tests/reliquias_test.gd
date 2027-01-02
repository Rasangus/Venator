extends SceneTree
## Fogo grego e cruz: dano, área, atordoamento, queima, recarga, chefes, pegar na fase e jogo salvo.
## godot --headless --path . --fixed-fps 60 -s tests/reliquias_test.gd
## Com -- --shots=pasta (e sem --headless), salva imagens.

var failures := 0
var shots := ""
var arena: Arena
var player: Player
var ghouls: Array = []


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	if shots:
		_take_shots()
	else:
		_run()


func _run() -> void:
	seed(7)
	arena = load("res://scenes/arena_world.tscn").instantiate()
	root.add_child(arena)
	await _wait(2)
	player = arena.player
	player.read_mouse = false
	await _test_fire()
	await _test_cross()
	for boss: String in ["lobisomem", "vampiro"]:
		await _test_boss(boss)
	await _test_domestic()
	arena.queue_free()
	await _wait(2)
	await _test_stage()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_fire() -> void:
	# Dois na área, um fora.
	await _reset([Vector3(0, 0, -6), Vector3(2, 0, -6), Vector3(0, 0, 5)])
	await _press("greek_fire")
	await _until(func() -> bool: return ghouls[0].state == Ghoul.State.DAZED, 90)
	_check(player.fires == 1, "fogo grego gasta uma das 2 unidades")
	_check(ghouls[0].health == 120.0 and ghouls[1].health == 120.0 and ghouls[2].health == 160.0,
		"explosão tira 40 de todos na área e de ninguém fora (vida %d, %d, %d)" % [ghouls[0].health, ghouls[1].health, ghouls[2].health])
	_check(ghouls[1].state == Ghoul.State.DAZED and ghouls[0].is_burning() and ghouls[1].is_burning(), "todos na área atordoados e em chamas")
	var frames := 0
	while ghouls[0].state == Ghoul.State.DAZED and frames < 400:
		frames += 1
		await physics_frame
	_check(absf(frames / 60.0 - 2.5) < 0.25, "atordoamento de %.1f s" % (frames / 60.0))
	await _wait(200)
	_check(is_equal_approx(ghouls[0].health, 80.0) and not ghouls[0].is_burning(), "queima tira mais 40 em 5 s e apaga (vida %d)" % ghouls[0].health)
	await _press("greek_fire")
	await _wait(60)
	await _press("greek_fire")
	await _wait(5)
	_check(player.fires == 0 and player.state == Player.State.MOVE, "sem unidades, nada acontece")
	player.respawn(false)
	_check(player.fires == 2, "descansar repõe")

	await _reset([Vector3(0, 0, -5)])
	await _press("greek_fire")
	await _wait(6)
	await _press("dodge")
	_check(player.state == Player.State.DODGE and player.fires == 2, "esquiva cancela o arremesso sem gastar")

	await _reset([Vector3(0, 0, -5)])
	ghouls[0].health = 44.0
	await _press("greek_fire")
	await _until(func() -> bool: return ghouls[0].state == Ghoul.State.DOWN, 200)
	_check(ghouls[0].state == Ghoul.State.DOWN and not ghouls[0].is_burning(), "a queima derruba, e o fogo se apaga")
	_check(ghouls[0].can_be_staked() or ghouls[0].state_time < 0.5, "derrubado pelo fogo, aceita a estaca")


func _test_cross() -> void:
	await _reset([Vector3(0, 0, -4), Vector3(1.5, 0, -4), Vector3(0, 0, 3)])
	await _press("cross")
	await _wait(40)
	_check(ghouls[0].health == 40.0 and ghouls[1].health == 40.0 and ghouls[2].health == 160.0,
		"cruz tira 120 de quem está no cone (vida %d, %d, atrás %d)" % [ghouls[0].health, ghouls[1].health, ghouls[2].health])
	_check(player.cross_wait > 28.0, "e começa a recarregar")
	await _wait(40)
	await _press("cross")
	await _wait(3)
	_check(player.state == Player.State.MOVE, "não sai antes de recarregar")
	player.cross_wait = 0.1
	await _wait(10)
	await _press("cross")
	_check(player.state == Player.State.CROSS, "recarregada, sai de novo")
	await _wait(4)
	await _press("dodge")
	_check(player.state == Player.State.DODGE and player.cross_wait == 0.0, "esquiva cancela a cruz sem gastar")
	await _reset([Vector3(0, 0, -8)])
	await _press("cross")
	await _wait(40)
	_check(ghouls[0].health == 160.0, "cruz não alcança 8 m")
	await _reset([Vector3(0, 0, -1.5)])
	ghouls[0].start_attack("swipe")
	await _wait(roundi(ghouls[0]._attack.hits[0][0] * 60) - 12)
	await _press("cross")
	await _until(func() -> bool: return player.state == Player.State.HURT, 60)
	_check(player.state == Player.State.HURT and player.cross_wait == 0.0, "levar golpe antes do clarão não gasta a cruz")


func _test_boss(id: String) -> void:
	await _reset([])
	var boss: Boss = load("res://scenes/%s.tscn" % id).instantiate()
	boss.target = player
	boss.position = player.position + Vector3(0, 0, -5)
	arena.add_child(boss)
	boss.ai_enabled = false
	await _wait(3)
	player.cursor = boss.global_position
	await _press("greek_fire")
	await _until(func() -> bool: return boss.is_burning(), 90)
	_check(boss.state == Ghoul.State.DAZED and boss.health == boss.max_health - 40.0, "%s: o fogo fere e atordoa" % id)
	await _wait(85)
	_check(boss.state != Ghoul.State.DAZED, "%s: atordoado só por 1,2 s" % id)
	player.cursor = boss.global_position
	await _press("greek_fire")
	var dazed := false
	for i in 60:
		dazed = dazed or boss.state == Ghoul.State.DAZED
		await physics_frame
	_check(not dazed and boss.health < boss.max_health - 80.0, "%s: o segundo fogo seguido fere, mas não atordoa" % id)
	boss.health = boss.max_health * boss.rage_at + 2.0
	boss.ignite(8.0, 2.0)
	await _wait(60)
	_check(boss._rage_due or boss.enraged, "%s: a queima também leva à segunda fase" % id)
	boss.health = 3.0
	boss.state = Ghoul.State.CHASE
	boss.ignite(8.0, 2.0)
	await _wait(60)
	_check(boss.is_gone(), "%s: pode morrer queimado" % id)
	boss.queue_free()
	await _wait(2)


func _test_domestic() -> void:
	await _reset([])
	var ghoul: Ghoul = load("res://scenes/ghoul_domestico.tscn").instantiate()
	ghoul.target = player
	ghoul.ai_enabled = false
	ghoul.position = player.position + Vector3(0, 0, -5)
	arena.add_child(ghoul)
	await _wait(3)
	player.cursor = ghoul.global_position
	await _press("greek_fire")
	await _wait(60)
	_check(ghoul.state == Ghoul.State.DAZED and ghoul.is_burning(), "ghoul doméstico: atordoado e em chamas")
	ghoul.queue_free()
	await _wait(2)


## Uma fase de verdade: as duas cenas postas nela funcionam sem código próprio.
func _test_stage() -> void:
	Progress.save_path = "user://teste_reliquias.save"
	Progress.clear()
	var stage: Stage = load("res://scenes/cidade_world.tscn").instantiate()
	var found := {}
	for id: String in ["fogo_grego", "cruz"]:
		found[id] = load("res://scenes/props/%s.tscn" % id).instantiate()
		stage.add_child(found[id])
	var another: Pickup = load("res://scenes/props/fogo_grego.tscn").instantiate()
	stage.add_child(another)
	root.add_child(stage)
	await _wait(3)
	var matteo := stage.player
	_check(matteo.relics_found.is_empty(), "a fase começa sem os itens")
	await _press("cross")
	_check(matteo.state == Player.State.MOVE, "sem achar a cruz, a tecla não faz nada")
	for id: String in found:
		found[id].use()
	await _wait(2)
	_check(matteo.relics_found == ["fogo_grego", "cruz"] and matteo.fires == 2, "pegar dá os dois, com 2 fogos gregos")
	another.use()
	await _wait(2)
	_check(matteo.max_fires == 3, "outro achado aumenta para 3")
	Progress.keep(matteo)
	matteo.relics_found.clear()
	matteo.max_fires = 0
	Progress.restore(matteo)
	_check(matteo.relics_found == ["fogo_grego", "cruz"] and matteo.fires == 3, "vão junto no progresso salvo")
	Progress._kept.erase("relics")
	Progress._kept.erase("fires")
	_check(Progress.restore(matteo) and matteo.relics_found.is_empty(), "jogo salvo antigo ainda abre")
	Progress.clear()
	stage.queue_free()
	await _wait(2)


func _take_shots() -> void:
	seed(3)
	var main: Node = load("res://scenes/arena.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	root.size = Vector2i(1920, 1080)
	arena = main.get_node("WorldView/World")
	main.hud.show_controls = false
	player = arena.player
	player.read_mouse = false
	RenderingServer.render_loop_enabled = false
	await _wait(5)
	var places := [Vector3(-1, 0, -4.5), Vector3(1.2, 0, -5), Vector3(0.2, 0, -3.2)]
	await _reset(places)
	await _press("greek_fire")
	for moment: Array in [[9, "fogo_preparo"], [18, "fogo_voo"], [20, "fogo_explosao"], [12, "fogo_explosao_2"], [70, "fogo_queima"]]:
		await _wait(moment[0])
		await _shot(moment[1])
	await _reset(places)
	await _press("cross")
	for moment: Array in [[20, "cruz_preparo"], [5, "cruz_clarao"], [6, "cruz_clarao_2"], [200, "cruz_recarga"]]:
		await _wait(moment[0])
		await _shot(moment[1])
	await _reset([])
	var x := -1.5
	for id: String in ["fogo_grego", "cruz"]:
		var prop: Node3D = load("res://scenes/props/%s.tscn" % id).instantiate()
		prop.position = player.position + Vector3(x, 0, -2)
		arena.add_child(prop)
		x += 3.0
	await _wait(10)
	await _shot("itens")
	var pause: PauseMenu = main.get_node("Pause")
	pause._pause()
	pause._list.open_controls()
	for i in 3:
		await process_frame
	await _shot("controles")
	quit()


func _shot(file: String) -> void:
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(file + ".png"))
	RenderingServer.render_loop_enabled = false


## Recomeça com um ghoul parado em cada posição, a partir de Matteo; o cursor fica no primeiro.
func _reset(places: Array) -> void:
	arena.restart_in = -1.0
	arena.ghoul_count = 3
	arena.start()
	ghouls = get_nodes_in_group("ghouls")
	for i in ghouls.size():
		var ghoul: Ghoul = ghouls[i]
		ghoul.ai_enabled = false
		if i >= places.size():
			ghoul.remove_from_group("ghouls")
			ghoul.queue_free()
			continue
		ghoul.global_position = player.global_position + places[i]
		ghoul.face(Vector3.BACK)
		ghoul.reset_physics_interpolation()
	player.face(Vector3.FORWARD)
	player.cursor = player.global_position + (places[0] if places else Vector3.FORWARD * 5)
	await _wait(4)


func _until(done: Callable, frames: int) -> void:
	while frames > 0 and not done.call():
		frames -= 1
		await physics_frame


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
