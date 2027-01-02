class_name CozinheiroMoves
## Golpes do cozinheiro com o cutelo. Mesmo formato de GhoulMoves; "spin" gira o corpo.

const ATTACKS := {
	"combo": {
		"hits": [[0.62, 0.72], [1.08, 1.18], [1.92, 2.04]], "track": [[0.0, 0.5], [0.72, 0.96], [1.2, 1.78]],
		"moves": [[0.5, 0.68, 5.0], [0.96, 1.14, 5.0], [1.78, 1.98, 7.0]], "total": 2.7,
		"damage": 20.0, "reach": 2.3, "arc": 100.0, "push": 4.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	"spin": {
		"hits": [[0.9, 1.06], [1.24, 1.4], [1.58, 1.74]], "track": [[0.0, 1.5]], "moves": [[0.86, 1.76, 5.2]], "total": 3.1,
		"damage": 24.0, "reach": 2.3, "arc": 360.0, "push": 9.0, "parryable": false, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"combo": [
		[0.36, "out", {"torso": Vector3(8, -34, 0), "head": Vector3(4, 28, 0), "arm_r": Vector3(164, -16, 10), "elbow_r": Vector3(50, 0, 0), "arm_l": Vector3(40, 0, -30), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(28, 0, -4), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-14, 0, 4), "knee_r": Vector3(-16, 0, 0)}],
		[0.54, "lin", {"torso": Vector3(10, -38, 0), "arm_r": Vector3(170, -18, 10)}],
		[0.7, "in", {"torso": Vector3(-36, 30, 0), "head": Vector3(22, -20, 0), "arm_r": Vector3(48, 30, 0), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(-20, 0, -40),
			"leg_l": Vector3(-16, 0, -4), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(42, 0, 4), "knee_r": Vector3(-48, 0, 0)}],
		[0.96, "io", {"torso": Vector3(-8, 48, 0), "head": Vector3(8, -40, 0), "arm_r": Vector3(96, 66, 0), "elbow_r": Vector3(70, 0, 0)}],
		[1.16, "in", {"torso": Vector3(-26, -44, 0), "head": Vector3(16, 34, 0), "arm_r": Vector3(74, -50, 20), "elbow_r": Vector3(6, 0, 0), "arm_l": Vector3(30, 0, -36),
			"leg_l": Vector3(42, 0, -4), "knee_l": Vector3(-48, 0, 0), "leg_r": Vector3(-16, 0, 4), "knee_r": Vector3(-24, 0, 0)}],
		# Ergue o cutelo com as duas mãos e segura.
		[1.5, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(6, 0, 0), "arm_r": Vector3(176, 10, 0), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(172, -16, 0), "elbow_l": Vector3(44, 0, 0),
			"leg_l": Vector3(20, 0, -6), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(-20, 0, 6), "knee_r": Vector3(-10, 0, 0)}],
		[1.84, "lin", {"torso": Vector3(24, 0, 0)}],
		[1.99, "in", {"torso": Vector3(-58, 0, 0), "head": Vector3(36, 0, 0), "arm_r": Vector3(56, 10, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(56, -16, 0), "elbow_l": Vector3(8, 0, 0),
			"leg_l": Vector3(56, 0, -8), "knee_l": Vector3(-70, 0, 0), "leg_r": Vector3(-26, 0, 8), "knee_r": Vector3(-40, 0, 0)}],
		[2.45, "out", {"torso": Vector3(-60, 0, 0)}],
	],
	"spin": [
		[0.5, "out", {"torso": Vector3(-14, -56, 0), "head": Vector3(10, 48, 0), "arm_r": Vector3(70, -60, 40), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(60, 0, -40), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(40, 0, -10), "knee_l": Vector3(-60, 0, 0), "leg_r": Vector3(20, 0, 10), "knee_r": Vector3(-56, 0, 0), "spin": Vector3.ZERO}],
		[0.84, "lin", {"torso": Vector3(-16, -64, 0), "spin": Vector3(0, -24, 0)}],
		[0.98, "in", {"torso": Vector3(-10, 10, 0), "head": Vector3(6, 0, 0), "arm_r": Vector3(6, 0, 86), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(6, 0, -80), "elbow_l": Vector3(10, 0, 0),
			"leg_l": Vector3(12, 0, -8), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(-8, 0, 8), "knee_r": Vector3(-20, 0, 0), "spin": Vector3(0, 110, 0)}],
		[1.76, "lin", {"spin": Vector3(0, 1000, 0)}],
		[1.95, "out", {"torso": Vector3(-30, 20, 0), "arm_r": Vector3(40, 0, 30), "arm_l": Vector3(30, 0, -40), "spin": Vector3(0, 1080, 0)}],
		# Tonto.
		[2.3, "io", {"torso": Vector3(-26, 10, 16), "head": Vector3(-10, 0, 20), "arm_r": Vector3(20, 0, 20), "arm_l": Vector3(24, 0, -30)}],
		[2.65, "io", {"torso": Vector3(-24, -8, -16), "head": Vector3(-6, 0, -20)}],
		[3.0, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(0, 0, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
