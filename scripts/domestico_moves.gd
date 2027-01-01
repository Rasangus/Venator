class_name DomesticoMoves
## Golpes do ghoul doméstico com o castiçal: lentos, longos e bem anunciados.
## Mesmo formato de GhoulMoves; dor, queda e estaca são os clipes do ghoul comum.

const ATTACKS := {
	"bash": {
		"hits": [[0.86, 0.98]], "track": [[0.0, 0.7]], "moves": [[0.74, 0.92, 5.0]], "total": 1.6,
		"damage": 26.0, "reach": 2.3, "arc": 70.0, "push": 8.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	"sweep": {
		"hits": [[0.7, 0.84]], "track": [[0.0, 0.55]], "moves": [[0.56, 0.78, 4.0]], "total": 1.35,
		"damage": 18.0, "reach": 2.4, "arc": 170.0, "push": 6.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Empurra as velas acesas no rosto do alvo: fogo não se apara.
	"burn": {
		"hits": [[0.72, 1.0]], "track": [[0.0, 0.62]], "moves": [[0.6, 0.86, 6.5]], "total": 1.5,
		"damage": 22.0, "reach": 2.4, "arc": 50.0, "push": 4.0, "parryable": false, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"bash": [
		[0.5, "out", {"torso": Vector3(10, -22, 0), "head": Vector3(4, 14, 0), "arm_r": Vector3(168, -14, 0), "elbow_r": Vector3(58, 0, 0),
			"sword": Vector3(-95, 0, 0), "arm_l": Vector3(70, 0, -24), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.76, "lin", {"torso": Vector3(14, -26, 0), "arm_r": Vector3(176, -14, 0)}],
		[0.94, "in", {"torso": Vector3(-52, 16, 0), "head": Vector3(34, 0, 0), "arm_r": Vector3(52, 8, 0), "elbow_r": Vector3(6, 0, 0),
			"sword": Vector3(-150, 0, 0), "arm_l": Vector3(-24, 0, -30),
			"leg_l": Vector3(54, 0, 0), "knee_l": Vector3(-62, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[1.3, "out", {"torso": Vector3(-56, 18, 0), "arm_r": Vector3(46, 8, 0)}],
	],
	"sweep": [
		[0.42, "out", {"torso": Vector3(-8, -58, 0), "head": Vector3(10, 40, 0), "arm_r": Vector3(80, -66, 0), "elbow_r": Vector3(44, 0, 0),
			"sword": Vector3(-120, 80, 0), "arm_l": Vector3(50, 0, -16),
			"leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.62, "lin", {"torso": Vector3(-8, -66, 0), "arm_r": Vector3(80, -72, 0)}],
		[0.82, "io", {"torso": Vector3(-26, 54, 0), "head": Vector3(20, -34, 0), "arm_r": Vector3(70, 52, 0), "elbow_r": Vector3(6, 0, 0),
			"sword": Vector3(-170, 80, 0), "arm_l": Vector3(-20, 0, -40),
			"leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-46, 0, 0)}],
		[1.1, "out", {"torso": Vector3(-30, 62, 0)}],
	],
	"burn": [
		[0.45, "out", {"torso": Vector3(6, -46, 0), "head": Vector3(0, 40, 0), "arm_r": Vector3(38, -30, 0), "elbow_r": Vector3(104, 0, 0),
			"sword": Vector3(-150, 0, 0), "arm_l": Vector3(84, -10, 0), "elbow_l": Vector3(18, 0, 0),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.64, "lin", {"torso": Vector3(8, -50, 0)}],
		[0.78, "out", {"torso": Vector3(-34, 34, 0), "head": Vector3(24, -24, 0), "arm_r": Vector3(92, 8, 0), "elbow_r": Vector3(4, 0, 0),
			"sword": Vector3(-178, 0, 0), "arm_l": Vector3(-10, 0, -40),
			"leg_l": Vector3(-28, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(58, 0, 0), "knee_r": Vector3(-58, 0, 0)}],
		[1.1, "lin", {"torso": Vector3(-36, 30, 0), "arm_r": Vector3(86, 8, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
