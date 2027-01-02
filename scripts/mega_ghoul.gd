class_name MegaGhoul
extends GhoulVariation
## Mega ghoul: bem maior, mais forte e com muito mais vida. Lento; quase nada o interrompe.
## Varre de perto, esmaga o chão em volta e, de longe, investe com o ombro.

func _attacks() -> Dictionary:
	return MegaMoves.ATTACKS


func _clips() -> Dictionary:
	return MegaMoves.CLIPS


func _choose(distance: float, delta: float) -> String:
	if distance > 4.2 and distance < 8.0 and randf() < 1.1 * delta:
		return "rush"
	if distance > 2.8:
		return ""
	# Quem dá a volta nele leva a pancada em círculo.
	var aside := rad_to_deg(facing().angle_to(flat_to(target.global_position))) > 50.0
	return "slam" if aside or randf() < 0.4 else "swat"


func _on_swing(index: int) -> void:
	if attack_name != "slam":
		Sfx.play(self, "corte_pesado")
		if attack_name == "rush":
			target.camera_rig.shake(0.3)
		return
	Sfx.play(self, "queda", 3.0)
	target.camera_rig.shake(0.7)
	for i in 12:
		var away := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 12.0)
		Fx.burst(get_parent(), global_position + away * 1.5 + Vector3.UP * 0.1, Fx.DUST, 7, 6.0, away + Vector3.UP * 0.25, 0.13, 0.45, 18.0)


func _fall() -> void:
	super()
	target.camera_rig.shake(0.5)
