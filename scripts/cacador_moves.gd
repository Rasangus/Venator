class_name CacadorMoves
## Golpes do ghoul caçador. Mesmo formato de GhoulMoves; dor, queda e estaca são as do ghoul comum.

const ATTACKS := {
	# Bote curto, rente ao chão.
	"bite": {
		"hits": [[0.5, 0.62]], "track": [[0.0, 0.4]], "moves": [[0.42, 0.6, 8.0]], "total": 0.82,
		"damage": 11.0, "reach": 1.7, "arc": 90.0, "push": 3.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Salto longo sobre o peito: só se esquiva.
	"pounce": {
		"hits": [[0.72, 1.06]], "track": [[0.0, 0.58]], "moves": [[0.62, 1.04, 14.0]], "total": 1.6,
		"damage": 22.0, "reach": 1.3, "arc": 200.0, "push": 9.0, "parryable": false, "sound": "ghoul_grito",
		"through": true,
	},
}

const OWN_CLIPS := {
	"bite": [
		[0.3, "out", {"torso": Vector3(-58, 0, 0), "head": Vector3(56, 0, 0), "pos": Vector3(0, -0.06, 0.16), "arm_l": Vector3(66, 0, -22), "arm_r": Vector3(66, 0, 22),
			"elbow_l": Vector3(40, 0, 0), "elbow_r": Vector3(40, 0, 0), "leg_l": Vector3(70, 0, -12), "knee_l": Vector3(-100, 0, 0), "leg_r": Vector3(60, 0, 12), "knee_r": Vector3(-104, 0, 0)}],
		[0.43, "lin", {"pos": Vector3(0, -0.08, 0.22)}],
		[0.56, "in", {"torso": Vector3(-76, 0, 0), "head": Vector3(74, 0, 0), "pos": Vector3(0, -0.02, -0.1), "arm_l": Vector3(150, 0, -18), "arm_r": Vector3(150, 0, 18),
			"elbow_l": Vector3(4, 0, 0), "elbow_r": Vector3(4, 0, 0), "leg_l": Vector3(-24, 0, -8), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(-34, 0, 8), "knee_r": Vector3(-30, 0, 0)}],
		[0.8, "out", {"torso": Vector3(-72, 0, 0), "head": Vector3(40, 0, 14), "arm_l": Vector3(90, 0, -14), "arm_r": Vector3(90, 0, 14), "leg_l": Vector3(50, 0, -8), "knee_l": Vector3(-80, 0, 0), "leg_r": Vector3(40, 0, 8), "knee_r": Vector3(-80, 0, 0)}],
	],
	"pounce": [
		[0.36, "out", {"torso": Vector3(-80, 0, 0), "head": Vector3(78, 0, 0), "pos": Vector3(0, -0.14, 0.2), "arm_l": Vector3(112, 0, -30), "arm_r": Vector3(112, 0, 30),
			"elbow_l": Vector3(10, 0, 0), "elbow_r": Vector3(10, 0, 0), "leg_l": Vector3(84, 0, -20), "knee_l": Vector3(-124, 0, 0), "leg_r": Vector3(84, 0, 20), "knee_r": Vector3(-124, 0, 0), "root": Vector3.ZERO}],
		[0.6, "lin", {"pos": Vector3(0, -0.16, 0.28)}],
		[0.78, "out", {"pos": Vector3(0, 0.75, 0), "root": Vector3(-6, 0, 0), "torso": Vector3(-34, 0, 0), "head": Vector3(40, 0, 0), "arm_l": Vector3(168, 0, -34), "arm_r": Vector3(168, 0, 34),
			"leg_l": Vector3(-40, 0, -10), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(-50, 0, 10), "knee_r": Vector3(-20, 0, 0)}],
		[1.04, "in", {"pos": Vector3(0, 0, 0), "root": Vector3.ZERO, "torso": Vector3(-76, 0, 0), "head": Vector3(60, 0, 0), "arm_l": Vector3(84, 0, -16), "arm_r": Vector3(84, 0, 16),
			"leg_l": Vector3(60, 0, -14), "knee_l": Vector3(-90, 0, 0), "leg_r": Vector3(60, 0, 14), "knee_r": Vector3(-90, 0, 0)}],
		[1.5, "lin", {"torso": Vector3(-72, 0, 0)}],
	],
}

## Encolhido rente ao chão, mesmo com as garras no rosto.
static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true).merged({"cower": GhoulMoves.cowering({
	"torso": Vector3(-44, 18, 0), "head": Vector3(-4, -24, 8), "arm_r": Vector3(96, 26, 0), "elbow_r": Vector3(112, 0, 0),
	"arm_l": Vector3(84, -30, 0), "elbow_l": Vector3(120, 0, 0)})})
