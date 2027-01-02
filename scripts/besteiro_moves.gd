class_name BesteiroMoves
## Golpes do besteiro. Mesmo formato de GhoulMoves. Em "sword", -180 alinha a besta ao antebraço.

const ATTACKS := {
	# O virote sai no instante do "hit". O resto do tempo é para armar a corda de novo.
	"shoot": {
		"hits": [[1.05, 1.1]], "track": [[0.0, 0.9]], "moves": [], "total": 3.1,
		"damage": 0.0, "reach": 0.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "ghoul_rosnado",
	},
	"butt": {
		"hits": [[0.56, 0.68]], "track": [[0.0, 0.44]], "moves": [[0.46, 0.62, 5.5]], "total": 1.05,
		"damage": 12.0, "reach": 2.0, "arc": 100.0, "push": 8.0, "parryable": true, "sound": "ghoul_rosnado",
	},
}

const OWN_CLIPS := {
	"shoot": [
		[0.4, "out", {"torso": Vector3(-4, -30, 0), "head": Vector3(0, 28, 0), "arm_r": Vector3(78, 26, 0), "elbow_r": Vector3(8, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(74, -16, 0), "elbow_l": Vector3(14, 0, 0),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-28, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[1.04, "lin", {"torso": Vector3(-5, -30, 0), "arm_r": Vector3(80, 26, 0)}],
		# Coice.
		[1.1, "out", {"torso": Vector3(8, -34, 0), "arm_r": Vector3(98, 24, 0), "arm_l": Vector3(92, -16, 0)}],
		[1.35, "io", {"torso": Vector3(-4, -28, 0), "arm_r": Vector3(74, 20, 0), "arm_l": Vector3(70, -14, 0)}],
		# Pisa no estribo e puxa a corda.
		[1.75, "io", {"torso": Vector3(-62, 0, 0), "head": Vector3(20, 0, 0), "arm_r": Vector3(64, 8, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(66, -10, 0), "elbow_l": Vector3(4, 0, 0),
			"leg_l": Vector3(40, 0, -4), "knee_l": Vector3(-70, 0, 0), "leg_r": Vector3(20, 0, 4), "knee_r": Vector3(-66, 0, 0)}],
		[2.3, "io", {"torso": Vector3(-20, 0, 0), "elbow_l": Vector3(80, 0, 0), "arm_l": Vector3(30, -10, 0), "leg_l": Vector3(20, 0, -4), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(10, 0, 4), "knee_r": Vector3(-34, 0, 0)}],
		[2.5, "in", {"torso": Vector3(-56, 0, 0), "elbow_l": Vector3(4, 0, 0), "arm_l": Vector3(66, -10, 0)}],
		[2.95, "io", {"torso": Vector3(-12, 0, 0), "head": Vector3(6, 0, 0), "elbow_l": Vector3(60, 0, 0), "arm_l": Vector3(30, 0, -10)}],
	],
	"butt": [
		[0.36, "out", {"torso": Vector3(-4, -44, 0), "head": Vector3(6, 38, 0), "arm_r": Vector3(50, -40, 20), "elbow_r": Vector3(80, 0, 0), "sword": Vector3(-95, 0, 0), "arm_l": Vector3(60, -10, 0), "elbow_l": Vector3(50, 0, 0),
			"leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.5, "lin", {"torso": Vector3(-4, -50, 0)}],
		[0.62, "in", {"torso": Vector3(-28, 44, 0), "head": Vector3(20, -34, 0), "arm_r": Vector3(80, 30, 0), "elbow_r": Vector3(10, 0, 0), "sword": Vector3(-60, 0, 0), "arm_l": Vector3(10, 0, -30),
			"leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(44, 0, 0), "knee_r": Vector3(-48, 0, 0)}],
		[0.9, "out", {"torso": Vector3(-30, 48, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
