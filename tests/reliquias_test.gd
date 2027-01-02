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
	await _test_water()
	await _test_cross()
	for boss: String in ["lobisomem", "vampiro", "jonathan"]:
		await _test_boss(boss)
	await _test_domestic()
	for id: String in ["ghoul", "ghoul_domestico", "ghoul_sombrio", "ghoul_mega", "ghoul_gargula", "ghoul_cacador", "ghoul_criada", "ghoul_mordomo",
			"ghoul_cozinheiro", "ghoul_besteiro", "ghoul_cavaleiro", "lobisomem", "vampiro", "jonathan", "linden"]:
		await _test_cower(id)
	arena.queue_free()
	await _wait(2)
	await _test_stage()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_fire() -> void:
	# Dois na área, um fora.
	await _reset([Vector3(0, 0, -6), Vector3(2, 0, -6), Vector3(0, 0, 5)])
	await _press("greek_fire")
	await _until(func() -> bool: return ghouls[0].state == Ghoul.State.BROKEN, 90)
	_check(player.fires == 1, "fogo grego gasta uma das 2 unidades")
	_check(ghouls[0].health == 120.0 and ghouls[1].health == 120.0 and ghouls[2].health == 160.0,
		"explosão tira 40 de todos na área e de ninguém fora (vida %d, %d, %d)" % [ghouls[0].health, ghouls[1].health, ghouls[2].health])
	_check(ghouls[1].state == Ghoul.State.BROKEN and ghouls[0].posture == ghouls[0].max_posture and ghouls[0].can_be_staked(),
		"a barra de stun enche e todos na área aceitam a estaca")
	_check(ghouls[0].is_burning() and ghouls[1].is_burning() and player.health == player.max_health, "em chamas, e Matteo, de longe, ileso")
	await _wait(330)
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


	# Finalizar com a estaca quem o fogo derrubou, e o fogo perto demais.
	await _reset([Vector3(0, 0, -4.2)])
	await _press("greek_fire")
	await _until(func() -> bool: return ghouls[0].state == Ghoul.State.BROKEN, 90)
	player.global_position = ghouls[0].global_position + Vector3(0, 0, 1.5)
	await _wait(30)
	await _press("stake")
	await _wait(80)
	_check(ghouls[0].is_gone(), "a estaca finaliza quem o fogo derrubou")
	await _reset([Vector3(0, 0, -2)])
	player.armor = 0
	await _press("greek_fire")
	await _until(func() -> bool: return player.state == Player.State.HURT, 90)
	_check(is_equal_approx(player.health, player.max_health - 40.0), "dentro da área, Matteo perde 40, sem morrer (vida %d)" % player.health)


func _test_water() -> void:
	await _reset([Vector3(0, 0, -2), Vector3(2, 0, -2), Vector3(0, 0, 5)])
	await _press("holy_water")
	await _wait(12)
	_check(is_instance_valid(player._marker), "o disco mostra a área no preparo")
	await _until(func() -> bool: return ghouls[0].health < 160.0, 90)
	await _wait(3)
	_check(player.waters == 2 and player.fires == 2, "água benta gasta uma das 3, e não o fogo grego")
	_check(ghouls[0].health == 80.0 and ghouls[1].health == 80.0 and ghouls[2].health == 160.0,
		"tira 80 de todos na área (vida %d, %d, %d)" % [ghouls[0].health, ghouls[1].health, ghouls[2].health])
	await _wait(200)
	_check(ghouls[0].health == 80.0 and ghouls[0].posture == 0.0 and ghouls[0].state == Ghoul.State.CHASE, "uma vez só, sem queimar nem atordoar")
	_check(player.health == player.max_health, "não fere Matteo, mesmo na área")
	await _press("holy_water")
	await _wait(6)
	await _press("dodge")
	_check(player.state == Player.State.DODGE and player.waters == 2 and player._marker == null, "esquiva cancela sem gastar")
	player.respawn(false)
	_check(player.waters == 3, "descansar repõe")


func _test_cross() -> void:
	# Um segundo na luz: cinzas, sem estaca. A luz continua até os 3 s. O que está atrás nada sofre.
	await _reset([Vector3(0, 0, -4), Vector3(1.2, 0, -4), Vector3(0, 0, 3)])
	var samples := player.samples
	await _press("cross")
	await _wait(25 + 45)
	_check(ghouls[0].state != Ghoul.State.DYING and ghouls[0].health < 140.0 and player._beam != null, "com 0,75 s de luz, ainda de pé e ferido (vida %d)" % ghouls[0].health)
	await _wait(25)
	_check(ghouls[0].state == Ghoul.State.DYING and player._beam != null, "com 1 s, vira cinzas, e a luz segue acesa")
	await _wait(50)
	_check(ghouls[0].is_gone() and ghouls[1].is_gone() and ghouls[0]._ashes, "os dois do cone viram cinzas")
	_check(ghouls[2].health == 160.0, "quem está atrás nada sofre")
	_check(player.samples == samples + 2, "cada um rende a sua amostra")
	await _wait(50)
	_check(player._beam != null, "a luz dura quase 3 s")
	await _wait(35)
	_check(player._beam == null and player.cross_wait > 118.0, "a luz se apaga e a cruz começa a recarregar (%.0f s)" % player.cross_wait)
	await _wait(60)
	_check(ghouls[0].model.get_child_count() > 0 and not ghouls[0].model.body.visible, "do corpo sobra só o monte de cinzas")
	await _press("cross")
	await _wait(3)
	_check(player.state == Player.State.MOVE, "não sai antes de recarregar")
	# Sair da luz antes do fim deixa só o dano.
	await _reset([Vector3(0, 0, -4)])
	await _press("cross")
	await _wait(25 + 36)
	ghouls[0].global_position = player.global_position + Vector3(0, 0, 4)
	await _wait(150)
	_check(ghouls[0].state == Ghoul.State.CHASE and ghouls[0].health >= 125.0 and ghouls[0].health <= 145.0, "0,6 s de luz tira só cerca de 24 (vida %d)" % ghouls[0].health)
	# Caído também vira cinzas; e a esquiva interrompe, com a recarga inteira.
	await _reset([Vector3(0, 0, -3)])
	ghouls[0].health = 1.0
	ghouls[0]._fall()
	await _press("cross")
	await _wait(25 + 185)
	_check(ghouls[0].is_gone() and ghouls[0]._ashes, "quem está caído na luz também vira cinzas")
	await _reset([Vector3(0, 0, -4)])
	await _press("cross")
	await _wait(6)
	await _press("dodge")
	_check(player.state == Player.State.DODGE and player.cross_wait == 0.0, "esquiva antes da luz não gasta a cruz")
	await _wait(40)
	await _press("cross")
	await _wait(25 + 60)
	await _press("dodge")
	_check(player.state == Player.State.DODGE and player._beam == null and player.cross_wait > 119.0,
		"esquiva apaga a luz, e a recarga é inteira (%.1f s)" % player.cross_wait)
	# Ghoul solto, com a inteligência ligada, fica preso na luz.
	await _reset([Vector3(0, 0, -5)])
	ghouls[0].ai_enabled = true
	for i in 200:
		player.cursor = ghouls[0].global_position
		if i == 0:
			Input.action_press("cross")
		elif i == 2:
			Input.action_release("cross")
		await physics_frame
	_check(ghouls[0].state == Ghoul.State.DYING and player.health == player.max_health, "um ghoul que avança de frente não escapa da luz")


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
	_check(is_equal_approx(boss.posture, boss.max_posture * 0.4) and not boss.can_be_staked(), "%s: e enche 40%% da barra de stun" % id)
	await _wait(85)
	_check(boss.state != Ghoul.State.DAZED, "%s: atordoado só por 1,2 s" % id)
	player.cursor = boss.global_position
	await _press("greek_fire")
	var dazed := false
	for i in 60:
		dazed = dazed or boss.state == Ghoul.State.DAZED
		await physics_frame
	_check(not dazed and boss.health < boss.max_health - 80.0, "%s: o segundo fogo seguido fere, mas não atordoa" % id)
	await _wait(300)
	boss.extinguish()
	boss.health = boss.max_health
	player.cursor = boss.global_position
	await _press("cross")
	await _wait(220)
	_check(absf(boss.max_health - boss.health - 300.0) < 26.0 and not boss.is_gone(), "%s: a luz tira 300 em 3 s, sem virar cinzas (tirou %d)" % [id, boss.max_health - boss.health])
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


## Com a inteligência ligada e no meio de um golpe: larga o golpe, recua e não ataca enquanto houver luz.
func _test_cower(id: String) -> void:
	var ghoul := await _light_up(id)
	var start: float = ghoul.flat_to(player.global_position).length()
	var boss := ghoul is Boss
	var attacked := false
	var cowered := true
	for i in 150 if boss else 45:
		await physics_frame
		attacked = attacked or ghoul.state == Ghoul.State.ATTACK
		cowered = cowered and ghoul.state == Ghoul.State.COWER
	var gone: float = ghoul.flat_to(player.global_position).length() - start
	_check(cowered and not attacked and gone > (2.0 if boss else 0.6) and player.health == player.max_health,
		"%s: recua da luz sem atacar (%.1f m)" % [id, gone])
	await _wait(60)
	if boss:
		await _until(func() -> bool: return ghoul.state != Ghoul.State.COWER, 30)
		_check(ghoul.state != Ghoul.State.COWER and not ghoul.is_gone(), "%s: volta a lutar quando a luz se apaga" % id)
	else:
		_check(ghoul.is_gone(), "%s: vira cinzas mesmo recuando" % id)
	ghoul.queue_free()
	await _wait(2)


## Deixa um inimigo começar um golpe e acende a luz nele.
func _light_up(id: String) -> Ghoul:
	await _reset([])
	var ghoul: Ghoul = load("res://scenes/%s.tscn" % id).instantiate()
	ghoul.target = player
	ghoul.position = player.position + Vector3(0, 0, -4)
	arena.add_child(ghoul)
	ghoul.ai_enabled = false
	if ghoul is Linden:
		ghoul.wake()
		ghoul.ai_enabled = false
	ghoul.face(Vector3.BACK)
	player.cursor = ghoul.global_position
	await _press("cross")
	await _wait(18)
	ghoul.ai_enabled = true
	ghoul.start_attack(ghoul._attacks().keys()[0])
	await _until(func() -> bool: return ghoul.state == Ghoul.State.COWER, 30)
	return ghoul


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
	_check(ghoul.state == Ghoul.State.BROKEN and ghoul.is_burning(), "ghoul doméstico: ajoelhado e em chamas")
	ghoul.queue_free()
	await _wait(2)


## Uma fase de verdade: as duas cenas postas nela funcionam sem código próprio.
func _test_stage() -> void:
	Progress.save_path = "user://teste_reliquias.save"
	Progress.clear()
	var stage: Stage = load("res://scenes/cidade_world.tscn").instantiate()
	var found := {}
	for id: String in ["fogo_grego", "agua_benta", "cruz"]:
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
	_check(matteo.relics_found == ["fogo_grego", "agua_benta", "cruz"] and matteo.fires == 2 and matteo.waters == 3, "pegar dá os três, com 2 fogos gregos e 3 águas bentas")
	another.use()
	await _wait(2)
	_check(matteo.max_fires == 3, "outro achado aumenta para 3")
	Progress.keep(matteo)
	matteo.relics_found.clear()
	matteo.max_fires = 0
	matteo.max_waters = 0
	Progress.restore(matteo)
	_check(matteo.relics_found == ["fogo_grego", "agua_benta", "cruz"] and matteo.fires == 3 and matteo.waters == 3, "vão junto no progresso salvo")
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
	for moment: Array in [[60, "cruz_luz"], [90, "cruz_luz_2"], [45, "cruz_brasa"], [20, "cruz_cinzas"], [60, "cruz_cinzas_2"]]:
		await _wait(moment[0])
		await _shot(moment[1])
	for id: String in ["ghoul", "ghoul_mega", "ghoul_gargula", "ghoul_cacador", "ghoul_mordomo", "ghoul_cavaleiro", "lobisomem", "vampiro", "jonathan", "linden"]:
		var ghoul := await _light_up(id)
		await _until(func() -> bool: return ghoul.state_time > 0.5 and ghoul._light_wait < 0.1, 60)
		await _shot("recuo_" + id)
		ghoul.queue_free()
	await _reset(places)
	await _press("holy_water")
	for moment: Array in [[12, "agua_preparo"], [33, "agua_respingo"], [8, "agua_respingo_2"]]:
		await _wait(moment[0])
		await _shot(moment[1])
	await _reset([])
	player.health = 30.0
	player._enter(Player.State.HEAL, "heal")
	await _wait(36)
	await _shot("cura")
	await _wait(14)
	await _shot("cura_2")
	await _wait(40)
	var x := -2.4
	for id: String in ["fogo_grego", "agua_benta", "cruz", "frasco_extra"]:
		var prop: Node3D = load("res://scenes/props/%s.tscn" % id).instantiate()
		prop.position = player.position + Vector3(x, 0, -2)
		arena.add_child(prop)
		x += 1.8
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
