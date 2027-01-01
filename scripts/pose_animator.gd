class_name PoseAnimator
extends Node3D
## Golpes animados por código sobre o esqueleto de um CharacterModel; andar e parar vêm do modelo.
## Cada pose é {junta: graus}, com zero = braços e pernas para baixo; "pos" desloca o corpo em metros.
## Um clipe é uma lista de [tempo, suavização, pose]; juntas ausentes seguem a guarda.

const JOINTS: Array[String] = ["root", "pos", "torso", "head", "arm_l", "elbow_l", "arm_r", "elbow_r",
	"sword", "leg_l", "knee_l", "leg_r", "knee_r"]
## Segundos para entrar em um clipe e para voltar aos ciclos do modelo.
const CLIP_IN := 0.06
const CLIP_OUT := 0.16
const BLEND_SPEED := 16.0

var _pose := {}
var _from := {}
var _clip: Array = []
var _time := 0.0
var _hold := false
var _weight := 0.0
var _flash := 0.0
## Rotação de cada osso no ciclo do modelo, antes de misturar o golpe.
var _cycle: Array[Quaternion] = []

@onready var body: CharacterModel = $Corpo


func _ready() -> void:
	for joint in JOINTS:
		_pose[joint] = Vector3.ZERO
	# Avança junto com a física, para congelar no impacto.
	body.player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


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
	var guard := _guard()
	var blend := 1.0 - exp(-BLEND_SPEED * delta)
	var animated := _sample()
	for joint in JOINTS:
		if animated.has(joint):
			_pose[joint] = animated[joint]
		elif not _hold:
			_pose[joint] = _pose[joint].lerp(guard.get(joint, Vector3.ZERO), blend)
	if _clip.is_empty():
		_weight = move_toward(_weight, 0.0, delta / CLIP_OUT)
	else:
		_weight = move_toward(_weight, 1.0, delta / CLIP_IN)
	_locomotion(motion)
	body.player.advance(delta)
	_apply()


func flash(color: Color, time := 0.07) -> void:
	_flash = time
	body.flash(1.0, color)


func clear_flash(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			body.flash(0.0)


func _locomotion(motion: Vector3) -> void:
	var speed := Vector2(motion.x, motion.z).length()
	body.locomotion(speed)
	# De costas, o passo corre ao contrário.
	if motion.z > 0.5 and absf(motion.z) > absf(motion.x):
		body.player.speed_scale = -1.0
	else:
		body.player.speed_scale = 1.0


## Pose de guarda, de onde os golpes partem; cada personagem define a sua.
func _guard() -> Dictionary:
	return {}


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


func _apply() -> void:
	var tilt: Vector3 = _pose["root"] * _weight
	rotation.x = deg_to_rad(tilt.x)
	rotation.z = deg_to_rad(tilt.z)
	position = Basis(Vector3.UP, rotation.y) * _pose["pos"] * _weight
	if _weight <= 0.0:
		return

	var skeleton := body.skeleton
	_cycle.resize(skeleton.get_bone_count())
	for i in _cycle.size():
		_cycle[i] = skeleton.get_bone_pose_rotation(i)
	var hips := skeleton.find_bone("Hips")
	skeleton.set_bone_pose_position(hips,
		skeleton.get_bone_pose_position(hips).lerp(skeleton.get_bone_rest(hips).origin, _weight))

	var half := Quaternion.IDENTITY.slerp(_turn("torso").get_rotation_quaternion(), 0.5)
	_bend("Hips", Basis.IDENTITY)
	_bend("Spine", Basis(half))
	_bend("Chest", Basis(half))
	_bend("Neck", Basis.IDENTITY)
	_bend("Head", _turn("head"))
	# O modelo está em pose T: `down` leva o braço até o lado do corpo.
	for side: Array in [["Left", "_l", PI / 2], ["Right", "_r", -PI / 2]]:
		var down := Basis(Vector3.BACK, side[2])
		_bend(side[0] + "Shoulder", Basis.IDENTITY)
		_bend(side[0] + "UpperArm", _turn("arm" + side[1]) * down)
		_bend(side[0] + "LowerArm", down.inverse() * _turn("elbow" + side[1]) * down)
		_bend(side[0] + "Hand", Basis.IDENTITY)
		_bend(side[0] + "UpperLeg", _turn("leg" + side[1]))
		_bend(side[0] + "LowerLeg", _turn("knee" + side[1]))
		_bend(side[0] + "Foot", Basis.IDENTITY)


func _turn(joint: String) -> Basis:
	return Basis.from_euler(_pose[joint] * (PI / 180.0))


## Gira um osso como body.pose_bone, misturado ao ciclo pelo peso do golpe.
func _bend(bone: String, turn: Basis) -> void:
	var skeleton := body.skeleton
	var i := skeleton.find_bone(bone)
	body.pose_bone(bone, turn.get_euler())
	if _weight < 1.0:
		skeleton.set_bone_pose_rotation(i, _cycle[i].slerp(skeleton.get_bone_pose_rotation(i), _weight))


## Lugar de um osso, no espaço do modelo.
func _bone_at(bone: String) -> Transform3D:
	var skeleton := body.skeleton
	return body.global_transform.affine_inverse() * skeleton.global_transform \
		* skeleton.get_bone_global_pose(skeleton.find_bone(bone))
