class_name PoseAnimator
extends Node3D
## Golpes animados por código sobre o esqueleto do CharacterModel filho, "Corpo".
## Cada pose é {junta: graus}, com braços e pernas retos para baixo em zero; "pos" desloca o corpo
## em metros e "root" o tomba. Um clipe é uma lista de [tempo, suavização, pose].
## Juntas ausentes do clipe seguem os ciclos do modelo (parado, andar e correr).

const BLEND_SPEED := 16.0
## Quanto do giro do tronco cada osso recebe, de baixo para cima.
const TORSO_SHARE := {"Hips": 0.25, "Spine": 0.35, "Chest": 0.4}
## Ossos que tocam o chão e a sua folga até ele: calcanhar, bola do pé e joelho.
const GROUND := {"Foot": 0.1, "Toes": 0.03, "LowerLeg": 0.08}
const SIDES := {"l": "Left", "r": "Right"}

var _pose := {}
var _from := {}
var _clip: Array = []
var _time := 0.0
var _hold := false
var _flash := 0.0
var _meshes: Array[GeometryInstance3D] = []
var _bones := {}
## 1 enquanto um clipe toca: pés nivelados e cabeça voltada para a frente.
var _acting := 0.0
var _stride := 0.0
var _sword_idle := Vector3(-75, 0, 0)
# Do braço em T para o braço caído.
var _arm_down := {"l": Basis(Vector3.BACK, PI / 2), "r": Basis(Vector3.BACK, -PI / 2)}

@onready var body: CharacterModel = $Corpo
@onready var _hips_rest := body.skeleton.get_bone_rest(body.skeleton.find_bone("Hips")).origin


func _ready() -> void:
	for i in body.skeleton.get_bone_count():
		_bones[body.skeleton.get_bone_name(i)] = i
	body.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	body.player.play(&"idle")
	body.player.advance(0.0)
	_pose = _read_cycle()
	for node in find_children("*", "GeometryInstance3D", true, false):
		_meshes.append(node)
	_apply(0.0)


## Toca um clipe a partir da pose atual. O último quadro fica parado até stop().
## Com `hold`, as juntas fora do clipe também ficam paradas, em vez de seguir a locomoção.
func play(clip: Array, hold := false) -> void:
	_clip = clip
	_hold = hold
	_time = 0.0
	_from = _pose.duplicate()


func stop() -> void:
	_clip = []
	_hold = false


## Avança a animação. `motion` é a velocidade no referencial do corpo (x = direita, z = trás).
func advance(delta: float, motion: Vector3) -> void:
	_time += delta
	_walk(delta, motion)
	var target := _read_cycle()
	var blend := 1.0 - exp(-BLEND_SPEED * delta)
	var animated := _sample()
	for joint: String in _pose:
		if animated.has(joint):
			_pose[joint] = animated[joint]
		elif not _hold:
			# Andando, segue o ciclo de perto; saindo de um clipe, suaviza.
			_pose[joint] = _pose[joint].lerp(target[joint], lerpf(1.0, blend, minf(1.0, _acting * 3.0)))
	_acting = move_toward(_acting, 0.0 if _clip.is_empty() else 1.0, delta * (6.0 if _clip.is_empty() else 14.0))
	_apply(delta)


func flash(material: Material, time := 0.07) -> void:
	_flash = time
	_set_overlay(material)


func clear_flash(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			_set_overlay(null)


func _set_overlay(material: Material) -> void:
	for mesh in _meshes:
		if is_instance_valid(mesh):
			mesh.material_overlay = material


# --- Andar ---

## De lado, as pernas viram para onde o corpo vai; para trás, o passo corre ao contrário.
func _walk(delta: float, motion: Vector3) -> void:
	var flat := Vector2(motion.x, motion.z)
	var speed := flat.length()
	var yaw := 0.0
	if speed > 0.3:
		yaw = atan2(-flat.x, -flat.y)
		if absf(yaw) > deg_to_rad(100.0):
			yaw = wrapf(yaw + PI, -PI, PI)
			speed = -speed
	_stride = lerp_angle(_stride, clampf(yaw, -1.3, 1.3), 1.0 - exp(-10.0 * delta))
	body.locomotion(speed)
	body.player.advance(delta)


## Traduz o ciclo do modelo para as mesmas juntas dos clipes.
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
		var value: Vector3 = _from.get(joint, Vector3.ZERO)
		var start := 0.0
		for key: Array in _clip:
			if not key[2].has(joint):
				continue
			var goal: Vector3 = key[2][joint]
			if _time < key[0]:
				value = value.lerp(goal, _ease(key[1], (_time - start) / (key[0] - start)))
				break
			value = goal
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

func _apply(delta: float) -> void:
	var torso := _basis("torso")
	var bend := torso.get_rotation_quaternion()
	for bone: String in TORSO_SHARE:
		_set_turn(bone, Basis(Quaternion.IDENTITY.slerp(bend, TORSO_SHARE[bone])))
	var hips_inverse := Basis(Quaternion.IDENTITY.slerp(bend, TORSO_SHARE["Hips"])).inverse()

	# Sem pose própria no clipe, a cabeça compensa parte do giro do tronco.
	var head := _basis("head")
	if not _clip_has("head"):
		var away := Quaternion.from_euler(Vector3(bend.get_euler().x * 0.5, bend.get_euler().y, 0.0))
		head = Basis(Quaternion.IDENTITY.slerp(away.inverse(), 0.75 * _acting)) * head
	_set_turn("Neck", Basis.IDENTITY)
	_set_turn("Head", head)

	var stride := Basis(Vector3.UP, _stride * (1.0 - _acting))
	for s: String in SIDES:
		var side: String = SIDES[s]
		var down: Basis = _arm_down[s]
		_set_turn(side + "UpperArm", _turn(side + "Shoulder").inverse() * _basis("arm_" + s) * down)
		_set_turn(side + "LowerArm", down.inverse() * _basis("elbow_" + s) * down)
		var leg := _basis("leg_" + s)
		var knee := _basis("knee_" + s)
		_set_turn(side + "UpperLeg", hips_inverse * stride * leg)
		_set_turn(side + "LowerLeg", knee)
		# Nos clipes o pé fica paralelo ao chão, até onde o tornozelo deixa.
		var pitch := (leg * knee).get_euler().x
		var level := Basis(Vector3.RIGHT, clampf(-pitch, -0.7, 0.9))
		var foot := _turn(side + "Foot").get_rotation_quaternion()
		_set_turn(side + "Foot", Basis(foot.slerp(level.get_rotation_quaternion(), _acting)))

	_place_body()
	_secondary(delta)
	_place_props()


## Apoia o pé ou joelho mais baixo no chão. Acima disso só com "pos" positivo, e tombado vale o "pos".
func _place_body() -> void:
	var tilt: Vector3 = _pose["root"]
	var offset: Vector3 = _pose["pos"]
	var standing := 1.0 - smoothstep(12.0, 50.0, maxf(absf(tilt.x), absf(tilt.z)))
	rotation.x = deg_to_rad(tilt.x)
	rotation.z = deg_to_rad(tilt.z)
	position = Basis(Vector3.UP, rotation.y) * Vector3(
		offset.x, lerpf(offset.y, maxf(offset.y, 0.0), standing), offset.z)

	var hips: int = _bones["Hips"]
	body.skeleton.set_bone_pose_position(hips, _hips_rest)
	var lowest := INF
	for s: String in SIDES:
		for bone: String in GROUND:
			lowest = minf(lowest, body.bone_position(_bones[SIDES[s] + bone]).y - GROUND[bone])
	var rest := body.skeleton.get_bone_global_rest(hips)
	var parent := body.skeleton.get_bone_global_rest(body.skeleton.get_bone_parent(hips))
	rest.origin.y -= lowest * standing
	body.skeleton.set_bone_pose_position(hips, (parent.affine_inverse() * rest).origin)


## Roupa, mandíbula e o que mais o personagem tiver.
func _secondary(_delta: float) -> void:
	pass


## Armas e outros objetos presos ao corpo.
func _place_props() -> void:
	pass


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
	var angles: Vector3 = _pose[joint]
	return Basis.from_euler(Vector3(deg_to_rad(angles.x), deg_to_rad(angles.y), deg_to_rad(angles.z)))


func _set_turn(bone: String, turn: Basis) -> void:
	body.turn_bone(_bones[bone], turn)


func _clip_has(joint: String) -> bool:
	return _clip.any(func(key: Array) -> bool: return key[2].has(joint))
