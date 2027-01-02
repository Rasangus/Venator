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
const GRIP := Vector3(4.2, 1.75, 0.1)
## Alcance do alvo, para dentro da ponte.
const NEAR := -3.0
const FAR := -7.9
## Do pulso ao meio dos dedos, e a altura do pulso com a palma no chão.
const PALM := 1.35
const WRIST := 0.75
## Quanto os dedos se abrem com a palma no chão e se fecham no parapeito, em radianos.
const OPEN := 0.45
const CLOSE := 0.15
## A ponte vista daqui: o centro das duas muretas, meia largura, altura, e as rampas que as ligam ao piso
## e ao lado de fora (sem degrau, para nada saltar).
const PARAPETS := [0.0, -10.4]
const HALF := 0.35
const TOP := 1.17
const INSIDE := 0.3
const OUTSIDE := 0.7
const DEEP := -4.0
## Quanto ela se adianta para cada metro que sobe, com o alvo no outro lado da ponte.
const FORWARD := 0.35
## Grossura do braço, do ombro ao cotovelo e do cotovelo ao pulso, com os farrapos pendurados: [fração, raio].
const UPPER := [[0.25, 0.5], [0.4, 0.45], [0.55, 0.42], [0.7, 0.42], [0.85, 0.45], [0.95, 0.75], [1.0, 0.95]]
const FOREARM := [[0.1, 0.9], [0.2, 0.95], [0.3, 0.85], [0.4, 0.75], [0.5, 0.65], [0.62, 0.6], [0.75, 0.45], [0.88, 0.4], [1.0, 0.35]]
## Pontos da mão a partir do pulso (x para os dedos) e dos dedos a partir do nó.
## Osso que sai do cotovelo, a partir dele.
const SPIKE := Vector3(0, 0, 1.15)
const HAND := [Vector3(0.2, -0.3, 0), Vector3(1.0, -0.25, 0), Vector3(1.2, -0.8, -1.2)]
const FINGERS := [Vector3(0.6, -0.1, -0.8), Vector3(0.6, -0.1, 0.8), Vector3(1.2, -0.5, -0.9), Vector3(1.2, -0.5, 0.9), Vector3(1.35, -0.85, -1.0), Vector3(1.35, -0.85, 0), Vector3(1.35, -0.85, 1.0),
	Vector3(1.5, -1.2, -1.0), Vector3(1.5, -1.2, -0.3), Vector3(1.5, -1.2, 0.3), Vector3(1.5, -1.2, 1.0)]
## Meio do rosto, a partir do osso da cabeça.
const FACE := Vector3(0, 1.1, -0.5)
## Frente do tronco e da cabeça, a partir do osso.
const FRONT := {
	"Spine": [Vector3(0, 0.0, -1.7), Vector3(0, 0.9, -1.8)],
	"Chest": [Vector3(-1.4, 0.2, -1.2), Vector3(1.4, 0.2, -1.2), Vector3(-1.5, 0.9, -1.2), Vector3(1.5, 0.9, -1.2), Vector3(-1.3, -0.7, -1.0), Vector3(1.3, -0.7, -1.0), Vector3(0, -0.8, -1.7), Vector3(-0.8, -0.8, -1.5), Vector3(0.8, -0.8, -1.5), Vector3(0, -0.3, -1.7), Vector3(0, 0.1, -1.7), Vector3(0, 0.5, -1.7), Vector3(0, 0.9, -1.7), Vector3(0, 1.3, -1.6), Vector3(0, 1.8, -1.5), Vector3(-1.4, 1.6, -1.2), Vector3(1.4, 1.6, -1.2), Vector3(0, 2.4, -1.3)],
	"Head": [Vector3(0, 0.4, -1.2), Vector3(0, 1.4, -1.2), Vector3(-0.8, 1.2, -0.8), Vector3(0.8, 1.2, -0.8), Vector3(0, 2.3, -0.8), Vector3(0, 2.5, 0)],
	"Jaw": [Vector3(0, -0.5, -1.4), Vector3(0, -0.7, -0.4)],
}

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
	var at := body.bone_position(_bones[bone])
	if part == "head":
		at += _total(_bones[bone]) * FACE
	return Transform3D(global_basis.orthonormalized(), global_transform * body.transform * at)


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
	var aim := Vector3(target.x, 0, clampf(target.z, FAR, NEAR))
	# O tronco vira só parte do caminho; o braço faz o resto.
	var hips := CharacterModel.FLIP * body.skeleton.get_bone_global_rest(_bones["Hips"]).origin
	_yaw = lerpf(_yaw, 0.55 * clampf(atan2(hips.x - aim.x, hips.z - aim.z), -1.0, 1.0), 1.0 - exp(-5.0 * delta))
	_set_turn("Spine", Basis(Vector3.UP, _yaw) * _turn("Spine"))
	_set_turn("Neck", Basis(Vector3.UP, _yaw * 0.6) * _basis("neck"))
	_set_turn("Jaw", Basis(Vector3.RIGHT, deg_to_rad(-_pose.jaw.x)))
	# Debruçada, ela sobe o bastante para o peito passar por cima da mureta, e se adianta para os braços
	# ainda chegarem ao outro lado.
	var ashore := 1.0 - smoothstep(0.0, 2.0, reach.z)
	_lean_out(_chest_under() * ashore * FORWARD * smoothstep(5.0, 8.5, -target.z) * maxf(reach.x, reach.y))
	var raise := _chest_under() * ashore
	var up := Vector3.UP * (reach.z - raise)
	position.y -= up.y
	for s: String in SIDES:
		var side: String = SIDES[s]
		var sign := 1.0 if s == "r" else -1.0
		var down: Basis = _arm_down[s]
		_set_turn(side + "UpperArm2", _basis("arm2_" + s) * down)
		_set_turn(side + "LowerArm2", down.inverse() * _basis("elbow2_" + s) * down)
		_set_turn(side + "Hand2", Basis.IDENTITY)
		_set_turn(side + "Hand", Basis.IDENTITY)
		_set_turn(side + "MiddleProximal", Basis(Vector3.BACK, OPEN * sign * (reach.x if s == "r" else reach.y)))
		_set_turn(side + "MiddleProximal2", Basis(Vector3.BACK, -CLOSE * sign * (hold.x if s == "r" else hold.y)))
		# Mãos de baixo: por cima do parapeito, com os dedos pendurados para dentro.
		var grip := Vector3(GRIP.x * sign, GRIP.y, GRIP.z) + up
		_reach(side, "2", sign, grip, Vector3(0.12 * sign, -0.45, -1.0), Vector3(0.8 * sign, 1.0, 0.7), hold.x if s == "r" else hold.y)
		# Mãos de cima: palma no piso, com os dedos apontando para longe do ombro.
		var point := aim + Vector3(mark.x * sign, mark.y, mark.z)
		var shoulder := body.bone_position(_bones[side + "UpperArm"])
		var away := (Vector3(point.x - shoulder.x, 0, point.z - shoulder.z)).normalized()
		var wrist := point - away * PALM
		# Perto da mureta o pulso fica em cima dela e a mão desce para o piso.
		wrist.y = maxf(point.y, _floor(wrist.z)) + WRIST
		var slope := clampf((wrist.y - point.y - WRIST) / 1.9, 0.0, 1.0)
		_reach(side, "", sign, wrist + up, away + Vector3(0, -slope, 0), Vector3(0.45 * sign, 1.0, 0.25), reach.x if s == "r" else reach.y)
		for pair: String in ["", "2"]:
			_clear(side, pair, sign, up.y)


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


## Quanto o peito e a cabeça entram na ponte.
func _chest_under() -> float:
	var most := 0.0
	for bone: String in FRONT:
		var at := body.bone_position(_bones[bone])
		var turn := _total(_bones[bone])
		for point: Vector3 in FRONT[bone]:
			most = maxf(most, _limb_under(at + turn * point, 0.15, 0.0))
	return most


## Leva o quadril para a ponte, em metros.
func _lean_out(amount: float) -> void:
	var hips: int = _bones["Hips"]
	var parent := body.skeleton.get_bone_global_pose(body.skeleton.get_bone_parent(hips)).basis
	body.skeleton.set_bone_pose_position(hips, body.skeleton.get_bone_pose_position(hips)
		+ parent.inverse() * (CharacterModel.FLIP * Vector3.FORWARD * amount))


## Altura da ponte nesse ponto, com as muretas em rampa. Do lado de fora ela cai até a água.
func _floor(z: float) -> float:
	var height := 0.0
	for middle: float in PARAPETS:
		height = maxf(height, TOP * clampf((HALF + INSIDE - absf(z - middle)) / INSIDE, 0.0, 1.0))
	if z > HALF:
		height = lerpf(TOP, DEEP, minf(1.0, (z - HALF) / OUTSIDE))
	return height


## Quantos metros o ponto está dentro da ponte; `up` é quanto o corpo desceu.
func _under(at: Vector3, up: float) -> float:
	return maxf(0.0, _floor(at.z) + up - at.y) if at.z < HALF + OUTSIDE else 0.0


## O mesmo para um trecho do braço, que tem largura.
func _limb_under(at: Vector3, radius: float, up: float) -> float:
	var low := at + Vector3.DOWN * radius
	return maxf(_under(low, up), maxf(_under(low + Vector3(0, 0, 0.3), up), _under(low - Vector3(0, 0, 0.3), up)))


## Tira o braço de dentro da ponte: sobe o pulso e, com ele no lugar, o cotovelo. Roda depois de toda pose,
## porque entre um golpe e outro a mão atravessaria o piso ou a mureta.
func _clear(side: String, pair: String, sign: float, up: float) -> void:
	var names: Array[String] = [side + "UpperArm" + pair, side + "LowerArm" + pair, side + "Hand" + pair, side + "MiddleProximal" + pair]
	var at: Array[Vector3] = []
	var now: Array[Basis] = []
	for bone in names:
		at.append(body.bone_position(_bones[bone]))
		now.append(_total(_bones[bone]))
	var size := 1.0 if pair == "" else 0.8
	var shoulder := at[0]
	var elbow := at[1]
	var wrist := at[2]
	var lift := 0.0
	for k in 2:
		var points: Array = [HAND, FINGERS][k]
		for point: Vector3 in points:
			lift = maxf(lift, _limb_under(at[2 + k] + now[2 + k] * (Vector3(point.x * sign, point.y, point.z) * size), 0.0, up))
	# Afundando, a mão sai pelo lado de fora em vez de subir.
	var sinking := smoothstep(2.6, 4.0, up)
	wrist.y += lift * (1.0 - sinking)
	wrist.z += minf(lift * 2.0, maxf(0.0, HALF + 2.6 - wrist.z)) * sinking
	var upper := at[0].distance_to(at[1])
	var lower := at[1].distance_to(at[2])
	for i in 12:
		var push := Vector3.ZERO
		for k in 2:
			for part: Array in [UPPER, FOREARM][k]:
				var spot: Vector3 = shoulder.lerp(elbow, part[0]) if k == 0 else elbow.lerp(wrist, part[0])
				var off := _limb_under(spot, part[1] * size, up) / maxf(part[0] if k == 0 else 1.0 - part[0], 0.4)
				if off > push.y:
					# Junto da mureta, sair para o lado do rio também serve.
					push = Vector3(0, off, off * smoothstep(-1.5, -0.3, spot.z))
		var bent := Basis(Quaternion((at[1] - at[0]).normalized(), (elbow - shoulder).normalized())) * now[0]
		for reach: float in [0.6, 1.0]:
			push.y = maxf(push.y, _limb_under(elbow + bent * SPIKE * reach * size, 0.0, up))
		if i == 0 and push.y <= 0.001 and lift == 0.0:
			return
		if i > 5:
			wrist.y += push.y * 0.5
		elbow += push
		var along := wrist - shoulder
		var length := clampf(along.length(), absf(upper - lower) + 0.1, (upper + lower) * 0.998)
		along = along.normalized()
		wrist = shoulder + along * length
		var out := elbow - shoulder
		out = (out - along * out.dot(along)).normalized()
		var near := (upper * upper - lower * lower + length * length) / (2.0 * length)
		elbow = shoulder + along * near + out * sqrt(maxf(0.0, upper * upper - near * near))
		if push.y <= 0.001:
			break
	# O menor giro que leva cada osso ao lugar novo; a mão continua virada para onde estava.
	var turns: Array[Basis] = [
		Basis(Quaternion((at[1] - at[0]).normalized(), (elbow - shoulder).normalized())) * now[0],
		Basis(Quaternion((at[2] - at[1]).normalized(), (wrist - elbow).normalized())) * now[1], now[2]]
	var above := _total(body.skeleton.get_bone_parent(_bones[names[0]]))
	for i in 3:
		_set_turn(names[i], above.inverse() * turns[i])
		above = turns[i]


## Giro que leva o braço em T (X para fora, Y para cima) a apontar para `along`.
func _frame(along: Vector3, up: Vector3, sign: float) -> Basis:
	var x := along.normalized() * sign
	var z := x.cross(up).normalized()
	return Basis(x, z.cross(x), z)


## Giro do osso em relação à pose em T, nos eixos do personagem.
func _total(bone: int) -> Basis:
	var rest := body.skeleton.get_bone_global_rest(bone).basis.orthonormalized()
	return CharacterModel.FLIP * body.skeleton.get_bone_global_pose(bone).basis.orthonormalized() * rest.inverse() * CharacterModel.FLIP
