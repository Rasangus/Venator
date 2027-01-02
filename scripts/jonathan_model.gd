extends PoseAnimator
## Jonathan, o bruxo. Não leva arma: os efeitos saem das mãos, em hand_transform().
## A luta escreve `lift` a cada quadro; acima de meio metro ele flutua em vez de andar.

const FLOAT_FROM := 0.5

## Altura dos pés, em metros.
var lift := 0.0

var _floating := false
## Inclinação para onde voa: x = frente, y = lado, em radianos.
var _bank := Vector2.ZERO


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
