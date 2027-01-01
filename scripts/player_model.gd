extends PoseAnimator
## Andar e guarda de Matteo.

@export var stride_length := 2.6

var _move := 0.0

@onready var cape: Node3D = $Torso/Cape
@onready var stake: Node3D = $Torso/ArmL/Elbow/Estaca


func _locomotion(delta: float, motion: Vector3) -> Dictionary:
	var speed := Vector2(motion.x, motion.z).length()
	_move = move_toward(_move, clampf(speed / 4.2, 0.0, 1.5), 6.0 * delta)
	# De costas, o passo corre ao contrário.
	var direction := -1.0 if motion.z > 0.5 else 1.0
	phase = wrapf(phase + direction * TAU * speed / stride_length * delta, 0.0, TAU)
	var swing := sin(phase) * 37.0 * _move
	var breath := sin(Time.get_ticks_msec() * 0.002)
	cape.rotation.x = -0.12 - 0.5 * _move - sin(phase * 2.0) * 0.06 * _move
	return {
		"root": Vector3.ZERO,
		"pos": Vector3(0, absf(cos(phase)) * 0.05 * _move + breath * 0.008, 0),
		"torso": Vector3(-8.0 * _move, 0, 0),
		"arm_l": Vector3(-swing * 0.8, 0, -7),
		"elbow_l": Vector3(12.0 + 14.0 * _move, 0, 0),
		"arm_r": Vector3(swing * 0.5 + 8.0, 0, 9),
		"elbow_r": Vector3(18.0 + 10.0 * _move, 0, 0),
		"sword": Vector3(-68, 0, 0),
		"leg_l": Vector3(swing, 0, 0),
		"knee_l": Vector3(-maxf(0.0, cos(phase)) * 63.0 * _move, 0, 0),
		"leg_r": Vector3(-swing, 0, 0),
		"knee_r": Vector3(-maxf(0.0, -cos(phase)) * 63.0 * _move, 0, 0),
	}
