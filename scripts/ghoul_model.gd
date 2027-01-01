extends PoseAnimator
## Ghoul: a mandíbula abre nos ataques e na dor.

const ROARS := ["swipe", "double", "leap", "parried", "down", "staked", "staked_kneeling", "rise"]

var _jaw := 12.0


func _ready() -> void:
	own_posture = 1.0
	super()


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	relax = 1.5 if GhoulMoves.ATTACKS.keys().any(func(attack: String) -> bool: return clip == GhoulMoves.CLIPS[attack]) else 0.0


func _secondary(delta: float) -> void:
	var goal := 12.0 + 4.0 * sin(Time.get_ticks_msec() * 0.004)
	if ROARS.any(func(clip: String) -> bool: return _clip == GhoulMoves.CLIPS[clip]):
		goal = 42.0
	_jaw = lerpf(_jaw, goal, 1.0 - exp(-12.0 * delta))
	_set_turn("Jaw", Basis(Vector3.RIGHT, deg_to_rad(-_jaw)))
