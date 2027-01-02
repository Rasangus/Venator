extends PoseAnimator
## Stefan, tenente da guarda, na forma humana. Só aparece nas cenas e não leva arma.


func _secondary(delta: float) -> void:
	_swing_coat("Coat", delta)
	# De joelhos, as abas dobram no chão; de costas, a de trás fica sob as pernas e a da frente, sobre elas.
	var knee := minf(body.bone_position(_bones["LeftLowerLeg"]).y, body.bone_position(_bones["RightLowerLeg"]).y)
	var lying := smoothstep(0.8, 1.4, rotation.x)
	_settle(1.0 - smoothstep(0.1, 0.34, knee), 0.08, -0.5, 0.1, 0.3)
	_settle(lying, 0.2, 0.0, -0.16, 0.0)


## Leva as abas de trás e da frente, por partes, a um giro fixo.
func _settle(amount: float, back: float, back_end: float, front: float, front_end: float) -> void:
	if amount <= 0.0:
		return
	for side: String in ["L", "R"]:
		for part: Array in [["CoatB", "1", back], ["CoatB", "2", back_end], ["CoatF", "1", front], ["CoatF", "2", front_end]]:
			var bone: String = part[0] + side + part[1]
			_set_turn(bone, _turn(bone).slerp(Basis(Vector3.RIGHT, part[2]), amount))
