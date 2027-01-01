extends PoseAnimator
## Ghoul: mandíbula que abre nos ataques e olhos que acendem no golpe que não se apara.

const ROARS := ["swipe", "double", "leap", "parried", "down", "staked", "rise"]

var _jaw := 12.0

@onready var eyes: Node3D = $Olhos


func _secondary(delta: float) -> void:
	var goal := 12.0 + 4.0 * sin(Time.get_ticks_msec() * 0.004)
	for clip: String in ROARS:
		if _clip == GhoulMoves.CLIPS[clip]:
			goal = 42.0
	_jaw = lerpf(_jaw, goal, 1.0 - exp(-12.0 * delta))
	_set_turn("Jaw", Basis(Vector3.RIGHT, deg_to_rad(-_jaw)))


func _place_props() -> void:
	var head: int = _bones["Head"]
	var skeleton := body.skeleton
	var turn := (CharacterModel.FLIP * skeleton.get_bone_global_pose(head).basis.orthonormalized()
		* skeleton.get_bone_global_rest(head).basis.orthonormalized().inverse() * CharacterModel.FLIP)
	eyes.transform = Transform3D(turn, body.bone_position(head))
