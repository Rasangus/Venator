extends SceneTree
## Menu principal, opções, jogo salvo e pausa, com teclas e cliques simulados.
## godot --headless --path . --fixed-fps 60 -s tests/menu_test.gd
## Com -- --shots=pasta (e sem --headless), só salva imagens.

var failures := 0
var shots := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd cuida delas
	Progress.save_path = "user://teste.save"
	DirAccess.remove_absolute(Progress.save_path)
	var volume: int = Settings.volumes.musica
	change_scene_to_file(MainMenu.SCENE)
	await _wait(60)
	volume = Settings.volumes.musica
	var list: MenuList = current_scene.list
	_check(Music.playing() == "menu", "a faixa do menu toca")
	_check(_labels(list) == ["Novo jogo", "Opções", "Controles", "Créditos", "Sair"], "sem jogo salvo, não há Continuar")
	await _shot("menu")
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	_check(list.heading == "Opções", "Enter abre as opções")
	await _key(KEY_S)
	await _key(KEY_LEFT)
	_check(Settings.volumes.musica == maxi(volume - 1, 0), "a seta abaixa a música")
	await _shot("opcoes")
	await _click(list, Vector2(MenuList.BAR_X + 3 * MenuList.STEP - 3, list._top() + MenuList.ROW + 5))
	_check(Settings.volumes.musica == 3, "clicar na barra escolhe o volume")
	_check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Musica")) < -15.0, "o canal acompanha")
	Settings.set_volume("musica", volume)
	await _key(KEY_ESCAPE)
	_check(list.heading == "" and list.selected == 1, "Esc volta à primeira página")
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _shot("controles")
	# A janela com menos linhas de pixels entre as comuns. Sem tela, ela seria de 64 x 64.
	var window := root.size
	root.size = Vector2i(1366, 768)
	await process_frame
	await process_frame
	_check(list.position.y >= 0.0 and list.position.y + list.height() < current_scene.overlay.size.y, "os controles cabem na tela (%d + %d de %d)" % [list.position.y, list.height(), current_scene.overlay.size.y])
	root.size = window
	await process_frame
	await _key(KEY_ESCAPE)
	await _click(list, Vector2(10, 5))
	await _wait(90)
	_check(current_scene.scene_file_path == Progress.BRIDGE, "clicar em Novo jogo abre a ponte")
	_check(Music.playing() == "exploracao", "a música muda com a fase")

	var stage: Stage = current_scene.world
	var pause: PauseMenu = current_scene.get_node("Pause")
	stage.busy = true
	await _key(KEY_ESCAPE)
	_check(not paused, "não pausa durante transições")
	stage.busy = false
	await _wait(2)
	await _key(KEY_ESCAPE)
	_check(paused and pause.visible, "Esc pausa")
	await _shot("pausa")
	await _key(KEY_SPACE)
	await _wait(6)
	_check(not paused and current_scene.hud.visible, "Continuar volta ao jogo")
	_check(stage.player.state == Player.State.MOVE, "e o Espaço não vira esquiva")

	stage._improve()
	await _wait(5)
	await _key(KEY_ESCAPE)
	await _wait(5)
	_check(not paused and not stage.busy and not current_scene.hud.upgrades.visible, "o Esc que fecha as melhorias não pausa")

	# Passar de fase salva; o menu oferece continuar dela com as armas.
	stage.player.armor = 1
	stage.player.guns_found.append("flintlock")
	stage.player.equip_gun("flintlock")
	stage.player.samples = 8
	stage.player.raise_skill("vida")
	stage._finish()
	await _wait(90)
	_check(current_scene.scene_file_path == Progress.CITY, "o fim da ponte abre a cidade")
	await _key(KEY_ESCAPE)
	for i in 3:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _wait(60)
	_check(current_scene is MainMenu and not paused, "a pausa volta ao menu")
	list = current_scene.list
	_check(_labels(list)[0] == "Continuar" and list.entries[0].note_value == "Cidade", "o menu oferece continuar da cidade")
	await _shot("menu_continuar")
	await _key(KEY_ENTER)
	await _wait(90)
	_check(current_scene.scene_file_path == Progress.CITY, "Continuar abre a cidade")
	var player: Player = current_scene.world.player
	_check(player.armor == 1 and player.gun != null and player.gun.id == "flintlock", "com o sobretudo e a flintlock")

	_check(player.samples == 3 and player.skills.vida == 1 and is_equal_approx(player.health, 105.0), "e com as amostras e os pontos")
	Progress.new_game()
	await _wait(60)
	player = current_scene.world.player
	_check(player.samples == 0 and player.skills.vida == 0 and player.max_health == 100.0, "Novo jogo zera amostras e pontos")

	var broken := FileAccess.open(Progress.save_path, FileAccess.WRITE)
	broken.store_var({"phase": "res://outra.tscn", "kept": {}})
	broken.close()
	_check(not Progress.load_saved(), "um arquivo inválido é ignorado")
	DirAccess.remove_absolute(Progress.save_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _labels(list: MenuList) -> Array:
	return list.entries.map(func(entry: Dictionary) -> String: return entry.label)


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)


func _click(list: MenuList, at: Vector2) -> void:
	var where := list.get_global_transform_with_canvas() * at
	root.warp_mouse(where)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = where
		event.global_position = where
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _shot(shot_name: String) -> void:
	if shots:
		await _wait(5)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s.png" % [shots, shot_name])


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", what])
	failures += 0 if ok else 1
