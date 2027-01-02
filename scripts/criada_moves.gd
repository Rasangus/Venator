class_name CriadaMoves
## Golpes da criada com as duas facas. Mesmo formato de GhoulMoves.

const ATTACKS := {
	"flurry": {
		"hits": [[0.46, 0.54], [0.78, 0.86], [1.16, 1.26]], "track": [[0.0, 0.38], [0.54, 0.7], [0.86, 1.06]],
		"moves": [[0.38, 0.5, 6.0], [0.7, 0.82, 6.0], [1.06, 1.2, 7.5]], "total": 1.7,
		"damage": 11.0, "reach": 1.9, "arc": 110.0, "push": 2.5, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Cruza as facas e corta de passagem.
	"dash": {
		"hits": [[0.76, 1.1]], "track": [[0.0, 0.66]], "moves": [[0.72, 1.1, 17.0]], "total": 1.7,
		"damage": 23.0, "reach": 1.5, "arc": 200.0, "push": 7.0, "parryable": false, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"flurry": [
		[0.26, "out", {"torso": Vector3(-10, -42, 0), "head": Vector3(8, 34, 0), "arm_r": Vector3(110, -40, 20), "elbow_r": Vector3(60, 0, 0), "arm_l": Vector3(50, 0, -16), "elbow_l": Vector3(60, 0, 0),
			"leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.4, "lin", {"torso": Vector3(-8, -48, 0)}],
		[0.52, "in", {"torso": Vector3(-30, 40, 0), "head": Vector3(22, -30, 0), "arm_r": Vector3(64, 46, 0), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(106, 40, -24), "elbow_l": Vector3(60, 0, 0),
			"leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(44, 0, 0), "knee_r": Vector3(-48, 0, 0)}],
		[0.7, "lin", {"torso": Vector3(-20, 46, 0), "arm_l": Vector3(116, 44, -24)}],
		[0.84, "in", {"torso": Vector3(-30, -40, 0), "head": Vector3(22, 30, 0), "arm_l": Vector3(64, -46, 0), "elbow_l": Vector3(8, 0, 0), "arm_r": Vector3(90, -20, 20), "elbow_r": Vector3(40, 0, 0),
			"leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-48, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		# Ergue as duas e desce junto.
		[1.06, "out", {"torso": Vector3(10, 0, 0), "head": Vector3(6, 0, 0), "arm_l": Vector3(160, 0, -20), "arm_r": Vector3(160, 0, 20), "elbow_l": Vector3(40, 0, 0), "elbow_r": Vector3(40, 0, 0)}],
		[1.23, "in", {"torso": Vector3(-50, 0, 0), "head": Vector3(36, 0, 0), "arm_l": Vector3(44, 0, -10), "arm_r": Vector3(44, 0, 10), "elbow_l": Vector3(4, 0, 0), "elbow_r": Vector3(4, 0, 0),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(54, 0, 0), "knee_r": Vector3(-62, 0, 0)}],
		[1.6, "out", {"torso": Vector3(-44, 0, 0)}],
	],
	"dash": [
		[0.4, "out", {"torso": Vector3(-40, 0, 0), "head": Vector3(34, 0, 0), "arm_l": Vector3(70, -56, 0), "arm_r": Vector3(70, 56, 0), "elbow_l": Vector3(70, 0, 0), "elbow_r": Vector3(70, 0, 0), "pos": Vector3(0, 0, 0.1),
			"leg_l": Vector3(70, 0, 0), "knee_l": Vector3(-100, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-86, 0, 0)}],
		[0.7, "lin", {"torso": Vector3(-46, 0, 0), "pos": Vector3(0, 0, 0.18)}],
		[0.82, "out", {"torso": Vector3(-56, 0, 0), "head": Vector3(48, 0, 0), "arm_l": Vector3(10, 0, -86), "arm_r": Vector3(10, 0, 86), "elbow_l": Vector3(4, 0, 0), "elbow_r": Vector3(4, 0, 0), "pos": Vector3(0, 0, 0),
			"leg_l": Vector3(-44, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(64, 0, 0), "knee_r": Vector3(-70, 0, 0)}],
		[1.1, "lin", {"arm_l": Vector3(-50, 0, -60), "arm_r": Vector3(-50, 0, 60)}],
		[1.5, "out", {"torso": Vector3(-36, 0, 0), "head": Vector3(26, 0, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
