class_name LobisomemMoves
## Golpes do lobisomem, primeiro chefe. Mesmo formato de GhoulMoves.

const ATTACKS := {
	# Três garras: direita, esquerda e as duas juntas.
	"claws": {
		"hits": [[0.52, 0.62], [0.9, 1.0], [1.42, 1.54]], "track": [[0.0, 0.42], [0.62, 0.8], [1.0, 1.28]],
		"moves": [[0.42, 0.58, 7.0], [0.8, 0.96, 7.0], [1.28, 1.48, 9.0]], "total": 2.2,
		"damage": 18.0, "reach": 2.9, "arc": 130.0, "push": 5.0, "parryable": true, "sound": "lobisomem_rosnado",
	},
	"swipe": {
		"hits": [[0.56, 0.68]], "track": [[0.0, 0.44]], "moves": [[0.44, 0.62, 9.0]], "total": 1.15,
		"damage": 24.0, "reach": 3.0, "arc": 150.0, "push": 8.0, "parryable": true, "sound": "lobisomem_rosnado",
	},
	# Salto longo, com as garras à frente.
	"pounce": {
		"hits": [[0.95, 1.3]], "track": [[0.0, 0.78]], "moves": [[0.82, 1.28, 17.0]], "total": 2.1,
		"damage": 34.0, "reach": 1.9, "arc": 200.0, "push": 13.0, "parryable": false, "sound": "lobisomem_grito",
	},
	# Corre de quatro e termina com uma garra.
	"charge": {
		"hits": [[0.7, 1.45], [1.62, 1.76]], "track": [[0.0, 0.7]], "moves": [[0.62, 1.5, 12.5], [1.5, 1.7, 7.0]], "total": 2.5,
		"damage": 26.0, "reach": 2.2, "arc": 120.0, "push": 12.0, "parryable": false, "sound": "lobisomem_grito",
	},
	# Impacto no chão, em volta dele inteiro.
	"slam": {
		"hits": [[1.0, 1.14]], "track": [[0.0, 0.7]], "moves": [[0.86, 1.0, 4.0]], "total": 2.0,
		"damage": 38.0, "reach": 3.6, "arc": 360.0, "push": 14.0, "parryable": false, "sound": "lobisomem_grito",
	},
}

const SWIPE := [
	[0.34, "out", {"torso": Vector3(-10, -58, 0), "head": Vector3(18, 44, 0), "arm_r": Vector3(120, -66, 0), "elbow_r": Vector3(56, 0, 0),
		"arm_l": Vector3(54, 0, -24), "elbow_l": Vector3(50, 0, 0), "jaw": Vector3(-14, 0, 0),
		"leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-26, 0, 0)}],
	[0.5, "lin", {"torso": Vector3(-8, -64, 0), "arm_r": Vector3(126, -72, 0)}],
	[0.66, "io", {"torso": Vector3(-46, 54, 0), "head": Vector3(36, -36, 0), "arm_r": Vector3(62, 54, 0), "elbow_r": Vector3(8, 0, 0),
		"arm_l": Vector3(-30, 0, -40), "jaw": Vector3(-46, 0, 0),
		"leg_l": Vector3(-18, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(56, 0, 0), "knee_r": Vector3(-56, 0, 0)}],
	[0.95, "out", {"torso": Vector3(-50, 62, 0), "arm_r": Vector3(54, 62, 0)}],
]

const CLIPS := {
	"swipe": SWIPE,
	"claws": [
		[0.3, "out", {"torso": Vector3(-10, -56, 0), "head": Vector3(18, 42, 0), "arm_r": Vector3(120, -64, 0), "elbow_r": Vector3(54, 0, 0),
			"arm_l": Vector3(54, 0, -24), "elbow_l": Vector3(50, 0, 0), "jaw": Vector3(-16, 0, 0),
			"leg_l": Vector3(38, 0, 0), "knee_l": Vector3(-42, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-26, 0, 0)}],
		[0.44, "lin", {"torso": Vector3(-8, -62, 0)}],
		[0.6, "io", {"torso": Vector3(-40, 50, 0), "head": Vector3(34, -36, 0), "arm_r": Vector3(62, 52, 0), "elbow_r": Vector3(8, 0, 0),
			"arm_l": Vector3(112, 50, 0), "elbow_l": Vector3(56, 0, 0), "jaw": Vector3(-44, 0, 0),
			"leg_l": Vector3(-16, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(50, 0, 0), "knee_r": Vector3(-52, 0, 0)}],
		[0.8, "out", {"torso": Vector3(-22, 62, 0), "arm_l": Vector3(122, 64, 0), "arm_r": Vector3(40, 30, 10)}],
		[0.98, "io", {"torso": Vector3(-42, -50, 0), "head": Vector3(34, 36, 0), "arm_l": Vector3(62, -52, 0), "elbow_l": Vector3(8, 0, 0),
			"arm_r": Vector3(40, 0, 30), "elbow_r": Vector3(40, 0, 0),
			"leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-30, 0, 0), "leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-52, 0, 0)}],
		[1.28, "out", {"torso": Vector3(16, 0, 0), "head": Vector3(0, 0, 0), "arm_l": Vector3(150, 0, -46), "arm_r": Vector3(150, 0, 46),
			"elbow_l": Vector3(50, 0, 0), "elbow_r": Vector3(50, 0, 0), "jaw": Vector3(-50, 0, 0),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-16, 0, 0)}],
		[1.5, "in", {"torso": Vector3(-60, 0, 0), "head": Vector3(46, 0, 0), "arm_l": Vector3(48, -30, 0), "arm_r": Vector3(48, 30, 0),
			"elbow_l": Vector3(14, 0, 0), "elbow_r": Vector3(14, 0, 0),
			"leg_l": Vector3(54, 0, 0), "knee_l": Vector3(-60, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[1.9, "out", {"torso": Vector3(-62, 0, 0), "jaw": Vector3(-20, 0, 0)}],
	],
	"pounce": [
		[0.45, "out", {"torso": Vector3(-64, 0, 0), "head": Vector3(56, 0, 0), "jaw": Vector3(-18, 0, 0), "root": Vector3.ZERO,
			"arm_l": Vector3(70, 0, -18), "arm_r": Vector3(70, 0, 18), "elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(20, 0, 0),
			"leg_l": Vector3(78, 0, 0), "knee_l": Vector3(-104, 0, 0), "leg_r": Vector3(44, 0, 0), "knee_r": Vector3(-104, 0, 0), "pos": Vector3.ZERO}],
		[0.8, "lin", {"torso": Vector3(-70, 0, 0), "pos": Vector3(0, 0, 0.18)}],
		[1.02, "out", {"pos": Vector3(0, 1.0, 0), "root": Vector3(-30, 0, 0), "torso": Vector3(-6, 0, 0), "head": Vector3(34, 0, 0), "jaw": Vector3(-55, 0, 0),
			"arm_l": Vector3(148, 0, -24), "arm_r": Vector3(148, 0, 24), "elbow_l": Vector3(26, 0, 0), "elbow_r": Vector3(26, 0, 0),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(-38, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[1.28, "in", {"pos": Vector3.ZERO, "root": Vector3.ZERO, "torso": Vector3(-66, 0, 0), "head": Vector3(50, 0, 0),
			"arm_l": Vector3(56, 0, -10), "arm_r": Vector3(56, 0, 10), "elbow_l": Vector3(10, 0, 0), "elbow_r": Vector3(10, 0, 0),
			"leg_l": Vector3(80, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(24, 0, 0), "knee_r": Vector3(-92, 0, 0)}],
		[1.8, "lin", {"torso": Vector3(-62, 0, 0), "jaw": Vector3(-24, 0, 0)}],
	],
	"charge": [
		[0.4, "out", {"torso": Vector3(-72, 0, 0), "head": Vector3(62, 0, 0), "jaw": Vector3(-12, 0, 0),
			"arm_l": Vector3(84, 0, -8), "arm_r": Vector3(40, 0, 8), "elbow_l": Vector3(8, 0, 0), "elbow_r": Vector3(30, 0, 0),
			"leg_l": Vector3(70, 0, 0), "knee_l": Vector3(-92, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-84, 0, 0)}],
		[0.62, "lin", {"torso": Vector3(-78, 0, 0)}],
		# Galope: recolhe e estende, duas vezes.
		[0.8, "io", {"torso": Vector3(-64, 0, 0), "head": Vector3(56, 0, 0), "jaw": Vector3(-50, 0, 0), "arm_l": Vector3(140, 0, -6), "arm_r": Vector3(128, 0, 6),
			"elbow_l": Vector3(10, 0, 0), "elbow_r": Vector3(10, 0, 0), "leg_l": Vector3(-36, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[1.0, "io", {"torso": Vector3(-84, 0, 0), "arm_l": Vector3(40, 0, -6), "arm_r": Vector3(54, 0, 6),
			"leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-84, 0, 0), "leg_r": Vector3(70, 0, 0), "knee_r": Vector3(-84, 0, 0)}],
		[1.2, "io", {"torso": Vector3(-64, 0, 0), "arm_l": Vector3(128, 0, -6), "arm_r": Vector3(140, 0, 6),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-36, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[1.5, "io", {"torso": Vector3(-26, -56, 0), "head": Vector3(26, 42, 0), "arm_r": Vector3(118, -64, 0), "elbow_r": Vector3(50, 0, 0), "arm_l": Vector3(50, 0, -20),
			"leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-26, 0, 0)}],
		[1.74, "io", {"torso": Vector3(-50, 54, 0), "head": Vector3(38, -36, 0), "arm_r": Vector3(60, 54, 0), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(-30, 0, -40),
			"leg_l": Vector3(-18, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(56, 0, 0), "knee_r": Vector3(-56, 0, 0)}],
		[2.2, "out", {"torso": Vector3(-54, 60, 0), "jaw": Vector3(-22, 0, 0)}],
	],
	"slam": [
		[0.55, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(6, 0, 0), "jaw": Vector3(-52, 0, 0), "arm_l": Vector3(172, 0, -24), "arm_r": Vector3(172, 0, 24),
			"elbow_l": Vector3(40, 0, 0), "elbow_r": Vector3(40, 0, 0), "leg_l": Vector3(14, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-10, 0, 0), "pos": Vector3.ZERO}],
		[0.84, "out", {"torso": Vector3(26, 0, 0), "pos": Vector3(0, 0.35, 0)}],
		[1.02, "in", {"torso": Vector3(-86, 0, 0), "head": Vector3(64, 0, 0), "arm_l": Vector3(74, 0, -14), "arm_r": Vector3(74, 0, 14), "elbow_l": Vector3(4, 0, 0), "elbow_r": Vector3(4, 0, 0),
			"pos": Vector3.ZERO, "leg_l": Vector3(70, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-90, 0, 0)}],
		[1.6, "lin", {"torso": Vector3(-82, 0, 0), "jaw": Vector3(-20, 0, 0)}],
	],
	# Uivo de entrada e de mudança de fase.
	"howl": [
		[0.4, "out", {"torso": Vector3(-46, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(-8, 0, 0), "arm_l": Vector3(30, 0, -16), "arm_r": Vector3(30, 0, 16),
			"elbow_l": Vector3(70, 0, 0), "elbow_r": Vector3(70, 0, 0), "leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-46, 0, 0)}],
		[0.8, "io", {"torso": Vector3(24, 0, 0), "head": Vector3(52, 0, 0), "jaw": Vector3(-46, 0, 0), "arm_l": Vector3(-20, 0, -58), "arm_r": Vector3(-20, 0, 58),
			"elbow_l": Vector3(50, 0, 0), "elbow_r": Vector3(50, 0, 0), "leg_l": Vector3(16, 0, -6), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(8, 0, 6), "knee_r": Vector3(-20, 0, 0)}],
		[2.0, "lin", {"torso": Vector3(28, 0, 0), "head": Vector3(56, 0, 0), "jaw": Vector3(-52, 0, 0)}],
		[2.4, "io", {"torso": Vector3(-30, 0, 0), "head": Vector3(28, 0, 0), "jaw": Vector3(-10, 0, 0)}],
	],
	# Salto para trás, para sair de perto.
	"hop": [
		[0.12, "out", {"pos": Vector3(0, 0.35, 0), "torso": Vector3(-30, 0, 0), "head": Vector3(34, 0, 0), "jaw": Vector3(-44, 0, 0), "arm_l": Vector3(80, 0, -44), "arm_r": Vector3(80, 0, 44),
			"leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(10, 0, 0), "knee_r": Vector3(-50, 0, 0)}],
		[0.34, "in", {"pos": Vector3.ZERO, "torso": Vector3(-62, 0, 0), "head": Vector3(52, 0, 0), "arm_l": Vector3(60, 0, -16), "arm_r": Vector3(60, 0, 16),
			"leg_l": Vector3(70, 0, 0), "knee_l": Vector3(-90, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[0.45, "io", {"torso": Vector3(-50, 0, 0)}],
	],
	"flinch": [
		[0.07, "out", {"torso": Vector3(4, 26, 0), "head": Vector3(34, 20, 0), "jaw": Vector3(-40, 0, 0), "arm_l": Vector3(20, 0, -46), "arm_r": Vector3(10, 0, 46)}],
		[0.4, "io", {"torso": Vector3(-32, 0, 0), "head": Vector3(28, 0, 0), "jaw": Vector3(-12, 0, 0)}],
	],
	"parried": [
		[0.12, "out", {"torso": Vector3(24, -34, 0), "head": Vector3(36, 0, 0), "jaw": Vector3(-44, 0, 0), "arm_r": Vector3(146, -50, 40), "arm_l": Vector3(70, 0, -66),
			"leg_l": Vector3(-26, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(26, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.9, "lin", {"torso": Vector3(14, -26, 0), "arm_r": Vector3(108, -40, 40)}],
		[1.2, "io", {"torso": Vector3(-32, 0, 0), "arm_r": Vector3(40, 0, 14)}],
	],
	# Ajoelhado e apoiado em um braço, com a postura quebrada.
	"broken": [
		[0.35, "in", {"torso": Vector3(-58, 14, 0), "head": Vector3(10, 0, 10), "jaw": Vector3(-26, 0, 0), "arm_r": Vector3(64, 0, 8), "elbow_r": Vector3(0, 0, 0), "arm_l": Vector3(40, -30, 0), "elbow_l": Vector3(70, 0, 0),
			"leg_l": Vector3(74, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(0, 0, 0), "knee_r": Vector3(-96, 0, 0), "root": Vector3.ZERO}],
		[3.0, "lin", {"torso": Vector3(-52, 14, 0), "head": Vector3(4, 0, -8)}],
	],
	# Cambaleia, cai de joelhos e tomba para a frente.
	"death": [
		[0.3, "out", {"torso": Vector3(24, 20, 0), "head": Vector3(40, 0, 0), "jaw": Vector3(-50, 0, 0), "arm_l": Vector3(60, 0, -60), "arm_r": Vector3(60, 0, 60), "root": Vector3.ZERO}],
		[1.0, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(30, 0, 0), "arm_l": Vector3(20, 0, -14), "arm_r": Vector3(20, 0, 14),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[1.3, "lin", {"torso": Vector3(-26, 0, 0), "root": Vector3.ZERO, "pos": Vector3.ZERO}],
		[1.8, "in", {"root": Vector3(-88, 0, 0), "pos": Vector3(0, 0.22, 0.8), "torso": Vector3(-4, 8, 0), "head": Vector3(20, 40, 0), "jaw": Vector3(-20, 0, 0),
			"arm_l": Vector3(130, 0, -36), "arm_r": Vector3(70, 0, 30), "knee_l": Vector3(-16, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
	],
}
