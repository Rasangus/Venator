extends SceneTree
## Joga a cena principal com entradas simuladas e confere o resultado.
## godot --path . --fixed-fps 60 -s tests/smoke_test.gd [-- --shots=pasta]

## Avisa quando todos já se moveram no quadro, antes do desenho.
class Probe extends Node:
	signal drawn

	func _ready() -> void:
		process_priority = 1000

	func _process(_delta: float) -> void:
		drawn.emit()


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
	await physics_frame
	var world := main.get_node("WorldView/World")
	var player: CharacterBody3D = world.get_node("Player")
	var rig: Node3D = world.get_node("CameraRig")
	var camera: Camera3D = rig.get_node("Camera")
	_draw(false)
	await _wait(40)
	_check(player.is_on_floor(), "jogador apoiado no chão")
	await _shot("ponte")

	# Cada tecla tem de mover o jogador na direção correspondente da tela.
	var walked := 0.0
	for test in [[KEY_W, Vector3.UP, "W sobe"], [KEY_S, Vector3.DOWN, "S desce"],
			[KEY_A, Vector3.LEFT, "A vai à esquerda"], [KEY_D, Vector3.RIGHT, "D vai à direita"]]:
		_teleport(player, rig, Vector3(0, 0.1, 62))
		await _wait(5)
		var from := player.global_position
		await _hold([test[0]], 40)
		var moved := player.global_position - from
		walked = Vector2(moved.x, moved.z).length()
		var on_screen: Vector3 = rig.global_basis.inverse() * moved
		on_screen.z = 0
		_check(walked > 1.8 and on_screen.normalized().dot(test[1]) > 0.99, "%s na tela (%.1f m)" % [test[2], walked])
		await _wait(15)

	var from := player.global_position
	await _hold([KEY_W, KEY_SHIFT], 40, "correndo")
	_check(from.distance_to(player.global_position) > walked * 1.3, "Shift corre mais rápido")

	# Mira: o ponto do chão calculado tem de cair de volta sob o cursor.
	rig.set_process(false)
	main.set_process(false)
	rig.pointer = Vector2(90, 60)
	var aim: Vector3 = rig.mouse_ground_point()
	_check(absf(aim.y) < 0.01 and camera.unproject_position(aim).distance_to(rig.pointer) < 0.5, "cursor aponta para o chão")
	rig.set_process(true)
	main.set_process(true)

	# A câmera só pode parar em posições inteiras da grade de pixels.
	_key(KEY_D, true)
	var worst := 0.0
	for i in 20:
		await process_frame
		var grid: Vector2 = Vector2(rig.global_position.dot(rig.global_basis.x), rig.global_position.dot(rig.global_basis.y)) / rig.texel
		worst = maxf(worst, (grid - grid.round()).abs().length())
	_key(KEY_D, false)
	_check(worst < 0.02, "câmera presa à grade de pixels")

	# Andando em ritmo constante, Matteo fica no mesmo pixel da tela, sem tremer.
	_teleport(player, rig, Vector3(0, 0.1, 62))
	_key(KEY_W, true)
	_key(KEY_D, true)
	await _wait(70)
	var spots := {}
	var phase := 0.0
	var probe := Probe.new()
	root.add_child(probe)
	for i in 60:
		await probe.drawn
		var at := CameraRig.to_pixels(player.get_global_transform_interpolated().origin, rig.global_basis, rig.texel)
		var eye := CameraRig.to_pixels(rig.global_position, rig.global_basis, rig.texel)
		spots[Vector2i((at.round() - eye).round())] = true
		var mesh: MeshInstance3D = player.find_children("*", "MeshInstance3D", true, false)[0]
		var shift: Vector3 = mesh.get_instance_shader_parameter("pixel_shift")
		var drawn := at + CameraRig.to_pixels(shift, rig.global_basis, rig.texel)
		phase = maxf(phase, (drawn - drawn.round()).length())
	_key(KEY_W, false)
	_key(KEY_D, false)
	probe.queue_free()
	_check(spots.size() <= 2, "Matteo parado na tela enquanto anda (%d posições)" % spots.size())
	_check(phase < 0.02, "Matteo encaixado na grade de pixels")

	var column: Node3D = world.get_node("Objetos/Coluna")
	_teleport(player, rig, column.global_position + Vector3(3, 0.1, 3))
	await _hold([KEY_W], 90)
	var gap := player.global_position - column.global_position
	_check(maxf(absf(gap.x), absf(gap.z)) > 2.1, "colisão com a coluna")
	await _shot("praca")

	# Passagem da torre: W+D na tela é -Z no mundo.
	_teleport(player, rig, Vector3(0, 0.1, 30))
	await _hold([KEY_W, KEY_D, KEY_SHIFT], 60, "torre")
	await _hold([KEY_W, KEY_D, KEY_SHIFT], 75)
	_check(player.global_position.z < 18.0, "passagem da torre livre")
	var tower: Building = world.get_node("Edificios/TorrePonte")
	_teleport(player, rig, Vector3(0, 0.1, 23))
	await _wait(40)
	_check(_visible_height(tower) < 1.1, "torre se abre com o jogador embaixo")
	_teleport(player, rig, Vector3(0, 0.1, 50))
	await _wait(40)
	_check(_visible_height(tower) > 20.0, "torre se fecha quando ele sai")

	player.global_position.y = -30.0
	await _wait(30)
	_check(player.global_position.distance_to(player.spawn_point) < 0.5, "queda volta ao início")

	for window_size in [Vector2i(1920, 1080), Vector2i(1366, 768), Vector2i(2560, 1440)]:
		root.size = window_size
		await _wait(3)
		var low: Vector2 = main.get_node("WorldView").size
		var screen: TextureRect = main.get_node("Screen")
		var ratio := screen.size / low
		var visible := root.get_visible_rect().size
		var end := screen.position + screen.size
		_check(ratio.x == ratio.y and ratio.x == floorf(ratio.x)
				and screen.position.x <= 0 and screen.position.y <= 0 and end.x >= visible.x and end.y >= visible.y,
			"pixels inteiros em %s (escala %d)" % [visible, ratio.x])

	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _visible_height(building: Building) -> float:
	return building.get_node("Corpo").get_instance_shader_parameter("visible_height")


## Só desenha perto das capturas, para o teste rodar rápido sem placa de vídeo.
## Exige --fixed-fps; remover se o jogo passar a usar partículas de GPU.
func _draw(enabled: bool) -> void:
	RenderingServer.render_loop_enabled = enabled


func _teleport(player: CharacterBody3D, rig: Node3D, to: Vector3) -> void:
	player.global_position = to
	player.velocity = Vector3.ZERO
	player.reset_physics_interpolation()
	rig.snap_to_target()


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
	_draw(true)
	await _wait(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(name + ".png"))
	_draw(false)


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
