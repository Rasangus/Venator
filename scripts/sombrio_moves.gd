class_name SombrioMoves
## Golpes do ghoul sombrio. Mesmo formato de GhoulMoves.

const ATTACKS := {
	"rend": {
		"hits": [[0.5, 0.6], [0.84, 0.95]], "track": [[0.0, 0.4], [0.6, 0.72]], "moves": [[0.42, 0.56, 6.5], [0.74, 0.9, 6.5]], "total": 1.6,
		"damage": 15.0, "reach": 2.2, "arc": 120.0, "push": 4.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Abre os braços e engole quem está à frente.
	"engulf": {
		"hits": [[0.86, 1.14]], "track": [[0.0, 0.74]], "moves": [[0.8, 1.12, 13.0]], "total": 1.9,
		"damage": 26.0, "reach": 1.6, "arc": 180.0, "push": 9.0, "parryable": false, "sound": "ghoul_grito",
		"through": true,
	},
}

static var OWN_CLIPS := {
	# Sobe do chão, encolhido, e se abre.
	"emerge": [
		[0.06, "out", {"torso": Vector3(-64, 0, 0), "head": Vector3(-20, 0, 0), "arm_l": Vector3(40, 30, -10), "arm_r": Vector3(40, -30, 10), "elbow_l": Vector3(90, 0, 0), "elbow_r": Vector3(90, 0, 0),
			"leg_l": Vector3(80, 0, -8), "knee_l": Vector3(-120, 0, 0), "leg_r": Vector3(60, 0, 8), "knee_r": Vector3(-120, 0, 0)}],
		[0.45, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(14, 0, 18), "arm_l": Vector3(40, 0, -74), "arm_r": Vector3(40, 0, 74), "elbow_l": Vector3(50, 0, 0), "elbow_r": Vector3(50, 0, 0),
			"leg_l": Vector3(24, 0, -6), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-14, 0, 6), "knee_r": Vector3(-20, 0, 0)}],
	],
	"rend": _quicker(GhoulMoves.CLIPS["double"], 0.84),
	"engulf": [
		[0.5, "out", {"torso": Vector3(16, 0, 0), "head": Vector3(20, 0, 0), "arm_l": Vector3(96, 0, -84), "arm_r": Vector3(96, 0, 84), "elbow_l": Vector3(40, 0, 0), "elbow_r": Vector3(40, 0, 0),
			"leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(22, 0, 0)}],
		[0.98, "in", {"torso": Vector3(-44, 0, 0), "head": Vector3(40, 0, 0), "arm_l": Vector3(84, -44, 0), "arm_r": Vector3(84, 44, 0), "elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(20, 0, 0),
			"leg_l": Vector3(-36, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(60, 0, 0), "knee_r": Vector3(-66, 0, 0)}],
		[1.6, "out", {"torso": Vector3(-50, 0, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)


## O mesmo clipe, em outro ritmo.
static func _quicker(clip: Array, pace: float) -> Array:
	return clip.map(func(key: Array) -> Array: return [key[0] * pace, key[1], key[2]])
