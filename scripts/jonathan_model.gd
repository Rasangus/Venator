extends PoseAnimator
## Jonathan, o bruxo. Não leva arma: os efeitos saem das mãos, em hand_transform().
## A luta escreve `lift` a cada quadro; acima de meio metro ele flutua em vez de andar.

const FLOAT_FROM := 0.5
const EYES := Color("b266ff")
## Olho direito, a partir da origem do modelo na pose em T.
const EYE_AT := Vector3(0.045, 1.777, -0.137)

## Altura dos pés, em metros.
var lift := 0.0

var _floating := false
## Inclinação para onde voa: x = frente, y = lado, em radianos.
var _bank := Vector2.ZERO


func _ready() -> void:
	super()
	_light_eyes()


## Olhos roxos com luz própria, um pouco maiores que os do rosto para não sumirem na imagem reduzida.
func _light_eyes() -> void:
	var head := BoneAttachment3D.new()
	body.skeleton.add_child(head)
	head.bone_name = "Head"
	var to_head := body.skeleton.get_bone_global_rest(_bones["Head"]).affine_inverse()
	var shape := BoxMesh.new()
	shape.size = Vector3(0.056, 0.042, 0.03)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = EYES
	shape.material = paint
	for side: float in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		eye.mesh = shape
		eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.add_child(eye)
		eye.transform = to_head * Transform3D(Basis(Vector3.BACK, 0.18 * side), CharacterModel.FLIP * (EYE_AT * Vector3(side, 1, 1)))
	var glow := OmniLight3D.new()
	glow.light_color = EYES
	glow.light_energy = 0.45
	glow.omni_range = 0.55
	head.add_child(glow)
	glow.transform = to_head * Transform3D(Basis.IDENTITY, CharacterModel.FLIP * (EYE_AT * Vector3(0, 1, 1) + Vector3(0, 0, -0.2)))


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	_floating = false


func advance(delta: float, motion: Vector3) -> void:
	var flying := lift > FLOAT_FROM
	var hover: Array = JonathanMoves.CLIPS["hover"]
	if flying and _clip.is_empty():
		play(hover)
		_floating = true
	elif not flying and _floating:
		stop()
		_floating = false
	if _clip == hover and _time + delta > hover[-1][0]:
		_time -= hover[-1][0]
	super(delta, motion)
	var air := smoothstep(0.0, FLOAT_FROM, lift)
	_bank = _bank.lerp(Vector2(-motion.z, motion.x).limit_length(8.0) * 0.035 * air, 1.0 - exp(-5.0 * delta))
	rotation.x -= _bank.x
	rotation.z -= _bank.y
	position.y += lift


## Palma da mão "r" ou "l", no mundo, virada para a frente do corpo.
func hand_transform(hand: String) -> Transform3D:
	var bone: int = _bones[SIDES[hand] + "MiddleProximal"]
	return Transform3D(global_basis.orthonormalized(), body.skeleton.global_transform * body.skeleton.get_bone_global_pose(bone).origin)


func _read_cycle() -> Dictionary:
	var cycle := super()
	# Fora do chão, os pés não podem se prender a ele.
	if lift > 0.05:
		cycle.pos = Vector3(0, 0.05, 0)
	return cycle


func _secondary(_delta: float) -> void:
	# No ar, as pontas dos pés caem.
	var hang := Basis(Vector3.RIGHT, -0.6 * smoothstep(0.0, FLOAT_FROM, lift))
	for side: String in SIDES.values():
		_set_turn(side + "Foot", _turn(side + "Foot") * hang)
