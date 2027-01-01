extends PoseAnimator
## Guarda de Matteo, casaco, sabre e estaca.

const COAT := {"Left": "L", "Right": "R"}

## Empunhadura do sabre em relação à mão, como está na cena do modelo.
var _grip := Transform3D.IDENTITY

@onready var sabre: Node3D = body.find_child("Sabre", true, false)
@onready var stake: Node3D = $Corpo/Estaca


func _ready() -> void:
	super()
	# Fora do BoneAttachment3D, o sabre é posto aqui no mesmo quadro que a mão.
	_grip = sabre.transform
	sabre.reparent(body, false)


func advance(delta: float, motion: Vector3) -> void:
	super(delta, motion)
	var hand := _bone_at("RightHand")
	var forearm := Basis(_torso_turn() * _turn("arm_r") * _turn("elbow_r"))
	var carried := hand * _grip
	var swung := Basis(forearm * _turn("sword") * Basis(Vector3.UP, PI))
	sabre.transform = Transform3D(
		Basis(carried.basis.get_rotation_quaternion().slerp(swung.get_rotation_quaternion(), _weight)), carried.origin)
	if stake.visible:
		var left := _torso_turn() * _turn("arm_l") * _turn("elbow_l")
		stake.transform = Transform3D(left, _bone_at("LeftHand").origin + left * Vector3(0, -0.2, 0))


func _torso_turn() -> Basis:
	return _turn("torso")


func _guard() -> Dictionary:
	return {
		"torso": Vector3(-4, 0, 0),
		"arm_l": Vector3(8, 0, -10), "elbow_l": Vector3(20, 0, 0),
		"arm_r": Vector3(14, 0, 12), "elbow_r": Vector3(26, 0, 0),
		"sword": Vector3(-68, 0, 0),
		"leg_l": Vector3(6, 0, -3), "knee_l": Vector3(-10, 0, 0),
		"leg_r": Vector3(-6, 0, 3), "knee_r": Vector3(-8, 0, 0),
	}


func _apply() -> void:
	super()
	if _weight <= 0.0:
		return
	# As abas do casaco acompanham a coxa do seu lado.
	for side: String in COAT:
		var leg: float = _pose["leg_l" if side == "Left" else "leg_r"].x
		_bend("CoatF%s1" % COAT[side], Basis(Vector3.RIGHT, deg_to_rad(maxf(leg, 0.0) * 0.85)))
		_bend("CoatB%s1" % COAT[side], Basis(Vector3.RIGHT, deg_to_rad(minf(leg, 0.0) * 0.85 - 6.0)))
