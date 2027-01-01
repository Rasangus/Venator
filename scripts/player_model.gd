extends PoseAnimator
## Matteo: arma na mão direita, estaca, frasco ou arma de fogo na esquerda, e o sobretudo que segue as pernas.

@onready var stake: Node3D = $Estaca
@onready var flask: Node3D = $Frasco
@onready var gun: Node3D = $Gun


func _ready() -> void:
	# O sabre do modelo pronto dá lugar ao do combate, que cada golpe gira.
	body.find_child("MaoDireita").hide()
	super()


## 0 = sem sobretudo, 1 = sobretudo, 2 = sobretudo reforçado.
func set_armor(level: int) -> void:
	body.set_armor(level)


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	flask.visible = clip == PlayerMoves.CLIPS["heal"]


func stop() -> void:
	super()
	flask.visible = false


func _secondary(delta: float) -> void:
	_swing_coat("Coat", delta)


func _place_props() -> void:
	super()
	var left := hand_transform("l")
	stake.transform = Transform3D(left.basis, left.origin)
	flask.transform = stake.transform
	# O cano (Y+) segue o antebraço, que aponta para Y-.
	gun.transform = Transform3D(left.basis * Basis(Vector3.BACK, PI), left.origin)
