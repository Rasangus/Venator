class_name GargulaMoves
## Golpes da gárgula. Mesmo formato de GhoulMoves. As asas seguem a batida de gargoyle_model.gd.

const ATTACKS := {
	# O sangue sai no instante do "hit"; quem fere é o projétil (BloodBolt).
	"spit": {
		"hits": [[0.8, 0.84]], "track": [[0.0, 0.8]], "moves": [], "total": 1.25,
		"damage": 0.0, "reach": 0.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "ghoul_rosnado",
	},
	# Mergulho com os pés; depois fica no chão.
	"dive": {
		"hits": [[0.8, 1.12]], "track": [[0.0, 0.62]], "moves": [[0.5, 1.1, 11.0]], "total": 2.3,
		"damage": 16.0, "reach": 1.5, "arc": 140.0, "push": 6.0, "parryable": true, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"spit": [
		[0.5, "out", {"torso": Vector3(10, 0, 0), "head": Vector3(40, 0, 0), "pos": Vector3(0, 0.1, 0.1), "leg_l": Vector3(20, 0, -6), "knee_l": Vector3(-60, 0, 0), "leg_r": Vector3(10, 0, 6), "knee_r": Vector3(-70, 0, 0)}],
		[0.74, "lin", {"torso": Vector3(14, 0, 0), "head": Vector3(48, 0, 0)}],
		[0.84, "in", {"torso": Vector3(-58, 0, 0), "head": Vector3(40, 0, 0), "pos": Vector3(0, 0.05, -0.1), "leg_l": Vector3(-30, 0, -6), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-40, 0, 6), "knee_r": Vector3(-40, 0, 0)}],
		[1.15, "io", {"torso": Vector3(-38, 0, 0), "head": Vector3(34, 0, 0)}],
	],
	"dive": [
		[0.42, "out", {"torso": Vector3(6, 0, 0), "head": Vector3(6, 0, 0), "pos": Vector3(0, 0.3, 0.1), "leg_l": Vector3(70, 0, -8), "knee_l": Vector3(-100, 0, 0), "leg_r": Vector3(70, 0, 8), "knee_r": Vector3(-100, 0, 0)}],
		[0.8, "in", {"torso": Vector3(20, 0, 0), "head": Vector3(-6, 0, 0), "pos": Vector3(0, 0.2, 0), "leg_l": Vector3(84, 0, -8), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(84, 0, 8), "knee_r": Vector3(-14, 0, 0)}],
		[1.14, "io", {"torso": Vector3(-54, 0, 0), "head": Vector3(30, 0, 0), "pos": Vector3(0, -0.2, 0), "leg_l": Vector3(70, 0, -10), "knee_l": Vector3(-100, 0, 0), "leg_r": Vector3(50, 0, 10), "knee_r": Vector3(-96, 0, 0)}],
		[1.6, "lin", {"torso": Vector3(-50, 8, 0), "head": Vector3(10, 0, 16)}],
		[2.1, "io", {"torso": Vector3(-44, -8, 0), "head": Vector3(16, 0, -14)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
