extends PoseAnimator
## Vampiro: sabre, casaca e capa. Nos clipes, "cape" ergue a capa e "spin" gira o corpo.

const CAPE := {"L": -1.0, "C": 0.0, "R": 1.0}

var _cape := Vector2.ZERO


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle["cape"] = Vector3.ZERO
	cycle["spin"] = Vector3.ZERO
	return cycle


func advance(delta: float, motion: Vector3) -> void:
	super(delta, motion)
	# Uma volta inteira termina onde começou; fora do clipe não há giro a desfazer.
	if not _clip_has("spin"):
		_pose["spin"] = Vector3.ZERO
	body.rotation.y = deg_to_rad(_pose["spin"].y)


func _secondary(delta: float) -> void:
	_swing_coat("Coat", delta)
	var lift: Vector3 = _pose["cape"]
	var wind := minf(_speed, 10.0) * 5.0
	var goal := Vector2(maxf(lift.x, lift.x * 0.5 + wind), lift.z)
	_cape = _cape.lerp(goal, 1.0 - exp(-12.0 * delta)) if delta > 0.0 else goal
	# O pano pende na vertical mesmo com o peito inclinado.
	var chest := (_turn("Hips") * _turn("Spine") * _turn("Chest")).get_euler()
	var upright := Basis(Vector3.RIGHT, -chest.x * 0.8)
	var now := Time.get_ticks_msec() * 0.003
	for strip: String in CAPE:
		var ripple := sin(now + CAPE[strip]) * (1.5 + _cape.x * 0.08)
		var turn := Basis.from_euler(Vector3(deg_to_rad(-_cape.x * 0.7 + ripple), 0, deg_to_rad(_cape.y * CAPE[strip])))
		_set_turn("Cape%s1" % strip, upright * turn)
		for i: int in [2, 3]:
			_set_turn("Cape%s%d" % [strip, i], Basis(Vector3.RIGHT, deg_to_rad(-_cape.x * 0.18 - ripple * 1.5)))


func _place_props() -> void:
	super()
	# A arma acompanha o giro do corpo.
	if sword:
		sword.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(_pose["spin"].y)), Vector3.ZERO) * sword.transform
