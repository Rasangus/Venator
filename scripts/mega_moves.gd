class_name MegaMoves
## Golpes do mega ghoul: pesados e bem anunciados. Mesmo formato de GhoulMoves.

const ATTACKS := {
	"swat": {
		"hits": [[0.84, 0.98]], "track": [[0.0, 0.66]], "moves": [[0.68, 0.92, 3.6]], "total": 1.55,
		"damage": 30.0, "reach": 2.9, "arc": 150.0, "push": 12.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Os dois braços no chão: pega em volta, longe demais para um passo só.
	"slam": {
		"hits": [[1.06, 1.18]], "track": [[0.0, 0.5]], "moves": [], "total": 2.1,
		"damage": 38.0, "reach": 3.5, "arc": 360.0, "push": 14.0, "parryable": false, "sound": "ghoul_grito",
	},
	# Investida de ombro. Não acerta quem sai da linha.
	"rush": {
		"hits": [[1.0, 1.75]], "track": [[0.0, 0.92]], "moves": [[0.98, 1.75, 9.5]], "total": 2.7,
		"damage": 34.0, "reach": 1.7, "arc": 130.0, "push": 16.0, "parryable": false, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"swat": [
		[0.5, "out", {"torso": Vector3(4, -52, 0), "head": Vector3(0, 40, 0), "arm_r": Vector3(96, -60, 30), "elbow_r": Vector3(30, 0, 0), "arm_l": Vector3(30, 0, -30),
			"leg_l": Vector3(26, 0, -6), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-12, 0, 6), "knee_r": Vector3(-20, 0, 0)}],
		[0.74, "lin", {"torso": Vector3(6, -60, 0), "arm_r": Vector3(100, -66, 34)}],
		[0.94, "io", {"torso": Vector3(-26, 50, 0), "head": Vector3(16, -30, 0), "arm_r": Vector3(74, 50, 0), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(-20, 0, -44),
			"leg_l": Vector3(-14, 0, -6), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(34, 0, 6), "knee_r": Vector3(-40, 0, 0)}],
		[1.25, "out", {"torso": Vector3(-30, 58, 0), "arm_r": Vector3(62, 56, 0)}],
	],
	"slam": [
		[0.6, "out", {"torso": Vector3(24, 0, 0), "head": Vector3(10, 0, 0), "arm_l": Vector3(170, 0, -26), "arm_r": Vector3(170, 0, 26), "elbow_l": Vector3(24, 0, 0), "elbow_r": Vector3(24, 0, 0),
			"pos": Vector3(0, 0, 0.06), "leg_l": Vector3(14, 0, -12), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-14, 0, 12), "knee_r": Vector3(-10, 0, 0)}],
		[0.94, "lin", {"torso": Vector3(30, 0, 0), "arm_l": Vector3(178, 0, -22), "arm_r": Vector3(178, 0, 22)}],
		[1.08, "in", {"torso": Vector3(-62, 0, 0), "head": Vector3(40, 0, 0), "arm_l": Vector3(70, 0, -12), "arm_r": Vector3(70, 0, 12), "elbow_l": Vector3(4, 0, 0), "elbow_r": Vector3(4, 0, 0),
			"pos": Vector3(0, -0.2, 0), "leg_l": Vector3(60, 0, -18), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(60, 0, 18), "knee_r": Vector3(-96, 0, 0)}],
		[1.7, "lin", {"torso": Vector3(-56, 0, 0)}],
	],
	"rush": [
		[0.55, "out", {"torso": Vector3(-36, 40, 0), "head": Vector3(26, -34, 0), "arm_r": Vector3(40, 30, 0), "elbow_r": Vector3(90, 0, 0), "arm_l": Vector3(-50, 0, -30), "elbow_l": Vector3(30, 0, 0),
			"pos": Vector3(0, 0, 0.14), "leg_l": Vector3(54, 0, -6), "knee_l": Vector3(-80, 0, 0), "leg_r": Vector3(-20, 0, 6), "knee_r": Vector3(-50, 0, 0)}],
		[0.94, "lin", {"torso": Vector3(-44, 46, 0), "pos": Vector3(0, 0, 0.24)}],
		[1.06, "out", {"torso": Vector3(-50, 50, 0), "pos": Vector3.ZERO, "leg_l": Vector3(-34, 0, -4), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(60, 0, 4), "knee_r": Vector3(-64, 0, 0)}],
		[1.28, "io", {"leg_l": Vector3(60, 0, -4), "knee_l": Vector3(-64, 0, 0), "leg_r": Vector3(-34, 0, 4), "knee_r": Vector3(-20, 0, 0)}],
		[1.5, "io", {"leg_l": Vector3(-34, 0, -4), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(60, 0, 4), "knee_r": Vector3(-64, 0, 0)}],
		[1.74, "io", {"leg_l": Vector3(56, 0, -4), "knee_l": Vector3(-64, 0, 0), "leg_r": Vector3(-30, 0, 4), "knee_r": Vector3(-24, 0, 0)}],
		[2.3, "out", {"torso": Vector3(-46, 10, 0), "head": Vector3(20, 0, 0), "arm_r": Vector3(30, 0, 20), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(30, 0, -20)}],
	],
}

## Ombros largos demais para as mãos chegarem ao rosto na pose comum.
static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true).merged({"cower": GhoulMoves.cowering({
	"torso": Vector3(-14, 16, 0), "head": Vector3(-24, -20, 8), "arm_r": Vector3(112, 26, 0), "elbow_r": Vector3(56, 0, 0),
	"arm_l": Vector3(102, -30, 0), "elbow_l": Vector3(64, 0, 0)})})
