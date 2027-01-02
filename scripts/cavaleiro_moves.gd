class_name CavaleiroMoves
## Golpes do ghoul doméstico de armadura, invocado por Dietrich: espada longa, pesada e bem anunciada.
## Mesmo formato de GhoulMoves; dor, queda e estaca são os clipes do ghoul comum.

const ATTACKS := {
	# De cima para baixo, com todo o peso.
	"cleave": {
		"hits": [[0.92, 1.04]], "track": [[0.0, 0.74]], "moves": [[0.78, 0.98, 5.5]], "total": 1.7,
		"damage": 30.0, "reach": 2.7, "arc": 60.0, "push": 9.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	"sweep": {
		"hits": [[0.76, 0.9]], "track": [[0.0, 0.6]], "moves": [[0.6, 0.84, 4.5]], "total": 1.5,
		"damage": 22.0, "reach": 2.8, "arc": 170.0, "push": 7.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Estocada com avanço: não se apara.
	"thrust": {
		"hits": [[0.8, 0.94]], "track": [[0.0, 0.66]], "moves": [[0.68, 0.9, 11.0]], "total": 1.5,
		"damage": 28.0, "reach": 2.9, "arc": 36.0, "push": 8.0, "parryable": false, "sound": "ghoul_grito",
	},
}

const OWN_CLIPS := {
	"cleave": [
		[0.5, "out", {"torso": Vector3(14, -16, 0), "head": Vector3(-4, 12, 0), "arm_r": Vector3(172, 14, 0), "elbow_r": Vector3(62, 0, 0), "sword": Vector3(-70, 0, 0),
			"arm_l": Vector3(160, -34, 0), "elbow_l": Vector3(72, 0, 0),
			"leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(18, -18, 0), "arm_r": Vector3(178, 14, 0), "sword": Vector3(-62, 0, 0)}],
		[1.0, "in", {"torso": Vector3(-50, 10, 0), "head": Vector3(34, 0, 0), "arm_r": Vector3(54, 20, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-158, 0, 0),
			"arm_l": Vector3(62, -40, 0), "elbow_l": Vector3(22, 0, 0),
			"leg_l": Vector3(56, 0, 0), "knee_l": Vector3(-64, 0, 0), "leg_r": Vector3(-28, 0, 0), "knee_r": Vector3(-36, 0, 0)}],
		[1.4, "out", {"torso": Vector3(-54, 12, 0), "arm_r": Vector3(48, 20, 0)}],
	],
	"sweep": [
		[0.44, "out", {"torso": Vector3(-6, -60, 0), "head": Vector3(8, 42, 0), "arm_r": Vector3(74, -66, 0), "elbow_r": Vector3(40, 0, 0), "sword": Vector3(-126, 80, 0),
			"arm_l": Vector3(70, 24, 0), "elbow_l": Vector3(40, 0, 0),
			"leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-38, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[0.66, "lin", {"torso": Vector3(-6, -68, 0), "arm_r": Vector3(74, -74, 0)}],
		[0.88, "io", {"torso": Vector3(-24, 54, 0), "head": Vector3(18, -34, 0), "arm_r": Vector3(66, 54, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-172, 80, 0),
			"arm_l": Vector3(-24, 0, -42), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(-22, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(44, 0, 0), "knee_r": Vector3(-48, 0, 0)}],
		[1.2, "out", {"torso": Vector3(-28, 64, 0)}],
	],
	"thrust": [
		[0.46, "out", {"torso": Vector3(4, -58, 0), "head": Vector3(0, 48, 0), "arm_r": Vector3(58, -46, 0), "elbow_r": Vector3(104, 0, 0), "sword": Vector3(-176, 0, 0),
			"arm_l": Vector3(86, 30, 0), "elbow_l": Vector3(14, 0, 0),
			"leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-42, 0, 0), "leg_r": Vector3(-22, 0, 0), "knee_r": Vector3(-38, 0, 0)}],
		[0.72, "lin", {"torso": Vector3(6, -64, 0)}],
		[0.84, "out", {"torso": Vector3(-26, 36, 0), "head": Vector3(18, -26, 0), "arm_r": Vector3(86, 26, 0), "elbow_r": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(-44, 0, -32),
			"leg_l": Vector3(-34, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(62, 0, 0), "knee_r": Vector3(-62, 0, 0)}],
		[1.2, "lin", {"torso": Vector3(-28, 34, 0), "arm_r": Vector3(80, 26, 0)}],
	],
	# Entrada: de joelho em terra, apoiado na espada; ergue a cabeça e se levanta.
	"summoned": [
		[0.0, "lin", {"torso": Vector3(-34, 0, 0), "head": Vector3(-28, 0, 0), "arm_r": Vector3(70, 14, 0), "elbow_r": Vector3(24, 0, 0), "sword": Vector3(-254, 0, 0), "arm_l": Vector3(62, -36, 0), "elbow_l": Vector3(46, 0, 0),
			"leg_l": Vector3(82, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0), "root": Vector3.ZERO}],
		[0.6, "io", {"torso": Vector3(-32, 0, 0), "head": Vector3(22, 0, 0), "sword": Vector3(-254, 0, 0), "leg_l": Vector3(82, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[1.15, "io", {"torso": Vector3(-14, -8, 0), "head": Vector3(10, 6, 0), "arm_r": Vector3(50, 4, 0), "elbow_r": Vector3(40, 0, 0), "sword": Vector3(-160, 0, 0), "arm_l": Vector3(10, 0, -18), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-42, 0, 0), "leg_r": Vector3(-12, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[1.6, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(2, 0, 0), "arm_r": Vector3(20, 0, 10), "elbow_r": Vector3(40, 0, 0), "sword": Vector3(-110, 0, 0),
			"leg_l": Vector3(14, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(-4, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
	],
	# As quedas do ghoul comum, com a espada deitada ao lado do corpo.
	"down": [
		[0.16, "out", {"torso": Vector3(20, 0, 0), "root": Vector3(18, 0, 0), "arm_l": Vector3(90, 0, -50), "arm_r": Vector3(70, 0, 50), "head": Vector3(20, 0, 0)}],
		[0.48, "in", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.18, -0.7), "torso": Vector3(4, 0, 0), "head": Vector3(0, 0, 14), "arm_l": Vector3(8, 0, -66), "arm_r": Vector3(0, 0, 52), "sword": Vector3(-184, 0, 0),
			"elbow_l": Vector3(14, 0, 0), "elbow_r": Vector3(6, 0, 0), "leg_l": Vector3(14, 0, -6), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(4, 0, 8), "knee_r": Vector3(-8, 0, 0)}],
	],
	"staked": [
		[0.08, "out", {"head": Vector3(40, 0, 0), "arm_l": Vector3(80, 0, -40), "elbow_l": Vector3(50, 0, 0)}],
		[0.5, "io", {"head": Vector3(-10, 0, 20), "arm_l": Vector3(8, 0, -60), "elbow_l": Vector3(10, 0, 0)}],
	],
	"staked_kneeling": [
		[0.1, "out", {"torso": Vector3(18, 0, 0), "head": Vector3(44, 0, 0), "arm_l": Vector3(40, 0, -60), "arm_r": Vector3(30, 0, 40), "elbow_l": Vector3(40, 0, 0), "elbow_r": Vector3(30, 0, 0), "sword": Vector3(-130, 0, 0), "root": Vector3.ZERO}],
		[0.6, "io", {"torso": Vector3(8, 6, 0), "head": Vector3(30, 0, 12), "arm_l": Vector3(8, 0, -20), "arm_r": Vector3(8, 0, 24), "root": Vector3(4, 0, 0),
			"pos": Vector3(0, -0.44, 0), "knee_l": Vector3(-98, 0, 0), "knee_r": Vector3(-98, 0, 0), "leg_l": Vector3(8, 0, 0), "leg_r": Vector3(8, 0, 0)}],
		[1.05, "in", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.18, -0.7), "torso": Vector3(4, 0, 0), "head": Vector3(-6, 0, 24), "arm_l": Vector3(8, 0, -66), "arm_r": Vector3(0, 0, 52), "sword": Vector3(-184, 0, 0),
			"elbow_l": Vector3(14, 0, 0), "elbow_r": Vector3(6, 0, 0), "leg_l": Vector3(20, 0, -8), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(4, 0, 10), "knee_r": Vector3(-10, 0, 0)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
