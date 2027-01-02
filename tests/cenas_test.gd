extends SceneTree
## Cenas ao obter itens: pegar cada item de verdade, com o jogo parado, pular e voltar ao normal.
## godot --headless --path . --fixed-fps 60 -s tests/cenas_test.gd -- --fase=ponte (ou cidade, hospital, floresta, mansao)
## Com --shots=pasta (e sem --headless), salva três imagens de cada cena; --only=nome limita a um item.

const ITEMS := {
	"ponte": ["Flintlock", "Chave", "sobretudo"],
	"cidade": ["Machado", "Bacamarte", "Chave", "AguaBenta", "Frasco"],
	"hospital": ["Revolver", "ChaveDiretor", "Besta", "Chave", "AguaBenta", "Frasco", "chapeu"],
	"floresta": ["Frasco"],
	"mansao": ["Claymore", "Mosquete", "BrasaoAposentos", "BrasaoCapela", "Frasco"],
}
const SHOTS := {"pegar": 0.62, "erguer": 2.0, "olhar": 3.5}

var failures := 0
var phase := "ponte"
var shots := ""
var only := ""
var main: Node
var stage: Stage
var player: Player


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fase="):
			phase = arg.trim_prefix("--fase=")
		elif arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
		elif arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
	_run()


func _run() -> void:
	Progress.save_path = "user://teste_cenas.save"
	Progress.seen_scenes["abertura"] = true
	main = load("res://scenes/%s.tscn" % phase).instantiate()
	root.add_child(main)
	await physics_frame
	stage = main.get_node("WorldView/World")
	player = stage.player
	player.read_mouse = false
	# Só desenha os quadros salvos; exige --fixed-fps.
	RenderingServer.render_loop_enabled = false
	await _wait(40)
	for item: String in ITEMS[phase]:
		if only.is_empty() or item == only:
			await _test_item(item)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_item(item: String) -> void:
	var size := player.camera_rig.camera.size
	var armored := item in ["sobretudo", "chapeu"]
	var heals := player.max_heals
	# Os ghouls que acordaram com o item anterior voltam a dormir.
	stage._reset_encounters()
	player.respawn(false)
	if armored:
		player.armor = 1 if item == "sobretudo" else 2
		# Como no fim de uma luta: a cena espera o golpe acabar.
		player.strike(Vector3.FORWARD)
		stage.show_item(item)
		await _wait(5)
		_check(not paused, "%s: espera o golpe acabar" % item)
		await _wait(80)
	else:
		var pickup: Pickup = stage.get_node(item)
		await _reach(pickup)
		_check(stage.nearby == pickup, "%s: ao alcance" % item)
		await _press("stake")
	var scene := _scene()
	_check(scene != null and paused and stage.busy, "%s: cena começa e o jogo para" % item)
	if scene == null:
		return
	# Inimigos e vida não mudam enquanto a cena toca.
	var ghouls := get_nodes_in_group("ghouls").map(func(ghoul: Ghoul) -> Vector3: return ghoul.global_position)
	var health := player.health
	var start := Engine.get_physics_frames()
	for moment: String in SHOTS:
		while Engine.get_physics_frames() - start < SHOTS[moment] * 60.0:
			await physics_frame
		if shots:
			RenderingServer.render_loop_enabled = true
			await _wait(3)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(shots.path_join("%s_%s_%s.png" % [phase, item, moment]))
			RenderingServer.render_loop_enabled = false
	_check(get_nodes_in_group("ghouls").map(func(ghoul: Ghoul) -> Vector3: return ghoul.global_position) == ghouls
		and player.health == health, "%s: nada se mexe durante a cena" % item)
	await _wait(60)
	_check(not paused and not stage.busy and main.hud.visible, "%s: a cena acaba sozinha" % item)
	_check(is_equal_approx(player.camera_rig.camera.size, size) and player.camera_rig.camera.near == 1.0, "%s: câmera volta" % item)
	_check(player._melee_mount.visible and not player._gun_mount.visible and player.state == Player.State.MOVE, "%s: mãos voltam" % item)
	# O das armaduras vem do fim da luta, em ponte_test e hospital_test.
	_check(armored or not main.hud._notices.is_empty(), "%s: aviso pequeno depois da cena" % item)
	if item == "Frasco":
		_check(player.max_heals == heals + 1, "Frasco: mais uma cura")
	main.hud.clear_messages()

	# De novo: só segurar E pula, e a tecla não pode escapar para o jogo.
	stage.show_item(scene.id, null if armored else stage.get_node(item))
	await _wait(5)
	_check(paused, "%s: cena de novo" % item)
	await _wait(25)
	for action: String in ["stake", "dodge", "attack", "ui_accept", "ui_cancel"]:
		await _press(action)
	_check(paused, "%s: um toque não pula" % item)
	Input.action_press("stake")
	await _wait(40)
	_check(paused, "%s: E por menos de 1 s não pula" % item)
	await _wait(30)
	Input.action_release("stake")
	await _wait(3)
	_check(not paused and player.state == Player.State.MOVE and player.stamina == player.max_stamina, "%s: segurar E pula" % item)
	if not armored:
		_check(not (stage.get_node(item) as Pickup).get_node("Item").visible, "%s: item some do cenário" % item)


## Chega ao item por onde houver chão livre.
func _reach(pickup: Pickup) -> void:
	var center := pickup.global_position
	for i in 16:
		var away := Vector3.BACK.rotated(Vector3.UP, TAU * i / 16.0) * minf(pickup.radius - 0.4, 2.0)
		player.global_position = center + away + Vector3.UP * 0.1
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
		if not player.test_move(player.global_transform, Vector3.UP * 0.05) and not player.wall_between(center + away * 0.6):
			break
	player.camera_rig.snap_to_target()
	await _wait(5)


func _scene() -> ItemScene:
	for child in stage.get_children():
		if child is ItemScene and not child.is_queued_for_deletion() and not child._closing:
			return child
	return null


func _press(action: String) -> void:
	Input.action_press(action)
	await _wait(2)
	Input.action_release(action)
	await _wait(2)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
