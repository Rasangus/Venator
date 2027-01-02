extends "res://scripts/ghoul_model.gd"
## Modelo das variações de ghoul. Os golpes próprios abrem a mandíbula como os do ghoul comum.
## Nos clipes, "spin" gira o corpo.

## Prefixo dos ossos de pano, se a roupa tiver.
@export var coat := ""

var _attacking := false


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle["spin"] = Vector3.ZERO
	return cycle


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	_attacking = clip not in GhoulMoves.CLIPS.values()
	if _attacking:
		relax = 1.5


func stop() -> void:
	super()
	_attacking = false


func advance(delta: float, motion: Vector3) -> void:
	super(delta, motion)
	# Uma volta inteira termina onde começou; fora do clipe não há giro a desfazer.
	if not _clip_has("spin"):
		_pose["spin"] = Vector3.ZERO
	body.rotation.y = deg_to_rad(_pose["spin"].y)


func _secondary(delta: float) -> void:
	super(delta)
	if _attacking:
		_jaw = lerpf(_jaw, 42.0, 1.0 - exp(-16.0 * delta))
		_set_turn("Jaw", Basis(Vector3.RIGHT, deg_to_rad(-_jaw)))
	if coat:
		_swing_coat(coat, delta)
