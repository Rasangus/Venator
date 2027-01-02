extends SceneTree
## O jogo do começo ao fim: cada fase leva à seguinte com o que Matteo ganhou, e "Continuar" volta a ela.
## godot --headless --path . --fixed-fps 60 -s tests/sequencia_test.gd

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	Cutscene.enabled = false
	Progress.save_path = "user://teste_sequencia.save"
	DirAccess.remove_absolute(Progress.save_path)
	Progress.clear()
	var order: Array = Progress.PHASES.keys()
	change_scene_to_file(order[0])
	await _arrive(order[0])
	for i in order.size():
		var stage: Stage = current_scene.get_node("WorldView/World")
		var player := stage.player
		_check(player.samples == i * 7 and player.max_waters == i, "%s: chega com o que tinha" % order[i])
		player.samples += 7
		player.max_waters += 1
		if stage is City:
			stage._guards.ghouls.clear() # a porta do hospital espera os ghouls do pátio
		stage._finish()
		var next: String = order[i + 1] if i + 1 < order.size() else Progress.ENDING
		await _arrive(next)
		_check(current_scene and current_scene.scene_file_path == next, "%s leva a %s" % [order[i], next])
		if next == Progress.ENDING:
			break
		# Fechar o jogo e continuar.
		Progress.clear()
		_check(Progress.load_saved(), "%s: dá para continuar" % next)
		Progress.resume()
		await _wait(5)
		await _arrive(next)
	DirAccess.remove_absolute(Progress.save_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _arrive(path: String) -> void:
	for i in 400:
		await physics_frame
		if current_scene and current_scene.scene_file_path == path:
			break
	await _wait(20)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _check(passed: bool, what: String) -> void:
	if not passed:
		failures += 1
	print("%s  %s" % ["ok   " if passed else "FALHA", what])
