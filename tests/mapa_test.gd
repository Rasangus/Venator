extends SceneTree
## Mapa (M): chão das fases, descoberta, portões, nomes, tecla e jogo salvo.
## godot --headless --path . --fixed-fps 60 -s tests/mapa_test.gd
## Com -- --shots=pasta (e sem --headless), só salva imagens do mapa inteiro e de uma parte, nos dois idiomas.

const PHASES := {"ponte": Progress.BRIDGE, "cidade": Progress.CITY, "hospital": Progress.HOSPITAL, "floresta": Progress.FOREST, "mansao": Progress.MANSION}

var failures := 0
var shots := ""


func _initialize() -> void:
	Cutscene.enabled = false
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run()


func _run() -> void:
	Progress.save_path = "user://teste_mapa.save"
	DirAccess.remove_absolute(Progress.save_path)
	for phase: String in PHASES:
		await _test_phase(phase)
	if shots == "":
		await _test_gate()
		await _test_save()
	DirAccess.remove_absolute(Progress.save_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_phase(phase: String) -> void:
	Progress.clear()
	change_scene_to_file(PHASES[phase])
	await _wait(30)
	var stage: Stage = current_scene.world
	var map := stage.map
	var before := Time.get_ticks_usec()
	StageMap.new(stage, stage.find_children("*", "NavigationRegion3D", false, false)[0].navigation_mesh)
	print("       %s: %d ms para ler o chão" % [phase, (Time.get_ticks_usec() - before) / 1000])
	var total := map.floor_cells.count(1)
	var start := map.seen.count(1)
	_check(start > 100 and start < total / 2, "%s: no começo só se vê em volta (%d de %d)" % [phase, start, total])
	var lost: Array = stage.interactables.filter(func(thing: Node3D) -> bool: return not _near_floor(map, thing.global_position))
	_check(lost.is_empty(), "%s: itens e fogueiras ficam em chão do mapa %s" % [phase, lost])
	lost = stage.encounters.filter(func(group: Node3D) -> bool: return not group.get_children().all(
		func(spot: Node) -> bool: return spot is not Marker3D or _near_floor(map, spot.global_position)))
	_check(lost.is_empty(), "%s: todo grupo de inimigos também %s" % [phase, lost])
	_check(map.gates().all(func(gate: Gate) -> bool: return _near_floor(map, gate.position)), "%s: e os portões" % phase)

	await _key(KEY_M)
	var panel: MapPanel = current_scene.get_node("Map")
	_check(paused and panel.visible and not current_scene.hud.visible, "%s: M abre o mapa e para o jogo" % phase)
	await _shot(phase + "_comeco")
	await _key(KEY_ESCAPE)
	await _wait(3)
	_check(not paused and not panel.visible and not current_scene.get_node("Pause").visible, "%s: Esc fecha sem abrir a pausa" % phase)
	if shots:
		map.seen = map.floor_cells.duplicate()
		for bonfire in stage.find_children("*", "Bonfire", true, false):
			bonfire.ignite()
		Settings.language = "pt"
		TranslationServer.set_locale("pt")
		# Áreas de exemplo, enquanto a cena não traz as suas.
		if phase == "cidade" and not stage.has_node("Areas"):
			var areas := Node3D.new()
			areas.name = "Areas"
			for sample: Array in [["Cemitério", Rect2(-42, -124, 32, 26)], ["Mercado", Rect2(36, -86, 22, 28)], ["Praça", Rect2(-16, -82, 40, 30)]]:
				var area := Node3D.new()
				area.set_meta("label", sample[0])
				area.set_meta("rect", sample[1])
				areas.add_child(area)
			stage.add_child(areas)
		before = Time.get_ticks_usec()
		await _key(KEY_M)
		print("       %s: %d ms para abrir" % [phase, (Time.get_ticks_usec() - before) / 1000])
		await _shot(phase + "_inteiro")
		await _key(KEY_M)
		TranslationServer.set_locale("en")


func _test_gate() -> void:
	Progress.clear()
	change_scene_to_file(Progress.CITY)
	await _wait(30)
	var stage: Stage = current_scene.world
	var gate: Gate = stage.get_node("FechoPortaoHospital")
	var beyond := gate.position + Vector3(0, 0, -5)
	stage.player.controls_enabled = false
	stage.player.global_position = gate.position + Vector3(0, 0.1, 3)
	await _wait(60)
	_check(stage.map.knows(gate.position + Vector3(0, 0, 3)) and not stage.map.knows(beyond), "portão fechado tapa o outro lado")
	gate.open()
	stage.player.global_position = gate.position + Vector3(0, 0.1, 1.6)
	await _wait(60)
	_check(stage.map.knows(beyond), "aberto, mostra")
	stage.busy = true
	await _key(KEY_M)
	_check(not paused, "não abre durante transições")
	stage.busy = false


func _test_save() -> void:
	Progress.clear()
	change_scene_to_file(Progress.BRIDGE)
	await _wait(30)
	current_scene.world._finish()
	await _wait(90)
	var stage: Stage = current_scene.world
	stage.player.global_position = Vector3(0, 0.1, -25)
	await _wait(60)
	var seen := stage.map.seen.duplicate()
	change_scene_to_file(MainMenu.SCENE)
	await _wait(30)
	Progress.clear()
	_check(Progress.load_saved(), "sair da fase mantém o jogo salvo")
	Progress.resume()
	await _wait(3)
	stage = current_scene.world
	_check(stage is City and stage.map.knows(Vector3(0, 0, -25)) and stage.map.seen.count(1) >= seen.count(1), "Continuar traz o mapa descoberto")
	Progress.new_game()
	await _wait(30)
	_check(Progress.maps.is_empty() or not Progress.maps.has("res://scenes/cidade_world.tscn"), "Novo jogo esquece o mapa")


func _near_floor(map: StageMap, point: Vector3) -> bool:
	var middle := StageMap.cell_at(point)
	for z in range(-4, 5):
		for x in range(-4, 5):
			if map.is_floor(middle + Vector2i(x, z)):
				return true
	return false


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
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
