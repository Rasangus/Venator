extends SceneTree
## Joga a cena principal com entradas simuladas e confere o resultado.
## godot --path . --fixed-fps 60 -s tests/smoke_test.gd [-- --shots=pasta]

var failures := 0
var shots := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run()


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var player: CharacterBody3D = main.get_node("WorldView/World/Player")
	var rig: Node3D = main.get_node("WorldView/World/CameraRig")
	await _wait(40)
	_check(player.is_on_floor(), "jogador apoiado no chão")
	await _shot("parado")

	var start := player.global_position
	await _hold([KEY_W], 60)
	var walked := start - player.global_position
	_check(walked.z > 3.0 and absf(walked.x) < 0.1, "W anda para a frente da câmera (%.1f m)" % walked.z)
	await _wait(20)

	start = player.global_position
	await _hold([KEY_S, KEY_SHIFT], 60, "correndo")
	var ran := player.global_position.z - start.z
	_check(ran > walked.z * 1.3, "Shift corre mais rápido (%.1f m)" % ran)
	await _wait(20)

	# Mouse: 90 graus para a direita; depois disso, W deve andar para +X.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := InputEventMouseMotion.new()
		motion.screen_relative = Vector2(PI / 2 / rig.mouse_sensitivity, 0)
		Input.parse_input_event(motion)
		await _wait(2)
		_check(absf(rig.rotation.y + PI / 2) < 0.02, "mouse gira a câmera")
	else:
		print("AVISO  sem janela, giro aplicado direto na câmera")
		rig.look(Vector2(PI / 2 / rig.mouse_sensitivity, 0))
	start = player.global_position
	await _hold([KEY_W], 45)
	var moved := player.global_position - start
	_check(moved.x > 2.0 and absf(moved.z) < 0.2, "W acompanha o giro da câmera")
	await _shot("camera_girada")

	# A coluna da praça não pode ser atravessada, e a câmera não entra nela.
	var column: Node3D = main.get_node("WorldView/World/Objetos/Coluna")
	rig.look(Vector2(-PI / 2 / rig.mouse_sensitivity, 0))
	player.global_position = column.global_position + Vector3(0, 0.1, 5)
	player.reset_physics_interpolation()
	await _hold([KEY_W], 90)
	_check(player.global_position.z > column.global_position.z + 2.1, "colisão com a coluna")
	rig.look(Vector2(PI / rig.mouse_sensitivity, 0))
	await _wait(40)
	_check(rig.get_node("Arm").get_hit_length() < 2.0, "câmera encurta diante da coluna")
	await _shot("camera_colisao")

	# A passagem da torre leva da ponte à praça.
	rig.look(Vector2(PI / rig.mouse_sensitivity, 0))
	player.global_position = Vector3(0, 0.1, 31)
	player.reset_physics_interpolation()
	await _hold([KEY_W, KEY_SHIFT], 140)
	_check(player.global_position.z < 18.0, "passagem da torre livre")
	await _shot("praca")

	player.global_position.y = -30.0
	await _wait(30)
	_check(player.global_position.distance_to(player.spawn_point) < 0.5, "queda volta ao início")

	for window_size in [Vector2i(1920, 1080), Vector2i(1366, 768), Vector2i(2560, 1440)]:
		root.size = window_size
		await _wait(3)
		var low: Vector2 = main.get_node("WorldView").size
		var screen: Vector2 = main.get_node("Screen").size
		var ratio := screen / low
		var visible := root.get_visible_rect().size
		_check(ratio.x == ratio.y and ratio.x == floorf(ratio.x) and screen.x >= visible.x and screen.y >= visible.y,
			"pixels inteiros em %s (escala %d)" % [visible, ratio.x])

	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _hold(keys: Array, frames: int, shot := "") -> void:
	for k in keys:
		_key(k, true)
	await _wait(frames)
	if shot:
		await _shot(shot)
	for k in keys:
		_key(k, false)


func _shot(name: String) -> void:
	if shots.is_empty():
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
