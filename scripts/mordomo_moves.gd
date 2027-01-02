class_name MordomoMoves
## Golpes do mordomo: faca de trinchar e bandeja. Mesmo formato de GhoulMoves.

const ATTACKS := {
	"stab": {
		"hits": [[0.56, 0.68]], "track": [[0.0, 0.46]], "moves": [[0.48, 0.64, 7.0]], "total": 1.15,
		"damage": 17.0, "reach": 2.2, "arc": 60.0, "push": 4.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Bandeja de dentro para fora.
	"backhand": {
		"hits": [[0.66, 0.78]], "track": [[0.0, 0.52]], "moves": [[0.54, 0.74, 4.5]], "total": 1.3,
		"damage": 15.0, "reach": 2.1, "arc": 160.0, "push": 8.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Investida com a bandeja à frente.
	"charge": {
		"hits": [[0.82, 1.3]], "track": [[0.0, 0.78]], "moves": [[0.8, 1.3, 10.5]], "total": 1.95,
		"damage": 24.0, "reach": 1.5, "arc": 120.0, "push": 13.0, "parryable": false, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"stab": [
		[0.34, "out", {"torso": Vector3(-4, -46, 0), "head": Vector3(6, 40, 0), "arm_r": Vector3(-30, -10, 14), "elbow_r": Vector3(96, 0, 0), "arm_l": Vector3(54, 0, -10), "elbow_l": Vector3(70, -60, 0),
			"leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.5, "lin", {"torso": Vector3(-4, -52, 0)}],
		[0.62, "in", {"torso": Vector3(-28, 36, 0), "head": Vector3(20, -28, 0), "arm_r": Vector3(74, 10, 0), "elbow_r": Vector3(-4, 0, 0), "arm_l": Vector3(-30, 0, -50), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(-26, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(50, 0, 0), "knee_r": Vector3(-54, 0, 0)}],
		[0.95, "out", {"torso": Vector3(-30, 38, 0)}],
	],
	"backhand": [
		[0.42, "out", {"torso": Vector3(-6, -50, 0), "head": Vector3(6, 44, 0), "arm_l": Vector3(74, -50, 0), "elbow_l": Vector3(60, -70, 0), "arm_r": Vector3(-20, 0, 30), "elbow_r": Vector3(30, 0, 0),
			"leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.58, "lin", {"torso": Vector3(-6, -58, 0)}],
		[0.76, "io", {"torso": Vector3(-14, 56, 0), "head": Vector3(8, -44, 0), "arm_l": Vector3(84, 40, -30), "elbow_l": Vector3(6, 0, 0), "arm_r": Vector3(-30, 0, 30),
			"leg_l": Vector3(38, 0, 0), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[1.1, "out", {"torso": Vector3(-16, 62, 0)}],
	],
	"charge": [
		[0.45, "out", {"torso": Vector3(-30, 20, 0), "head": Vector3(26, -14, 0), "arm_l": Vector3(20, 0, -10), "elbow_l": Vector3(104, -84, 0), "arm_r": Vector3(-50, 0, 24), "elbow_r": Vector3(30, 0, 0),
			"leg_l": Vector3(56, 0, 0), "knee_l": Vector3(-78, 0, 0), "leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-50, 0, 0)}],
		[0.78, "lin", {"torso": Vector3(-36, 26, 0), "pos": Vector3(0, 0, 0.12)}],
		[0.9, "out", {"torso": Vector3(-40, -14, 0), "head": Vector3(34, 10, 0), "arm_l": Vector3(78, 0, -4), "elbow_l": Vector3(40, -84, 0), "pos": Vector3(0, 0, 0),
			"leg_l": Vector3(-34, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(60, 0, 0), "knee_r": Vector3(-64, 0, 0)}],
		[1.1, "io", {"leg_l": Vector3(60, 0, 0), "knee_l": Vector3(-64, 0, 0), "leg_r": Vector3(-34, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[1.3, "io", {"leg_l": Vector3(-30, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(54, 0, 0), "knee_r": Vector3(-60, 0, 0)}],
		[1.7, "out", {"torso": Vector3(-44, -6, 0), "arm_l": Vector3(40, 0, -20), "elbow_l": Vector3(40, -30, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
