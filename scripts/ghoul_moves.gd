class_name GhoulMoves
## Golpes e animações do ghoul comum. Tempos em segundos.
## hits = lista de [início, fim]; track = até quando ele ainda gira para o alvo;
## moves = lista de [início, fim, velocidade] para a frente.

const ATTACKS := {
	"swipe": {
		"hits": [[0.59, 0.69]], "track": [[0.0, 0.46]], "moves": [[0.48, 0.64, 7.0]], "total": 1.0,
		"damage": 18.0, "reach": 2.0, "arc": 120.0, "push": 6.0, "parryable": true,
		"sound": "ghoul_rosnado",
	},
	"double": {
		"hits": [[0.54, 0.63], [1.03, 1.13]], "track": [[0.0, 0.42], [0.62, 0.9]],
		"moves": [[0.42, 0.58, 6.0], [0.92, 1.08, 7.5]], "total": 1.42,
		"damage": 14.0, "reach": 2.0, "arc": 120.0, "push": 4.0, "parryable": true,
		"sound": "ghoul_rosnado",
	},
	# Salto: não pode ser aparado, só esquivado.
	"leap": {
		"hits": [[0.84, 1.14]], "track": [[0.0, 0.66]], "moves": [[0.72, 1.12, 13.0]], "total": 1.55,
		"damage": 28.0, "reach": 1.35, "arc": 200.0, "push": 10.0, "parryable": false,
		"sound": "ghoul_grito",
	},
}

const CLIPS := {
	"swipe": [
		[0.34, "out", {"torso": Vector3(-14, -48, 0), "head": Vector3(14, 30, 0), "arm_r": Vector3(128, -58, 0), "elbow_r": Vector3(50, 0, 0),
			"arm_l": Vector3(48, 0, -20), "pos": Vector3(0, 0.0, 0), "leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-40, 0, 0),
			"leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[0.52, "lin", {"torso": Vector3(-10, -56, 0), "arm_r": Vector3(134, -66, 0)}],
		[0.67, "io", {"torso": Vector3(-48, 48, 0), "head": Vector3(34, -30, 0), "arm_r": Vector3(64, 56, 0), "elbow_r": Vector3(6, 0, 0),
			"arm_l": Vector3(-20, 0, -30), "pos": Vector3(0, -0.2, 0), "leg_l": Vector3(-12, 0, 0), "knee_l": Vector3(-30, 0, 0),
			"leg_r": Vector3(52, 0, 0), "knee_r": Vector3(-52, 0, 0)}],
		[0.95, "out", {"torso": Vector3(-54, 54, 0), "arm_r": Vector3(54, 62, 0)}],
	],
	"double": [
		[0.32, "out", {"torso": Vector3(-14, 48, 0), "head": Vector3(14, -30, 0), "arm_l": Vector3(128, 58, 0), "elbow_l": Vector3(50, 0, 0),
			"arm_r": Vector3(48, 0, 20), "leg_r": Vector3(36, 0, 0), "knee_r": Vector3(-40, 0, 0), "leg_l": Vector3(-10, 0, 0), "knee_l": Vector3(-24, 0, 0)}],
		[0.47, "lin", {"torso": Vector3(-10, 54, 0), "arm_l": Vector3(134, 64, 0), "arm_r": Vector3(50, 0, 20)}],
		[0.61, "io", {"torso": Vector3(-44, -48, 0), "head": Vector3(32, 30, 0), "arm_l": Vector3(64, -56, 0), "elbow_l": Vector3(6, 0, 0),
			"arm_r": Vector3(122, -50, 0), "elbow_r": Vector3(50, 0, 0), "pos": Vector3(0, -0.16, 0),
			"leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-12, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[0.95, "out", {"torso": Vector3(-10, -56, 0), "arm_r": Vector3(136, -66, 0), "arm_l": Vector3(20, 0, -20), "pos": Vector3(0, 0, 0)}],
		[1.12, "io", {"torso": Vector3(-50, 48, 0), "head": Vector3(34, -30, 0), "arm_r": Vector3(64, 56, 0), "elbow_r": Vector3(6, 0, 0),
			"pos": Vector3(0, -0.2, 0), "leg_l": Vector3(-12, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(52, 0, 0), "knee_r": Vector3(-52, 0, 0)}],
		[1.4, "out", {"torso": Vector3(-56, 54, 0)}],
	],
	"leap": [
		[0.35, "out", {"torso": Vector3(-62, 0, 0), "head": Vector3(60, 0, 0), "pos": Vector3(0, -0.42, 0), "arm_l": Vector3(-38, 0, -34), "arm_r": Vector3(-38, 0, 34),
			"elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(20, 0, 0), "leg_l": Vector3(74, 0, 0), "knee_l": Vector3(-112, 0, 0),
			"leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-112, 0, 0), "root": Vector3.ZERO}],
		[0.7, "lin", {"pos": Vector3(0, -0.5, 0.12), "torso": Vector3(-66, 0, 0)}],
		[0.9, "out", {"pos": Vector3(0, 0.75, 0), "root": Vector3(-28, 0, 0), "torso": Vector3(-8, 0, 0), "head": Vector3(24, 0, 0),
			"arm_l": Vector3(156, 0, -26), "arm_r": Vector3(156, 0, 26), "leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-34, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[1.12, "in", {"pos": Vector3(0, -0.4, 0), "root": Vector3.ZERO, "torso": Vector3(-64, 0, 0), "head": Vector3(50, 0, 0),
			"arm_l": Vector3(44, 0, -8), "arm_r": Vector3(44, 0, 8), "leg_l": Vector3(78, 0, 0), "knee_l": Vector3(-100, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[1.6, "lin", {"pos": Vector3(0, -0.36, 0)}],
	],
	"flinch": [
		[0.07, "out", {"torso": Vector3(14, 30, 0), "head": Vector3(30, 20, 0), "arm_l": Vector3(20, 0, -50), "arm_r": Vector3(10, 0, 50), "pos": Vector3(0, -0.06, 0),
			"leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(24, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.4, "io", {"torso": Vector3(-30, 0, 0), "head": Vector3(28, 0, 0)}],
	],
	# Braço jogado para trás pelo aparar.
	"parried": [
		[0.1, "out", {"torso": Vector3(28, -34, 0), "head": Vector3(36, 0, 0), "arm_r": Vector3(150, -50, 40), "arm_l": Vector3(70, 0, -70), "pos": Vector3(0, -0.04, 0.1),
			"leg_l": Vector3(-26, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(26, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(18, -26, 0), "arm_r": Vector3(110, -40, 40)}],
		[1.1, "io", {"torso": Vector3(-30, 0, 0)}],
	],
	"hop": [
		[0.1, "out", {"pos": Vector3(0, 0.2, 0), "torso": Vector3(-20, 0, 0), "arm_l": Vector3(70, 0, -40), "arm_r": Vector3(70, 0, 40)}],
		[0.32, "in", {"pos": Vector3(0, -0.28, 0), "torso": Vector3(-50, 0, 0)}],
		[0.45, "io", {"pos": Vector3(0, -0.1, 0)}],
	],
	# Ajoelhado, com a postura quebrada.
	"broken": [
		[0.3, "in", {"pos": Vector3(0, -0.44, 0), "torso": Vector3(-26, 0, 0), "head": Vector3(-26, 0, 10), "arm_l": Vector3(20, 0, -14), "arm_r": Vector3(20, 0, 14),
			"elbow_l": Vector3(10, 0, 0), "elbow_r": Vector3(10, 0, 0), "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(8, 0, 0), "knee_r": Vector3(-98, 0, 0), "root": Vector3.ZERO}],
		[3.0, "lin", {"torso": Vector3(-20, 6, 0), "head": Vector3(-20, 0, -10)}],
	],
	# Caído de costas.
	"down": [
		[0.16, "out", {"torso": Vector3(20, 0, 0), "root": Vector3(18, 0, 0), "arm_l": Vector3(90, 0, -50), "arm_r": Vector3(90, 0, 50), "head": Vector3(20, 0, 0)}],
		[0.48, "in", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.16, -0.7), "torso": Vector3(4, 0, 0), "head": Vector3(0, 0, 14), "arm_l": Vector3(10, 0, -76), "arm_r": Vector3(24, 0, 64),
			"elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(40, 0, 0), "leg_l": Vector3(14, 0, -6), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(4, 0, 8), "knee_r": Vector3(-8, 0, 0)}],
	],
	"rise": [
		[0.5, "io", {"root": Vector3(20, 0, 0), "pos": Vector3(0, -0.4, -0.2), "torso": Vector3(-60, 0, 0), "head": Vector3(20, 0, 0), "arm_l": Vector3(30, 0, -20), "arm_r": Vector3(30, 0, 20),
			"leg_l": Vector3(60, 0, 0), "knee_l": Vector3(-110, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-100, 0, 0)}],
		[0.95, "io", {"root": Vector3.ZERO, "pos": Vector3(0, -0.1, 0), "torso": Vector3(-10, 0, 0), "head": Vector3(40, 0, 0), "arm_l": Vector3(20, 0, -60), "arm_r": Vector3(20, 0, 60),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
	],
	# Estaca com ele ajoelhado: arqueia, treme e tomba de costas.
	"staked_kneeling": [
		[0.1, "out", {"torso": Vector3(18, 0, 0), "head": Vector3(44, 0, 0), "arm_l": Vector3(40, 0, -60), "arm_r": Vector3(40, 0, 60), "elbow_l": Vector3(40, 0, 0), "elbow_r": Vector3(40, 0, 0), "root": Vector3.ZERO}],
		[0.6, "io", {"torso": Vector3(8, 6, 0), "head": Vector3(30, 0, 12), "arm_l": Vector3(8, 0, -20), "arm_r": Vector3(8, 0, 24), "root": Vector3(4, 0, 0),
			"pos": Vector3(0, -0.44, 0), "knee_l": Vector3(-98, 0, 0), "knee_r": Vector3(-98, 0, 0), "leg_l": Vector3(8, 0, 0), "leg_r": Vector3(8, 0, 0)}],
		[1.05, "in", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.16, -0.7), "torso": Vector3(4, 0, 0), "head": Vector3(-6, 0, 24), "arm_l": Vector3(10, 0, -74), "arm_r": Vector3(30, 0, 58),
			"elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(44, 0, 0), "leg_l": Vector3(20, 0, -8), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(4, 0, 10), "knee_r": Vector3(-10, 0, 0)}],
	],
	"staked": [
		[0.08, "out", {"head": Vector3(40, 0, 0), "arm_l": Vector3(80, 0, -40), "arm_r": Vector3(80, 0, 40), "elbow_l": Vector3(50, 0, 0), "elbow_r": Vector3(50, 0, 0)}],
		[0.5, "io", {"head": Vector3(-10, 0, 20), "arm_l": Vector3(10, 0, -70), "arm_r": Vector3(10, 0, 70)}],
	],
}

## Na luz da cruz: braços cruzados diante do rosto, que se vira, e tremor. As pernas seguem o passo de costas.
static var COWER := cowering({"torso": Vector3(-8, 20, 0), "head": Vector3(-14, -26, 8), "arm_r": Vector3(98, 30, 0), "elbow_r": Vector3(92, 0, 0),
	"arm_l": Vector3(86, -34, 0), "elbow_l": Vector3(104, 0, 0)})


## Um clipe que chega depressa à pose e treme nela pelo tempo da luz.
static func cowering(pose: Dictionary) -> Array:
	var clip := [[0.18, "out", pose]]
	for i in 24:
		var shaken := {}
		for joint: String in pose:
			var by := 3.0 if i % 2 else -3.0
			shaken[joint] = pose[joint] + (Vector3(by, 0, 0) if joint.begins_with("arm") or joint == "head" else Vector3.ZERO)
		clip.append([0.18 + 0.14 * (i + 1), "io", shaken])
	return clip
