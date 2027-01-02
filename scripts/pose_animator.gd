class_name PoseAnimator
extends Node3D
## Anima o esqueleto do CharacterModel filho, "Corpo": passos prontos (Gait) e golpes por código.
## Cada pose é {junta: graus}, com braços e pernas retos para baixo em zero; "pos" desloca o corpo
## em metros e "root" o tomba. Um clipe é uma lista de [tempo, suavização, pose].
## Juntas ausentes do clipe seguem a locomoção. Os pés apoiados ficam presos ao chão (FootPlant).

## Um pé acabou de pisar, andando.
signal stepped

const STAKE := preload("res://scenes/props/estaca.tscn")
## Ponto do peito onde a estaca entra, a partir do osso.
const STAKE_AT := Vector3(0.02, 0.08, 0.28)
const BLEND_SPEED := 16.0
## Quanto do giro do tronco cada osso recebe, de baixo para cima.
const TORSO_SHARE := {"Hips": 0.25, "Spine": 0.35, "Chest": 0.4}
## Ossos que tocam o chão e a folga máxima até ele: calcanhar, bola do pé e joelho.
const GROUND := {"Foot": 0.12, "Toes": 0.06, "LowerLeg": 0.08}
const COAT_FOLLOW := 0.8
## Inclinação do tronco para a frente por m/s, em radianos.
const RUN_LEAN := 0.03
const SIDES := {"l": "Left", "r": "Right"}
## Juntas guardadas em graus; as outras são quatérnios.
const VECTORS := ["root", "pos", "jaw", "cape", "spin", "reach", "hold", "mark"]
const LEGS := ["leg_l", "knee_l", "leg_r", "knee_r"]

## Poses que substituem as dos ciclos quando a arma pede outra postura.
var carry := {}
## 0 usa os braços e o tronco do passo pronto; 1 soma só o balanço dele à postura parada do personagem.
var own_posture := 0.0
## Depois do último quadro do clipe, com que rapidez o corpo volta à postura; zero fica parado.
var relax := 0.0
## Postura parada pronta, no lugar do ciclo "idle" do modelo.
var stance: MotionClip

## Ritmo dos clipes. Não muda os passos.
var pace := 1.0

var _pose := {}
var _from := {}
var _clip: Array = []
var _time := 0.0
var _hold := false
var _flash := 0.0
var _bones := {}
var _speed := 0.0
## Inclinação das abas do casaco, com atraso, em radianos.
var _coat := {"FL": 0.0, "FR": 0.0, "BL": 0.0, "BR": 0.0}
## 1 enquanto um clipe toca: pés nivelados e cabeça voltada para a frente.
var _acting := 0.0
var _sword_idle := Vector3(-75, 0, 0)
var _gait := Gait.new()
var _feet: Array[FootPlant] = [FootPlant.new(), FootPlant.new()]
## 1 enquanto o clipe move as pernas.
var _legs_acting := 0.0
## Pernas como ficaram no último quadro, já com os pés presos.
var _solved := {}
var _last_motion := Vector3.ZERO
## Inclinação na direção em que o corpo acelera: x = frente, y = lado, em radianos.
var _lean := Vector2.ZERO
var _sink := 0.0
var _stance_time := 0.0
# Medidas da pose em pé, por lado: quadril, joelho, tornozelo e bola do pé.
var _rest: Array[Dictionary] = []
var _leg := 1.0
# Ossos nos dois últimos passos da física, para desenhar o intermediário.
var _bones_before: Array[Quaternion] = []
var _bones_now: Array[Quaternion] = []
var _hips_before := Vector3.ZERO
var _hips_now := Vector3.ZERO
var _advanced := false
# Do braço em T para o braço caído.
var _arm_down := {"l": Basis(Vector3.BACK, PI / 2), "r": Basis(Vector3.BACK, -PI / 2)}

@onready var body: CharacterModel = $Corpo
## Arma na mão direita, se houver.
@onready var sword: Node3D = get_node_or_null(^"Sword")


func _ready() -> void:
	for i in body.skeleton.get_bone_count():
		_bones[body.skeleton.get_bone_name(i)] = i
	for s: String in SIDES:
		var side: String = SIDES[s]
		var at := {}
		for bone: String in ["UpperLeg", "LowerLeg", "Foot", "Toes"]:
			at[bone] = CharacterModel.FLIP * body.skeleton.get_bone_global_rest(_bones[side + bone]).origin
		_rest.append(at)
	_leg = _rest[0].UpperLeg.distance_to(_rest[0].LowerLeg) + _rest[0].LowerLeg.distance_to(_rest[0].Foot)
	body.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	body.player.play(&"idle")
	body.player.advance(0.0)
	_pose = _read_cycle()
	for joint: String in _pose:
		if joint not in VECTORS:
			_pose[joint] = _quaternion(_pose[joint])
	_apply(0.0, _pose)


func _process(_delta: float) -> void:
	# A física anda a 60 passos por segundo; sem isto os pés tremeriam em monitores mais rápidos.
	if _bones_before.is_empty() or not is_physics_interpolated_and_enabled():
		return
	var x := Engine.get_physics_interpolation_fraction()
	for i in _bones_now.size():
		body.skeleton.set_bone_pose_rotation(i, _bones_before[i].slerp(_bones_now[i], x))
	body.skeleton.set_bone_pose_position(_bones["Hips"], _hips_before.lerp(_hips_now, x))


func _physics_process(_delta: float) -> void:
	# Congelado no impacto: nada a interpolar.
	if not _advanced:
		_bones_before = _bones_now
		_hips_before = _hips_now
	_advanced = false


## O mesmo clipe com esquerda e direita trocadas.
static func mirrored(clip: Array) -> Array:
	var result := []
	for key: Array in clip:
		var pose := {}
		for joint: String in key[2]:
			var other := joint
			if joint == "sword" and key[2].has("sword_l"):
				other = "sword_l"
			elif joint == "sword_l":
				other = "sword"
			elif joint.ends_with("_l"):
				other = joint.trim_suffix("_l") + "_r"
			elif joint.ends_with("_r"):
				other = joint.trim_suffix("_r") + "_l"
			var value: Vector3 = key[2][joint]
			pose[other] = Vector3(value.x, -value.y, -value.z) if joint != "pos" else Vector3(-value.x, value.y, value.z)
		result.append([key[0], key[1], pose])
	return result


## Toca um clipe a partir da pose atual. O último quadro fica parado até stop().
## Com `hold`, as juntas fora do clipe também ficam paradas, em vez de seguir a locomoção.
func play(clip: Array, hold := false) -> void:
	_clip = clip
	_hold = hold
	_time = 0.0
	_from = _pose.duplicate()
	_from.merge(_solved, true)
	relax = 0.0


func stop() -> void:
	_clip = []
	_hold = false


## Avança a animação. `motion` é a velocidade no referencial do corpo (x = direita, z = trás).
func advance(delta: float, motion: Vector3) -> void:
	_time += delta * pace
	_speed = lerpf(_speed, Vector2(motion.x, motion.z).length(), 1.0 - exp(-8.0 * delta))
	var push := ((motion - _last_motion) / maxf(delta, 0.001)).limit_length(20.0) * 0.011
	_last_motion = motion
	_lean = _lean.lerp(Vector2(-push.z, push.x), 1.0 - exp(-9.0 * delta))
	_gait.advance(delta, motion, _leg)
	body.player.advance(delta)

	var idle := _read_cycle()
	for joint: String in idle:
		if joint not in VECTORS:
			idle[joint] = _quaternion(idle[joint])
	if stance:
		_stance_time += delta
		stance.seek(_stance_time / stance.length)
		idle.merge(_arms_and_torso(func(bone: int) -> Quaternion: return stance.turn(bone)), true)
	var target := _locomotion(idle)
	var blend := 1.0 - exp(-BLEND_SPEED * delta)
	var animated := _sample()
	for joint: String in _pose:
		if animated.has(joint):
			_pose[joint] = animated[joint]
			if relax > 0.0 and joint not in VECTORS and joint not in LEGS:
				_pose[joint] = _pose[joint].slerp(target[joint], 1.0 - exp(-relax * maxf(0.0, _time - _clip[-1][0])))
		elif not _hold and joint not in LEGS:
			# Andando, segue o passo de perto; saindo de um clipe, suaviza.
			var follow := lerpf(1.0, blend, minf(1.0, _acting * 3.0))
			if joint in VECTORS:
				_pose[joint] = _pose[joint].lerp(target[joint], follow)
			else:
				_pose[joint] = _pose[joint].slerp(target[joint], follow)
	_acting = move_toward(_acting, 0.0 if _clip.is_empty() else 1.0, delta * (6.0 if _clip.is_empty() else 14.0))
	# As pernas do clipe partem de onde elas estavam, então a entrada é imediata.
	_legs_acting = 1.0 if animated.has("leg_l") or _hold else move_toward(_legs_acting, 0.0, delta * 6.0)
	_apply(delta, idle)


## Crava uma estaca no peito, que segue o corpo.
func add_stake() -> void:
	var chest := BoneAttachment3D.new()
	body.skeleton.add_child(chest)
	chest.bone_name = "Chest"
	var stake: Node3D = STAKE.instantiate()
	chest.add_child(stake)
	# No esqueleto a frente é Z+; a ponta da estaca (Y-) entra no peito.
	var at := Transform3D(Basis(Vector3.RIGHT, PI / 2), body.skeleton.get_bone_global_rest(_bones["Chest"]).origin + STAKE_AT)
	stake.transform = body.skeleton.get_bone_global_rest(_bones["Chest"]).affine_inverse() * at


## Para de animar e deixa o corpo como está.
func rest_for_good() -> void:
	_process(0.0)
	set_process(false)
	set_physics_process(false)


func flash(color: Color, time := 0.07) -> void:
	_flash = time
	body.flash(1.0, color)


func clear_flash(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			body.flash(0.0)


# --- Andar ---

## Tronco, cabeça e braços: parado, no passo ou levando a arma.
func _locomotion(idle: Dictionary) -> Dictionary:
	var target := idle.duplicate()
	var heading := Quaternion(Vector3.UP, _gait.yaw)
	var steps := _arms_and_torso(_gait.turn)
	var own := _arms_and_torso(_gait.swing)
	for joint: String in steps:
		# O tronco se inclina para onde o corpo vai, mesmo de lado.
		if joint == "torso":
			steps.torso = heading * steps.torso * heading.inverse()
			own.torso = heading * own.torso * heading.inverse()
		own[joint] = own[joint] * idle[joint]
		target[joint] = idle[joint].slerp(steps[joint].slerp(own[joint], own_posture), _gait.weight)
	var hurry := heading * Vector3.RIGHT * -minf(_speed, 8.0) * RUN_LEAN * (-0.5 if _gait.is_backward() else 1.0)
	target.torso = Quaternion.from_euler(Vector3(-_lean.x, 0, -_lean.y) + hurry) * target.torso
	for joint: String in carry:
		var held := _quaternion(carry[joint])
		if own.has(joint):
			held = Quaternion.IDENTITY.slerp(own[joint] * idle[joint].inverse(), 0.4 * _gait.weight) * held
		target[joint] = held
	return target


## Giros de MotionClip nas juntas de tronco, cabeça e braços. `turn` devolve o giro de MotionClip.BONES[i].
func _arms_and_torso(turn: Callable) -> Dictionary:
	var result := {"torso": turn.call(0) * turn.call(1) * turn.call(2), "head": turn.call(3) * turn.call(4)}
	for s: String in SIDES:
		var at := MotionClip.BONES.find(SIDES[s] + "UpperArm")
		var down: Quaternion = _arm_down[s].get_rotation_quaternion()
		result["arm_" + s] = turn.call(at) * down.inverse()
		result["elbow_" + s] = down * turn.call(at + 1) * down.inverse()
	return result


## Traduz o ciclo parado do modelo para as mesmas juntas dos clipes, em graus.
func _read_cycle() -> Dictionary:
	var hips := _turn("Hips")
	var cycle := {
		"root": Vector3.ZERO, "pos": Vector3.ZERO, "sword": _sword_idle,
		"torso": _degrees(hips * _turn("Spine") * _turn("Chest")),
		"head": _degrees(_turn("Neck") * _turn("Head")),
	}
	for s: String in SIDES:
		var side: String = SIDES[s]
		var down: Basis = _arm_down[s]
		cycle["arm_" + s] = _degrees(_turn(side + "Shoulder") * _turn(side + "UpperArm") * down.inverse())
		cycle["elbow_" + s] = _degrees(down * _turn(side + "LowerArm") * down.inverse())
		cycle["leg_" + s] = _degrees(hips * _turn(side + "UpperLeg"))
		cycle["knee_" + s] = _degrees(_turn(side + "LowerLeg"))
	return cycle


func _turn(bone: String) -> Basis:
	return body.bone_turn(_bones[bone])


func _degrees(turn: Basis) -> Vector3:
	var angles := turn.orthonormalized().get_euler()
	return Vector3(rad_to_deg(angles.x), rad_to_deg(angles.y), rad_to_deg(angles.z))


# --- Clipes ---

func _sample() -> Dictionary:
	if _clip.is_empty():
		return {}
	var result := {}
	var joints := {}
	for key: Array in _clip:
		for joint: String in key[2]:
			joints[joint] = true
	for joint: String in joints:
		var angles := joint not in VECTORS
		var value: Variant = _from.get(joint, Quaternion.IDENTITY if angles else Vector3.ZERO)
		var last: Variant = null
		var start := 0.0
		for key: Array in _clip:
			if not key[2].has(joint):
				continue
			var goal: Vector3 = key[2][joint]
			if _time < key[0]:
				var x := _ease(key[1], (_time - start) / (key[0] - start))
				if not angles:
					value = value.lerp(goal, x)
				elif last == null:
					value = value.slerp(_quaternion(goal), x)
				else:
					value = _quaternion(last.lerp(goal, x))
				break
			value = _quaternion(goal) if angles else goal
			last = goal
			start = key[0]
		result[joint] = value
	return result


func _ease(kind: String, x: float) -> float:
	match kind:
		"in": return x * x
		"out": return 1.0 - (1.0 - x) * (1.0 - x)
		"io": return smoothstep(0.0, 1.0, x)
	return x


# --- Esqueleto ---

func _apply(delta: float, idle: Dictionary) -> void:
	var torso: Quaternion = _pose.torso
	var bend := torso.get_euler()
	# No passo o quadril tem giro próprio e ajuda a virar as pernas; no golpe leva parte do tronco.
	var hips := Quaternion.IDENTITY.slerp(torso, TORSO_SHARE["Hips"])
	var walking := Quaternion(Vector3.UP, _gait.yaw * 0.5) * _gait.turn(0)
	hips = hips.slerp(walking, _gait.weight * (1.0 - _acting))
	var rest := hips.inverse() * torso
	var spine := Quaternion.IDENTITY.slerp(rest, 0.47)
	_set_turn("Hips", Basis(hips))
	_set_turn("Spine", Basis(spine))
	_set_turn("Chest", Basis(spine.inverse() * rest))

	# Sem pose própria no clipe, a cabeça compensa parte do giro do tronco.
	var head: Quaternion = _pose.head
	if not _clip_has("head"):
		var away := Quaternion.from_euler(Vector3(bend.x * 0.5, bend.y, 0.0))
		head = Quaternion.IDENTITY.slerp(away.inverse(), 0.75 * _acting) * head
	_set_turn("Neck", Basis.IDENTITY)
	_set_turn("Head", Basis(head))

	for s: String in SIDES:
		var side: String = SIDES[s]
		var down: Basis = _arm_down[s]
		_set_turn(side + "UpperArm", _turn(side + "Shoulder").inverse() * _basis("arm_" + s) * down)
		_set_turn(side + "LowerArm", down.inverse() * _basis("elbow_" + s) * down)

	var tilt: Vector3 = _pose["root"]
	var offset: Vector3 = _pose["pos"]
	var standing := 1.0 - smoothstep(12.0, 50.0, maxf(absf(tilt.x), absf(tilt.z)))
	rotation.x = deg_to_rad(tilt.x)
	rotation.z = deg_to_rad(tilt.z)
	position = Basis(Vector3.UP, rotation.y) * Vector3(
		offset.x, lerpf(offset.y, maxf(offset.y, 0.0), standing), offset.z)
	_place_legs(delta, idle, hips, standing)
	_secondary(delta)
	_place_props()
	_remember()


## Junta as pernas da postura parada, do passo e do clipe, prende os pés e dobra os joelhos.
func _place_legs(delta: float, idle: Dictionary, hips: Quaternion, standing: float) -> void:
	var still := _stand(idle, hips, 1.0)
	if stance:
		still.height = stance.hip().y * _leg
		for i in 2:
			still.feet[i] = _rest[i].Foot + stance.foot(i) * _leg
			still.turns[i] = stance.foot_turn(i)
			still.poles[i] = stance.pole(i)
	var clip := _stand(_pose, hips, standing) if _legs_acting > 0.0 else still
	var gait_hip := _gait.hip() * _leg
	gait_hip.y += minf(still.height * 0.7, 0.0)
	var height := lerpf(lerpf(still.height, gait_hip.y, _gait.weight), clip.height, _legs_acting)
	var shift := Vector3(gait_hip.x * _gait.weight * (1.0 - _legs_acting), 0, 0)

	var goals: Array[Vector3] = []
	var poles: Array[Vector3] = []
	var turns: Array[Quaternion] = []
	var moving := _gait.weight > 0.5
	var ground := Transform3D(Basis(Vector3.UP, global_rotation.y), global_position)
	for i in 2:
		var goal: Vector3 = still.feet[i].lerp(_rest[i].Foot + _gait.foot(i) * _leg, _gait.weight).lerp(clip.feet[i], _legs_acting)
		var turn: Quaternion = still.turns[i].slerp(_gait.foot_turn(i), _gait.weight).slerp(clip.turns[i], _legs_acting)
		poles.append(still.poles[i].lerp(_gait.pole(i), _gait.weight).lerp(clip.poles[i], _legs_acting))
		var ball: Vector3 = _rest[i].Toes - _rest[i].Foot
		var foot := _feet[i]
		if standing < 0.99 or scale.x < 0.99 or delta == 0.0:
			foot.reset()
		elif _legs_acting > 0.5:
			var contact: bool = clip.low[i] < 0.025 and _pose["pos"].y < 0.02
			foot.advance(delta, goal + turn * ball, ground, contact, 0.16, 0.13, _feet[1 - i])
		elif moving:
			if _gait.in_contact(i) and not foot.planted:
				stepped.emit()
			foot.advance(delta, goal + turn * ball, ground, _gait.in_contact(i), 0.0, 0.2, _feet[1 - i])
		else:
			foot.advance(delta, goal + turn * ball, ground, true, 0.07, 0.2, _feet[1 - i])
		goals.append(goal + foot.offset)
		turns.append(Quaternion(Vector3.UP, foot.yaw) * turn)

	# O quadril desce se uma perna apoiada não alcança o pé.
	var pivot := CharacterModel.FLIP * body.skeleton.get_bone_global_rest(_bones["Hips"]).origin
	var sink := 0.0
	var sockets: Array[Vector3] = []
	for i in 2:
		sockets.append(pivot + hips * (_rest[i].UpperLeg - pivot) + shift + Vector3.UP * height)
		var flat := Vector2(goals[i].x - sockets[i].x, goals[i].z - sockets[i].z).length()
		var most := sqrt(maxf(0.01, pow(_leg * 0.985, 2) - flat * flat))
		if standing > 0.99:
			sink = maxf(sink, sockets[i].y - goals[i].y - most)
	sink = minf(sink, 0.2)
	_sink = sink if sink > _sink else lerpf(_sink, sink, 1.0 - exp(-14.0 * delta))

	_place_hips(shift + Vector3.UP * (height - _sink))
	for i in 2:
		var s: String = SIDES.keys()[i]
		var side: String = SIDES[s]
		var socket := sockets[i] - Vector3.UP * _sink
		var thigh: Vector3 = _rest[i].LowerLeg - _rest[i].UpperLeg
		var shin: Vector3 = _rest[i].Foot - _rest[i].LowerLeg
		var reach := (goals[i] - socket).limit_length((thigh.length() + shin.length()) * 0.998)
		var along := reach.normalized()
		var far := maxf(reach.length(), absf(thigh.length() - shin.length()) + 0.01)
		var out := (poles[i] - along * poles[i].dot(along)).normalized()
		var near := (pow(thigh.length(), 2) - pow(shin.length(), 2) + far * far) / (2.0 * far)
		var knee := along * near + out * sqrt(maxf(0.0, pow(thigh.length(), 2) - near * near))
		var upper := _aim(knee, out) * _aim(thigh, Vector3.FORWARD).inverse()
		var lower := _aim(along * far - knee, out) * _aim(shin, Vector3.FORWARD).inverse()
		_solved["leg_" + s] = upper.get_rotation_quaternion()
		_solved["knee_" + s] = (upper.inverse() * lower).get_rotation_quaternion()
		_set_turn(side + "UpperLeg", Basis(hips).inverse() * upper)
		_set_turn(side + "LowerLeg", upper.inverse() * lower)
		_set_turn(side + "Foot", lower.inverse() * Basis(turns[i]))
		# Com o calcanhar no ar, os dedos continuam no chão.
		var heel := -asin(clampf((turns[i] * Vector3.FORWARD).y, -1.0, 1.0))
		var clear: float = goals[i].y + (turns[i] * (_rest[i].Toes - _rest[i].Foot)).y - _rest[i].Toes.y
		_set_turn(side + "Toes", Basis(Vector3.RIGHT, clampf(heel, 0.0, 0.9) * (1.0 - smoothstep(0.0, 0.08, clear) * 0.7)))


## Base com Y ao longo do osso e -Z para onde o joelho aponta.
func _aim(along: Vector3, forward: Vector3) -> Basis:
	var y := along.normalized()
	var x := forward.cross(y).normalized()
	return Basis(x, y, x.cross(y))


## Pernas de uma pose de juntas, apoiadas no chão pelo pé ou joelho mais baixo.
## Devolve o deslocamento do quadril e, por lado, o tornozelo, o pé, o joelho e a altura do pé.
func _stand(pose: Dictionary, hips: Quaternion, standing: float) -> Dictionary:
	var pivot := CharacterModel.FLIP * body.skeleton.get_bone_global_rest(_bones["Hips"]).origin
	var result := {"feet": [], "turns": [], "poles": [], "low": []}
	var lowest := INF
	for i in 2:
		var s: String = SIDES.keys()[i]
		var side: String = SIDES[s]
		var leg: Quaternion = pose["leg_" + s]
		var shin: Quaternion = leg * pose["knee_" + s]
		var knee: Vector3 = pivot + hips * (_rest[i].UpperLeg - pivot) + leg * (_rest[i].LowerLeg - _rest[i].UpperLeg)
		var ankle: Vector3 = knee + shin * (_rest[i].Foot - _rest[i].LowerLeg)
		# O pé fica paralelo ao chão, até onde o tornozelo deixa.
		var turn := shin * Quaternion(Vector3.RIGHT, clampf(-shin.get_euler().x, -0.7, 0.9))
		var toes: Vector3 = ankle + turn * (_rest[i].Toes - _rest[i].Foot)
		var low := minf(ankle.y - ground_clearance(side + "Foot"), toes.y - ground_clearance(side + "Toes"))
		lowest = minf(lowest, minf(low, knee.y - ground_clearance(side + "LowerLeg")))
		result.feet.append(ankle)
		result.turns.append(turn)
		result.poles.append(leg * Vector3.FORWARD)
		result.low.append(low)
	var height := -lowest * standing
	for i in 2:
		result.feet[i].y += height
		result.low[i] += height
	result["height"] = height
	return result


## Move o quadril, em metros, a partir da pose em pé.
func _place_hips(shift: Vector3) -> void:
	var hips: int = _bones["Hips"]
	var rest := body.skeleton.get_bone_global_rest(hips)
	var parent := body.skeleton.get_bone_global_rest(body.skeleton.get_bone_parent(hips))
	rest.origin += CharacterModel.FLIP * shift
	body.skeleton.set_bone_pose_position(hips, (parent.affine_inverse() * rest).origin)


func _remember() -> void:
	_bones_before = _bones_now
	_hips_before = _hips_now
	_bones_now = []
	for i in body.skeleton.get_bone_count():
		_bones_now.append(body.skeleton.get_bone_pose_rotation(i))
	_hips_now = body.skeleton.get_bone_pose_position(_bones["Hips"])
	_advanced = true


## Folga entre o osso e o chão quando a parte dele está apoiada.
func ground_clearance(bone: String) -> float:
	var kind := bone.trim_prefix("Left").trim_prefix("Right")
	return minf(GROUND[kind], body.skeleton.get_bone_global_rest(_bones[bone]).origin.y)


## Roupa, mandíbula e o que mais o personagem tiver.
func _secondary(_delta: float) -> void:
	pass


## Abas do casaco: coxa à frente levanta a da frente; coxa atrás, a de trás.
func _swing_coat(prefix: String, delta: float) -> void:
	var blend := 1.0 - exp(-14.0 * delta) if delta > 0.0 else 1.0
	var hips := _turn("Hips")
	var wind := minf(_speed, 10.0) * 0.045
	for s: String in SIDES:
		var side: String = SIDES[s]
		var thigh := (hips * _turn(side + "UpperLeg")).get_euler().x
		# O calcanhar que sobe na corrida também empurra o pano.
		var heel := body.bone_position(_bones[side + "Foot"]) - body.bone_position(_bones[side + "UpperLeg"])
		var behind := minf(thigh, -atan2(heel.z, -heel.y) * 1.15)
		for corner: String in ["F", "B"]:
			var key := corner + s.to_upper()
			if not _bones.has(prefix + key + "1"):
				continue
			var goal := maxf(0.0, thigh) * COAT_FOLLOW if corner == "F" else minf(minf(0.0, thigh) * COAT_FOLLOW, behind) - wind
			# De bruços, a aba de trás assenta sobre as pernas em vez de ficar armada no ar.
			if corner == "B" and rotation.x < -0.9:
				goal = 0.32
			_coat[key] = lerpf(_coat[key], goal, blend)
			# O pano pende na vertical mesmo com o quadril inclinado.
			_set_turn(prefix + key + "1", hips.inverse() * Basis(Vector3.RIGHT, _coat[key]))
			_set_turn(prefix + key + "2", Basis(Vector3.RIGHT, (goal - _coat[key]) * 0.6 - _coat[key] * 0.25))


## Armas e outros objetos presos ao corpo.
func _place_props() -> void:
	if sword == null:
		return
	_hold_weapon(sword, "sword", "r")


## Prende uma arma à mão `side`, com o giro da junta `joint`.
func _hold_weapon(weapon: Node3D, joint: String, side: String) -> void:
	var palm := hand_transform(side)
	var grip := _basis(joint)
	weapon.transform = Transform3D(palm.basis * grip, palm.origin)
	# O pulso acompanha metade do giro da lâmina; o resto é folga da empunhadura.
	var wrist := (grip * Basis(Vector3.RIGHT, PI / 2)).get_rotation_quaternion()
	var down: Basis = _arm_down[side]
	_set_turn(SIDES[side] + "Hand", down.inverse() * Basis(Quaternion.IDENTITY.slerp(wrist, 0.5)) * down)


## Ponto da palma e giro do antebraço, neste nó. `side` é "l" ou "r".
func hand_transform(side: String) -> Transform3D:
	var hand: int = _bones[SIDES[side] + "Hand"]
	var fingers: int = _bones[SIDES[side] + "MiddleProximal"]
	var forearm: int = _bones[SIDES[side] + "LowerArm"]
	var skeleton := body.skeleton
	var turn := (CharacterModel.FLIP * skeleton.get_bone_global_pose(forearm).basis.orthonormalized()
		* skeleton.get_bone_global_rest(forearm).basis.orthonormalized().inverse() * CharacterModel.FLIP)
	return Transform3D(turn * _arm_down[side].inverse(),
		body.bone_position(hand).lerp(body.bone_position(fingers), 0.8))


func _basis(joint: String) -> Basis:
	var value: Variant = _pose[joint]
	return Basis(value if value is Quaternion else _quaternion(value))


static func _quaternion(angles: Vector3) -> Quaternion:
	return Quaternion.from_euler(Vector3(deg_to_rad(angles.x), deg_to_rad(angles.y), deg_to_rad(angles.z)))


func _set_turn(bone: String, turn: Basis) -> void:
	body.turn_bone(_bones[bone], turn)


func _clip_has(joint: String) -> bool:
	return _clip.any(func(key: Array) -> bool: return key[2].has(joint))
