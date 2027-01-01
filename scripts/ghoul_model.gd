extends PoseAnimator
## Andar curvado e arrastado do ghoul.

@export var stride_length := 2.1

var _move := 0.0


func _locomotion(delta: float, motion: Vector3) -> Dictionary:
	var speed := Vector2(motion.x, motion.z).length()
	_move = move_toward(_move, clampf(speed / 4.5, 0.0, 1.2), 5.0 * delta)
	phase = wrapf(phase + TAU * speed / stride_length * delta, 0.0, TAU)
	var swing := sin(phase) * 42.0 * _move
	var sway := sin(Time.get_ticks_msec() * 0.0031)
	return {
		"root": Vector3.ZERO,
		"pos": Vector3(0, -0.1 + absf(cos(phase)) * 0.08 * _move, 0),
		"torso": Vector3(-34.0 - 16.0 * _move, sway * 5.0 + swing * 0.2, sway * 3.0),
		"head": Vector3(30.0 + 10.0 * _move, 0, sway * 8.0),
		"arm_l": Vector3(38.0 - swing * 0.7 + sway * 4.0, 0, -12),
		"elbow_l": Vector3(32, 0, 0),
		"arm_r": Vector3(38.0 + swing * 0.7 - sway * 4.0, 0, 12),
		"elbow_r": Vector3(32, 0, 0),
		"leg_l": Vector3(20.0 + swing, 0, 0),
		"knee_l": Vector3(-34.0 - maxf(0.0, cos(phase)) * 45.0 * _move, 0, 0),
		"leg_r": Vector3(20.0 - swing, 0, 0),
		"knee_r": Vector3(-34.0 - maxf(0.0, -cos(phase)) * 45.0 * _move, 0, 0),
	}
