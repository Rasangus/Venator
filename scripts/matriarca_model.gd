extends PoseAnimator
## Matriarca: brota do monte e não anda. Juntas a mais: "arm2_l/r" e "elbow2_l/r" (braços de baixo),
## "neck" e "jaw" (graus de abertura em x).

## Apoiada nas mãos de cima, com as de baixo recolhidas.
const POSTURE := {
	"torso": Vector3(-30, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(26, 0, 0),
	"arm_r": Vector3(42, 0, 38), "elbow_r": Vector3(16, 0, -14),
	"arm2_r": Vector3(34, 0, 34), "elbow2_r": Vector3(92, 0, -20),
}

var _breath := 0.0


func _ready() -> void:
	_breathe(0.0)
	super()


func advance(delta: float, motion: Vector3) -> void:
	_breathe(delta)
	super(delta, motion)


## Respiração pesada e a cabeça que procura pelo som.
func _breathe(delta: float) -> void:
	_breath += delta
	var air := sin(_breath * 1.7)
	var seek := sin(_breath * 0.7) + 0.5 * sin(_breath * 1.9)
	for joint: String in POSTURE:
		var turn: Vector3 = POSTURE[joint]
		match joint:
			"torso": turn += Vector3(2.0 * air, 0, 0)
			"neck": turn += Vector3(0, 9.0 * seek, 0)
			"head": turn += Vector3(-2.0 * air, 7.0 * seek, 5.0 * seek)
			"arm_r": turn += Vector3(-2.0 * air, 0, 0)
			"elbow2_r": turn += Vector3(7.0 * sin(_breath * 2.3), 0, 0)
		carry[joint] = turn
		if joint.ends_with("_r"):
			carry[joint.trim_suffix("_r") + "_l"] = Vector3(turn.x, -turn.y, -turn.z)


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle.merge({"neck": Vector3.ZERO, "jaw": Vector3(8.0 + 5.0 * sin(_breath * 1.7), 0, 0),
		"arm2_l": Vector3.ZERO, "arm2_r": Vector3.ZERO, "elbow2_l": Vector3.ZERO, "elbow2_r": Vector3.ZERO})
	return cycle


func _secondary(_delta: float) -> void:
	_set_turn("Neck", _basis("neck"))
	_set_turn("Jaw", Basis(Vector3.RIGHT, deg_to_rad(-_pose.jaw.x)))
	for s: String in SIDES:
		var side: String = SIDES[s]
		var down: Basis = _arm_down[s]
		_set_turn(side + "UpperArm2", _basis("arm2_" + s) * down)
		_set_turn(side + "LowerArm2", down.inverse() * _basis("elbow2_" + s) * down)
