extends SceneTree
## Confere os modelos: ossos, ciclos, frente, pés no chão, poses por código e arma na mão.
## godot --headless --path . -s tests/characters_test.gd

const BONES := ["Hips", "Spine", "Chest", "Neck", "Head", "LeftUpperArm", "RightUpperArm", "LeftLowerArm",
	"RightLowerArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg",
	"RightLowerLeg", "LeftFoot", "RightFoot"]
const WEAPONS := {"matteo": "Sabre", "ghoul_domestico": "Castical"}

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	for file in ["matteo", "ghoul", "ghoul_domestico", "lobisomem", "vampiro"]:
		var model: CharacterModel = load("res://scenes/characters/%s.tscn" % file).instantiate()
		root.add_child(model)
		_check(BONES.all(func(b: String) -> bool: return model.skeleton.find_bone(b) >= 0), file + ": ossos humanoides")
		for cycle in ["idle", "walk", "run"]:
			_check(model.player.has_animation(cycle)
				and model.player.get_animation(cycle).loop_mode == Animation.LOOP_LINEAR, "%s: ciclo %s" % [file, cycle])
		_check(model.mesh.mesh.surface_get_material(0) is ShaderMaterial, file + ": material do jogo")
		for s: Array in [[0.0, &"idle"], [model.walk_speed, &"walk"], [model.run_speed, &"run"]]:
			model.locomotion(s[0])
			_check(model.player.current_animation == s[1], "%s: %.1f m/s usa %s" % [file, s[0], s[1]])
		model.player.stop()
		model.skeleton.reset_bone_poses()
		_check(_bone(model, "LeftToes").z < _bone(model, "LeftFoot").z, file + ": frente em Z-")
		_check(_bone(model, "RightHand").x > 0.0, file + ": mão direita em X+")
		# Perna para a frente e braço direito para baixo, com os sinais de Node3D.rotation.
		model.turn_bone(model.skeleton.find_bone("LeftUpperLeg"), Basis(Vector3.RIGHT, PI / 2))
		_check(_bone(model, "LeftFoot").z < -0.5, file + ": turn_bone leva a perna à frente")
		model.turn_bone(model.skeleton.find_bone("RightUpperArm"), Basis(Vector3.BACK, -PI / 2))
		_check(_bone(model, "RightHand").y < _bone(model, "RightUpperArm").y - 0.3, file + ": turn_bone abaixa o braço")
		if file in WEAPONS:
			var weapon: Node3D = model.find_child(WEAPONS[file], true, false)
			await process_frame
			_check(weapon.global_position.distance_to(_bone(model, "RightHand")) < 0.25, file + ": arma na mão")
		model.queue_free()
	print("FALHAS: %d" % failures)
	quit(mini(failures, 1))


func _bone(model: CharacterModel, bone: String) -> Vector3:
	return (model.skeleton.global_transform
		* model.skeleton.get_bone_global_pose(model.skeleton.find_bone(bone))).origin


func _check(ok: bool, what: String) -> void:
	print(("ok     " if ok else "FALHOU ") + what)
	if not ok:
		failures += 1
