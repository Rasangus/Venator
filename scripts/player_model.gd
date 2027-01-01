extends PoseAnimator
## Matteo: arma na mão direita, estaca, frasco ou arma de fogo na esquerda, e o sobretudo que segue as pernas.

const _ATTACKS := ["light1", "light2", "light3", "heavy", "axe1", "axe2", "axe_heavy", "clay1", "clay2", "clay_heavy"]

@onready var stake: Node3D = $Estaca
@onready var flask: Node3D = $Frasco
@onready var gun: Node3D = $Gun
@onready var fire_pot: Node3D = $FogoGrego
@onready var cross: Node3D = $Cruz


func _ready() -> void:
	# O sabre do modelo pronto dá lugar ao do combate, que cada golpe gira.
	body.find_child("MaoDireita").hide()
	stance = preload("res://art/animations/guarda.tres")
	super()


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	# Passado o corte, a arma volta aos poucos à guarda em vez de travar no ar.
	relax = 2.5 if _ATTACKS.any(func(attack: String) -> bool: return clip == PlayerMoves.CLIPS.get(attack)) else 0.0
	flask.visible = clip == PlayerMoves.CLIPS["heal"]
	fire_pot.visible = clip == PlayerMoves.CLIPS["throw"]
	cross.visible = clip == PlayerMoves.CLIPS["cross"]


func stop() -> void:
	super()
	flask.visible = false
	fire_pot.visible = false
	cross.visible = false


func _secondary(delta: float) -> void:
	_swing_coat("Coat", delta)


func _place_props() -> void:
	super()
	var left := hand_transform("l")
	stake.transform = Transform3D(left.basis, left.origin)
	flask.transform = stake.transform
	fire_pot.transform = stake.transform
	# Em pé quando o braço aponta para a frente.
	cross.transform = Transform3D(left.basis * Basis(Vector3.RIGHT, -PI / 2), left.origin)
	# O cano (Y+) segue o antebraço, que aponta para Y-.
	gun.transform = Transform3D(left.basis * Basis(Vector3.BACK, PI), left.origin)
