extends SceneTree
## Menu de dev (F1): características e amostras de graça, controles na tela e salto de fase.
## godot --headless --path . --fixed-fps 60 -s tests/dev_test.gd
## Com -- --shots=pasta (e sem --headless), só salva imagens.

var failures := 0
var shots := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run()


func _run() -> void:
	ItemScene.enabled = false
	Cutscene.enabled = false
	Settings.file_path = "user://teste_dev.cfg"
	Progress.save_path = "user://teste_dev.save"
	change_scene_to_file(Progress.BRIDGE)
	await _wait(60)
	var dev: DevMenu = current_scene.get_node("Dev")
	var pause: PauseMenu = current_scene.get_node("Pause")
	var stage: Stage = current_scene.world
	var player: Player = stage.player
	var list: MenuList = dev._list

	stage.busy = true
	await _key(KEY_F1)
	_check(not paused, "F1 não abre durante transições")
	stage.busy = false
	await _wait(2)
	await _key(KEY_ESCAPE)
	await _key(KEY_F1)
	_check(pause.visible and not dev.visible, "nem por cima da pausa")
	await _key(KEY_ESCAPE)
	await _wait(6)

	await _key(KEY_F1)
	_check(paused and dev.visible, "F1 abre o menu e para o jogo")
	await _shot("inicio")
	await _key(KEY_ESCAPE)
	await _wait(6)
	_check(not paused and not dev.visible and not pause.visible, "Esc fecha sem abrir a pausa")
	await _key(KEY_F1)
	await _key(KEY_F1)
	await _wait(6)
	_check(not paused and not dev.visible and current_scene.hud.visible, "F1 de novo também fecha")

	await _key(KEY_F1)
	await _enter(list, "Características")
	var health := player.max_health
	await _key(KEY_ENTER)
	await _key(KEY_RIGHT)
	_check(player.skills.vida == 2 and player.samples == 0, "Enter e direita sobem a Vida sem amostras (%d)" % player.skills.vida)
	_check(player.max_health > health, "a vida máxima acompanha")
	await _enter(list, "Todas")
	_check(player.level() == 2 + Player.SKILLS.size(), "Todas sobe as cinco (nível %d)" % player.level())
	await _shot("caracteristicas")
	for i in 5:
		await _key(KEY_LEFT)
	_check(player.level() == 0 and is_equal_approx(player.max_health, health), "esquerda desce, sem passar de zero")
	_check(player.health <= player.max_health, "a vida não passa do máximo")
	await _key(KEY_RIGHT)
	await _enter(list, "Voltar")

	await _enter(list, "Dar amostras")
	await _key(KEY_ENTER)
	await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	_check(player.samples == 55, "dá 5 e 50 amostras (%d)" % player.samples)
	await _shot("amostras")
	await _enter(list, "Voltar")

	await _enter(list, "Controles na tela")
	_check(current_scene.hud.show_controls, "mostra os controles na tela")

	for phase: String in Progress.PHASES:
		if not dev.visible:
			await _wait(4)
			await _key(KEY_F1)
		list = dev._list
		await _enter(list, "Ir para a fase")
		if phase == Progress.BRIDGE:
			await _shot("fases")
		await _enter(list, Progress.PHASES[phase])
		await _wait(40)
		player = current_scene.hud.player
		_check(current_scene.scene_file_path == phase and not paused, "vai para %s" % Progress.PHASES[phase])
		_check(player.samples == 55 and player.level() == 5 and player.max_health > health, "com os pontos e as amostras")
		dev = current_scene.get_node("Dev")
	Progress.new_game()
	await _wait(40)
	_check(current_scene.hud.player.level() == 0 and current_scene.hud.player.samples == 0, "jogo novo começa do zero")
	for file in [Settings.file_path, Progress.save_path]:
		DirAccess.remove_absolute(file)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


## Desce até a entrada e aperta Enter.
func _enter(list: MenuList, label: String) -> void:
	for i in list.entries.size():
		if list.entries[list.selected].label == label:
			break
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _wait(2)


func _wait(frames: int) -> void:
	# Só os quadros das imagens são desenhados. Precisa de --fixed-fps 60.
	RenderingServer.render_loop_enabled = false
	for i in frames:
		await physics_frame


func _shot(shot_name: String) -> void:
	if shots == "":
		return
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(shot_name + ".png"))
	RenderingServer.render_loop_enabled = false


func _check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
	print("%s  %s" % ["ok   " if ok else "FALHA", text])
