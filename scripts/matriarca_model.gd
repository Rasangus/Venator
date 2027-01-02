extends PoseAnimator
## Matriarca: ergue-se do rio, do lado de fora da ponte. A origem fica na linha do parapeito, na altura do piso,
## e ela não anda nem gira. As mãos de baixo agarram o parapeito; as de cima atacam o ponto `target`.
## Juntas a mais: "arm2_l/r" e "elbow2_l/r" (braços de baixo), "neck" e "jaw" (graus de abertura em x).
## Canais: "reach" = quanto as mãos de cima seguem o alvo (x direita, y esquerda) e quantos metros ela afunda (z);
## "hold" = quanto as de baixo agarram o parapeito (x direita, y esquerda); "mark" = desvio da mão direita
## em relação ao alvo, em metros, espelhado na esquerda.

const POSTURE := {
	"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0),
	"arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30),
	"arm2_r": Vector3(60, 0, 50), "elbow2_r": Vector3(40, 0, 0),
}
## Onde o punho de baixo agarra o parapeito.
const GRIP := Vector3(4.2, 1.75, 0.35)
## Alcance do alvo, para dentro da ponte.
const NEAR := -1.4
const FAR := -9.0
## Do pulso ao meio dos dedos, e a altura do pulso com a palma no chão.
const PALM := 1.35
const WRIST := 0.5

## Ponto do piso que ela encara e golpeia, neste nó.
var target := Vector3(0, 0, -4.5)

var _breath := 0.0
var _yaw := 0.0


func _ready() -> void:
	_breathe(0.0)
	super()


func advance(delta: float, motion: Vector3) -> void:
	_breathe(delta)
	super(delta, motion)


## Pontos no mundo para as áreas de acerto: "r" e "l" (mãos que atacam), "plant_r" e "plant_l" (mãos no parapeito),
## "head" e "mouth".
func hand_transform(part: String) -> Transform3D:
	var bone := "Head"
	match part:
		"r", "l": bone = SIDES[part] + "MiddleProximal"
		"plant_r", "plant_l": bone = SIDES[part.trim_prefix("plant_")] + "MiddleProximal2"
		"mouth": bone = "Jaw"
	return Transform3D(global_basis.orthonormalized(), global_transform * body.transform * body.bone_position(_bones[bone]))


## Respiração pesada, mãos inquietas e a cabeça que procura pelo som.
func _breathe(delta: float) -> void:
	_breath += delta
	var air := sin(_breath * 1.5)
	var seek := sin(_breath * 0.7) + 0.5 * sin(_breath * 1.9)
	for joint: String in POSTURE:
		var turn: Vector3 = POSTURE[joint]
		var other := 0.0
		match joint:
			"torso": turn += Vector3(2.0 * air, 0, 0)
			"neck": turn += Vector3(0, 6.0 * seek, 0)
			"head": turn += Vector3(-2.0 * air, 5.0 * seek, 5.0 * seek)
			"arm_r":
				turn.x += 5.0 * sin(_breath * 1.1)
				other = 5.0 * sin(_breath * 1.1 + 2.0)
			"elbow_r":
				turn.x += 9.0 * sin(_breath * 1.3)
				other = 9.0 * sin(_breath * 1.3 + 2.4)
		carry[joint] = turn
		if joint.ends_with("_r"):
			carry[joint.trim_suffix("_r") + "_l"] = Vector3(POSTURE[joint].x + other, -turn.y, -turn.z)


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle.merge({"neck": Vector3.ZERO, "jaw": Vector3(8.0 + 5.0 * sin(_breath * 1.5), 0, 0),
		"reach": Vector3.ZERO, "hold": Vector3(1, 1, 0), "mark": Vector3.ZERO,
		"arm2_l": Vector3.ZERO, "arm2_r": Vector3.ZERO, "elbow2_l": Vector3.ZERO, "elbow2_r": Vector3.ZERO})
	return cycle


func _secondary(delta: float) -> void:
	var reach: Vector3 = _pose.reach
	var hold: Vector3 = _pose.hold
	var mark: Vector3 = _pose.mark
	position.y -= reach.z
	var aim := Vector3(target.x, 0, clampf(target.z, FAR, NEAR))
	# O tronco vira só parte do caminho; o braço faz o resto.
	var hips := CharacterModel.FLIP * body.skeleton.get_bone_global_rest(_bones["Hips"]).origin
	_yaw = lerpf(_yaw, 0.55 * clampf(atan2(hips.x - aim.x, hips.z - aim.z), -1.0, 1.0), 1.0 - exp(-5.0 * delta))
	_set_turn("Spine", Basis(Vector3.UP, _yaw) * _turn("Spine"))
	_set_turn("Neck", Basis(Vector3.UP, _yaw * 0.6) * _basis("neck"))
	_set_turn("Jaw", Basis(Vector3.RIGHT, deg_to_rad(-_pose.jaw.x)))
	for s: String in SIDES:
		var side: String = SIDES[s]
		var sign := 1.0 if s == "r" else -1.0
		var down: Basis = _arm_down[s]
		_set_turn(side + "UpperArm2", _basis("arm2_" + s) * down)
		_set_turn(side + "LowerArm2", down.inverse() * _basis("elbow2_" + s) * down)
		_set_turn(side + "Hand2", Basis.IDENTITY)
		_set_turn(side + "Hand", Basis.IDENTITY)
		_set_turn(side + "MiddleProximal", Basis.IDENTITY)
		_set_turn(side + "MiddleProximal2", Basis(Vector3.BACK, -0.7 * sign * (hold.x if s == "r" else hold.y)))
		var up := Vector3.UP * reach.z
		# Mãos de baixo: por cima do parapeito, com os dedos pendurados para dentro.
		var grip := Vector3(GRIP.x * sign, GRIP.y, GRIP.z) + up
		_reach(side, "2", sign, grip, Vector3(0.12 * sign, -0.45, -1.0), Vector3(0.8 * sign, 1.0, 0.7), hold.x if s == "r" else hold.y)
		# Mãos de cima: palma no piso, com os dedos apontando para longe do ombro.
		var point := aim + Vector3(mark.x * sign, mark.y, mark.z)
		var shoulder := body.bone_position(_bones[side + "UpperArm"])
		var away := (Vector3(point.x - shoulder.x, 0, point.z - shoulder.z)).normalized()
		_reach(side, "", sign, point - away * PALM + Vector3.UP * WRIST + up, away + Vector3(0, -0.12, 0), Vector3(0.45 * sign, 1.0, 0.25), reach.x if s == "r" else reach.y)


## Leva um braço até o pulso chegar ao ponto, com a mão apontada para `fingers` e o cotovelo para `pole`.
func _reach(side: String, pair: String, sign: float, wrist: Vector3, fingers: Vector3, pole: Vector3, weight: float) -> void:
	if weight <= 0.0:
		return
	var names: Array[String] = [side + "UpperArm" + pair, side + "LowerArm" + pair, side + "Hand" + pair]
	var rest: Array[Vector3] = []
	var now: Array[Basis] = []
	for bone in names:
		rest.append(CharacterModel.FLIP * body.skeleton.get_bone_global_rest(_bones[bone]).origin)
		now.append(_total(_bones[bone]))
	var parent := _total(body.skeleton.get_bone_parent(_bones[names[0]]))
	var shoulder := body.bone_position(_bones[names[0]])
	var upper := rest[0].distance_to(rest[1])
	var lower := rest[1].distance_to(rest[2])
	var far := (wrist - shoulder).limit_length((upper + lower) * 0.995)
	var along := far.normalized()
	var length := maxf(far.length(), absf(upper - lower) + 0.1)
	var out := (pole - along * pole.dot(along)).normalized()
	var near := (upper * upper - lower * lower + length * length) / (2.0 * length)
	var elbow := along * near + out * sqrt(maxf(0.0, upper * upper - near * near))
	var goals: Array[Basis] = [_frame(elbow, out, sign), _frame(along * length - elbow, out, sign), _frame(fingers, Vector3.UP, sign)]
	var above := parent
	for i in 3:
		var turn := Basis(now[i].get_rotation_quaternion().slerp(goals[i].get_rotation_quaternion(), weight))
		_set_turn(names[i], above.inverse() * turn)
		above = turn


## Giro que leva o braço em T (X para fora, Y para cima) a apontar para `along`.
func _frame(along: Vector3, up: Vector3, sign: float) -> Basis:
	var x := along.normalized() * sign
	var z := x.cross(up).normalized()
	return Basis(x, z.cross(x), z)


## Giro do osso em relação à pose em T, nos eixos do personagem.
func _total(bone: int) -> Basis:
	var rest := body.skeleton.get_bone_global_rest(bone).basis.orthonormalized()
	return CharacterModel.FLIP * body.skeleton.get_bone_global_pose(bone).basis.orthonormalized() * rest.inverse() * CharacterModel.FLIP
