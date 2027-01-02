extends SceneTree
## Contagem da partida, tela final e créditos.
## godot --headless --path . --fixed-fps 60 -s tests/final_test.gd
## Com -- --shots=pasta (e sem --headless), só salva imagens nos dois idiomas.

var failures := 0
var shots := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run()


func _run() -> void:
	Cutscene.enabled = false
	Settings.file_path = "user://teste_opcoes.cfg"
	Progress.save_path = "user://teste_final.save"
	DirAccess.remove_absolute(Settings.file_path)
	DirAccess.remove_absolute(Progress.save_path)
	if shots:
		await _take_shots()
	else:
		await _test_items()
		await _test_kills()
		_test_saved()
		await _test_pages()
	DirAccess.remove_absolute(Settings.file_path)
	DirAccess.remove_absolute(Progress.save_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## Os totais escritos em Tally são os das fases, e todo inimigo das fases tem nome na lista.
func _test_items() -> void:
	var there := {"roupa": 1} # o Traje de caçador, que Stefan deixa
	var nameless := []
	for phase: String in Progress.PHASES:
		Progress.clear()
		change_scene_to_file(phase)
		await _wait(10)
		var stage: Stage = current_scene.world
		for thing in stage.interactables:
			if thing is Pickup:
				var kind := Tally.kind_of(thing)
				there[kind] = there.get(kind, 0) + 1
		for encounter in stage.encounters:
			for ghoul in encounter.ghouls:
				var kind: String = ghoul.get_script().get_global_name()
				if not (Tally.GHOULS.has(kind) or Tally.BOSSES.has(kind)):
					nameless.append(kind)
	_check(nameless.is_empty(), "todo inimigo tem nome na contagem %s" % [nameless if nameless else ""])
	var listed := {}
	for kind: String in Tally.ITEMS:
		listed[kind] = Tally.ITEMS[kind][1]
	_check(there == listed, "os totais de itens batem com as fases: %s" % there)


func _test_kills() -> void:
	Progress.clear()
	change_scene_to_file(Progress.MANSION)
	await _wait(10)
	var stage: Stage = current_scene.world
	var boss: Encounter = stage.get_node("Encontros/Vampiro")
	var group: Encounter = stage.encounters.filter(func(one: Encounter) -> bool: return one.ghouls.size() > 1 and not one.boss)[0]
	var ghoul := group.ghouls[0]
	var kind: String = ghoul.get_script().get_global_name()
	ghoul.health = 1.0
	ghoul.take_hit(stage.player, stage.player.weapon.attacks[stage.player.weapon.light])
	_check(ghoul.state == Ghoul.State.DOWN and Tally.total_kills() == 0, "cair, sem a estaca, não conta")
	ghoul.stake()
	_check(Tally.kills == {kind: 1}, "a estaca conta uma morte do tipo certo (%s)" % kind)
	boss.wake()
	boss.summon(boss.ghouls[0].guard, Vector3(4, 0, -80))
	boss.ghouls[0].health = 1.0
	boss.ghouls[0].stake()
	await _wait(200)
	_check(boss.defeated and Tally.kills.get("Vampire") == 1 and not Tally.kills.has("KnightGhoul"), "o chefe conta; o servo que cai com ele, não")
	var case: Pickup = stage.interactables.filter(func(thing: Interactable) -> bool: return thing is SampleCase)[0]
	case.use()
	_check(Tally.items == {"maleta": 1}, "item pego conta")


func _test_saved() -> void:
	var player: Player = current_scene.world.player
	Progress.keep(player)
	Tally.add_item("arma")
	Progress.restore(player)
	_check(Tally.items == {"maleta": 1} and Tally.total_kills() == 2, "recomeçar a fase volta à contagem salva")
	Progress._kept.erase("kills")
	Progress._kept.erase("items")
	Progress.restore(player)
	_check(Tally.total_kills() == 0, "jogo salvo antigo, sem contagem, ainda abre")
	Progress.clear()


func _test_pages() -> void:
	Progress.finish()
	await _wait(300)
	var ending: Ending = current_scene
	await _tap(KEY_SPACE)
	_check(ending.page == Ending.Page.TALLY, "uma tecla leva do fim à contagem")
	await _tap(KEY_SPACE)
	_check(ending.page == Ending.Page.TALLY, "a seguinte só completa a contagem")
	await _tap(KEY_SPACE)
	_check(ending.page == Ending.Page.CREDITS, "e outra leva aos créditos")
	await _wait(120)
	await _tap(KEY_SPACE)
	_check(not ending._leaving, "uma tecla qualquer não sai dos créditos")
	ending._scrolled = ending._credits_height() + ending.overlay.size.y
	await _wait(200)
	_check(current_scene is MainMenu, "no fim deles, volta ao menu")
	current_scene.list.entries.filter(func(entry: Dictionary) -> bool: return entry.label == "Créditos")[0].action.call()
	await _wait(60)
	_check(current_scene is Ending and current_scene.page == Ending.Page.CREDITS, "o menu abre os créditos")
	await _tap(KEY_ESCAPE)
	await _wait(60)
	_check(current_scene is MainMenu, "Esc volta ao menu")
	var screen := 384.0 # 1920x1080
	for id: String in Settings.LANGUAGES:
		Settings.set_language(id)
		var wide := []
		for line in current_scene_credits():
			if line.size == Hud.TEXT_SIZE and Ending._width(line.text) > screen - 20:
				wide.append(line.text)
		for name: String in Tally.GHOULS.values() + Tally.BOSSES.values() + ["Inimigos mortos", "Chefes"]:
			if Ending._width(tr(name)) > Ending.LEFT_WIDTH - 24:
				wide.append(name)
		for name: String in Tally.ITEMS.values().map(func(item: Array) -> String: return item[0]) + ["Itens encontrados", "Tempo de jogo", "Mortes de Matteo"]:
			if Ending._width(tr(name)) > Ending.RIGHT_WIDTH - 40:
				wide.append(name)
		_check(wide.is_empty(), "tudo cabe na tela em %s %s" % [id, wide if wide else ""])
	var missing := []
	for line in current_scene_credits():
		for letter: String in line.text:
			if not line.font.has_char(letter.unicode_at(0)):
				missing.append(letter)
	_check(missing.is_empty(), "a fonte tem todas as letras dos créditos %s" % [missing if missing else ""])


func current_scene_credits() -> Array[Dictionary]:
	var ending := Ending.new()
	var lines := ending._lay_out_credits()
	ending.free()
	return lines


func _take_shots() -> void:
	for id: String in Settings.LANGUAGES:
		Settings.restore()
		Settings.set_language(id)
		Progress.clear()
		Progress.played = 3921.0
		Progress.deaths = 7
		Tally.kills = {"Ghoul": 64, "HunterGhoul": 41, "MegaGhoul": 15, "ShadowGhoul": 14, "GargoyleGhoul": 17, "DomesticGhoul": 12,
			"MaidGhoul": 10, "ButlerGhoul": 5, "CookGhoul": 4, "CrossbowGhoul": 5, "Matriarch": 1, "Linden": 1, "Werewolf": 1, "Warlock": 1, "Vampire": 1}
		Tally.items = {"arma": 7, "roupa": 2, "frasco": 3, "fogo_grego": 4, "agua_benta": 2, "cruz": 1, "maleta": 9, "chave": 6}
		Progress.finish()
		await _wait(20)
		var ending: Ending = current_scene
		ending._fade = 0.0
		ending._time = 12.0
		await _wait(170)
		await _shot("fim_" + id)
		ending._turn_to(Ending.Page.TALLY)
		ending._time = 9.0
		await _shot("contagem_" + id)
		ending._turn_to(Ending.Page.CREDITS)
		for at: int in [200, 380, 560, 760]:
			ending._scrolled = at
			ending._time = 1.0 if at == 200 else 9.0
			await _shot("creditos_%s_%d" % [id, at])


func _tap(key: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)


func _shot(name: String) -> void:
	RenderingServer.render_loop_enabled = true
	await _wait(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
