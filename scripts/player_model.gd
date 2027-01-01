extends PoseAnimator
## Matteo: arma na mão direita, estaca, frasco ou arma de fogo na esquerda, e o sobretudo que segue as pernas.

const COAT_FOLLOW := 0.8

## Inclinação do sobretudo, com atraso: frente e trás de cada lado, em radianos.
var _coat := {"FL": 0.0, "FR": 0.0, "BL": 0.0, "BR": 0.0}
var _speed := 0.0

@onready var sword: Node3D = $Sword
@onready var stake: Node3D = $Estaca
@onready var flask: Node3D = $Frasco
@onready var gun: Node3D = $Gun


func _ready() -> void:
	# O sabre do modelo pronto dá lugar ao do combate, que cada golpe gira.
	body.find_child("MaoDireita").hide()
	super()


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	flask.visible = clip == PlayerMoves.CLIPS["heal"]


func stop() -> void:
	super()
	flask.visible = false


func advance(delta: float, motion: Vector3) -> void:
	_speed = lerpf(_speed, Vector2(motion.x, motion.z).length(), 1.0 - exp(-8.0 * delta))
	super(delta, motion)


func _secondary(delta: float) -> void:
	var blend := 1.0 - exp(-14.0 * delta) if delta > 0.0 else 1.0
	var hips := _turn("Hips").inverse()
	for s: String in SIDES:
		# Coxa à frente levanta a aba da frente; coxa atrás, a de trás.
		var thigh := (_turn("Hips") * _turn(SIDES[s] + "UpperLeg")).get_euler().x
		var wind := minf(_speed, 10.0) * 0.045
		for corner: String in ["F", "B"]:
			var key := corner + s.to_upper()
			var goal := maxf(0.0, thigh) * COAT_FOLLOW if corner == "F" else minf(0.0, thigh) * COAT_FOLLOW - wind
			_coat[key] = lerpf(_coat[key], goal, blend)
			# O pano pende na vertical mesmo com o quadril inclinado.
			_set_turn("Coat%s1" % key, hips * Basis(Vector3.RIGHT, _coat[key]))
			_set_turn("Coat%s2" % key, Basis(Vector3.RIGHT, (goal - _coat[key]) * 0.6 - _coat[key] * 0.25))


func _place_props() -> void:
	var right := hand_transform("r")
	var grip := _basis("sword")
	sword.transform = Transform3D(right.basis * grip, right.origin)
	# O pulso acompanha metade do giro da lâmina; o resto é folga da empunhadura.
	var wrist := (grip * Basis(Vector3.RIGHT, PI / 2)).get_rotation_quaternion()
	var down: Basis = _arm_down["r"]
	_set_turn("RightHand", down.inverse() * Basis(Quaternion.IDENTITY.slerp(wrist, 0.5)) * down)
	var left := hand_transform("l")
	stake.transform = Transform3D(left.basis, left.origin)
	flask.transform = stake.transform
	# O cano (Y+) segue o antebraço, que aponta para Y-.
	gun.transform = Transform3D(left.basis * Basis(Vector3.BACK, PI), left.origin)
