class_name MatriarcaMoves
## Golpes da Matriarca. Mesmo formato de GhoulMoves, mas ela não sai do lugar: a mão cai em `target`,
## que a luta escreve em matriarca_model.gd. Lá estão as juntas e os canais a mais (reach, hold, mark).
## "reach" aqui embaixo, em ATTACKS, é o raio em volta do alvo.

const ATTACKS := {
	"slam_r": {
		"hits": [[0.95, 1.08]], "track": [[0.0, 0.74]], "moves": [], "total": 1.8,
		"damage": 24.0, "reach": 1.8, "arc": 360.0, "push": 9.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	"slam_l": {
		"hits": [[0.95, 1.08]], "track": [[0.0, 0.74]], "moves": [], "total": 1.8,
		"damage": 24.0, "reach": 1.8, "arc": 360.0, "push": 9.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	# A mão direita raspa o piso de uma ponta à outra, na distância do alvo. "reach" é quanto passa dela.
	"sweep": {
		"hits": [[1.0, 1.3]], "track": [[0.0, 0.7]], "moves": [], "total": 2.0,
		"damage": 20.0, "reach": 0.9, "arc": 360.0, "push": 10.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	# As duas mãos ao mesmo tempo: o tremor se espalha e, na segunda fase, corre pela ponte (GroundWave).
	"crush": {
		"hits": [[1.38, 1.5]], "track": [[0.0, 1.0]], "moves": [], "total": 2.6,
		"damage": 32.0, "reach": 3.4, "arc": 360.0, "push": 14.0, "parryable": false, "sound": "matriarca_rosnado",
	},
	"grab": {
		"hits": [[1.1, 1.25]], "track": [[0.0, 0.9]], "moves": [], "total": 2.2,
		"damage": 34.0, "reach": 1.7, "arc": 360.0, "push": 6.0, "parryable": false, "sound": "matriarca_rosnado",
	},
	# A praga sobe em arco e cai em círculos marcados (PlagueGlob). A boca em si não acerta ninguém.
	"spit": {
		"hits": [[0.95, 1.0]], "track": [[0.0, 0.8]], "moves": [], "total": 1.8,
		"damage": 0.0, "reach": 0.0, "arc": 360.0, "push": 0.0, "parryable": true, "sound": "matriarca_rosnado",
	},
}

const OWN_CLIPS := {
	"slam_r": [
		[0.55, "out", {"torso": Vector3(-14, -22, 4), "neck": Vector3(-14, 12, 0), "head": Vector3(8, 8, 0), "jaw": Vector3(26, 0, 0), "arm_r": Vector3(166, 0, 30), "elbow_r": Vector3(50, 0, 0),
			"arm_l": Vector3(50, 0, -62), "elbow_l": Vector3(70, 0, 30), "reach": Vector3.ZERO, "hold": Vector3(1, 1, 0)}],
		[0.8, "lin", {"torso": Vector3(-10, -26, 4), "arm_r": Vector3(174, 0, 30), "elbow_r": Vector3(44, 0, 0), "reach": Vector3.ZERO, "jaw": Vector3(30, 0, 0)}],
		[1.0, "in", {"torso": Vector3(-50, 10, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(30, 0, 0), "jaw": Vector3(40, 0, 0), "arm_r": Vector3(100, 0, 8), "elbow_r": Vector3(6, 0, 0), "reach": Vector3(1, 0, 0)}],
		[1.55, "lin", {"torso": Vector3(-52, 10, 0), "jaw": Vector3(16, 0, 0), "arm_r": Vector3(96, 0, 12), "elbow_r": Vector3(10, 0, 0), "reach": Vector3(1, 0, 0)}],
		[1.8, "io", {"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "reach": Vector3.ZERO}],
	],
	"sweep": [
		[0.6, "out", {"torso": Vector3(-36, -40, 0), "neck": Vector3(-10, 24, 0), "head": Vector3(20, 16, 0), "jaw": Vector3(26, 0, 0), "arm_r": Vector3(50, 0, 96), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(70, 0, -40), "elbow_l": Vector3(80, 0, 0),
			"mark": Vector3(6.5, 1.6, 0), "reach": Vector3(0.6, 0, 0)}],
		[0.9, "io", {"torso": Vector3(-44, -46, 0), "mark": Vector3(6.5, 0, 0), "reach": Vector3(1, 0, 0), "jaw": Vector3(34, 0, 0)}],
		[1.0, "in", {"mark": Vector3(4.6, 0, 0), "reach": Vector3(1, 0, 0)}],
		[1.3, "lin", {"torso": Vector3(-50, 34, 0), "neck": Vector3(-8, -14, 0), "head": Vector3(28, -12, 0), "jaw": Vector3(42, 0, 0), "arm_l": Vector3(50, 0, -84), "elbow_l": Vector3(50, 0, 0), "mark": Vector3(-5.5, 0, 0), "reach": Vector3(1, 0, 0)}],
		[1.55, "out", {"torso": Vector3(-46, 42, 0), "jaw": Vector3(14, 0, 0), "arm_r": Vector3(90, 40, 0), "elbow_r": Vector3(10, 0, 0), "mark": Vector3(-6.5, 0.8, 0), "reach": Vector3(0.9, 0, 0)}],
		[2.0, "io", {"torso": Vector3(-20, 2, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30), "mark": Vector3(-6.5, 2, 0), "reach": Vector3.ZERO}],
	],
	"crush": [
		[0.8, "io", {"torso": Vector3(2, 0, 0), "neck": Vector3(0, 0, 0), "head": Vector3(16, 0, 0), "jaw": Vector3(44, 0, 0), "arm_r": Vector3(160, 0, 34), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(160, 0, -34), "elbow_l": Vector3(40, 0, 0),
			"mark": Vector3(1.5, 0, 0), "reach": Vector3.ZERO}],
		[1.2, "lin", {"torso": Vector3(8, 0, 0), "jaw": Vector3(54, 0, 0), "arm_r": Vector3(172, 0, 34), "elbow_r": Vector3(34, 0, 0), "arm_l": Vector3(172, 0, -34), "elbow_l": Vector3(34, 0, 0), "reach": Vector3.ZERO}],
		[1.4, "in", {"torso": Vector3(-54, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(34, 0, 0), "jaw": Vector3(36, 0, 0), "arm_r": Vector3(96, 0, 16), "elbow_r": Vector3(6, 0, 0), "arm_l": Vector3(96, 0, -16), "elbow_l": Vector3(6, 0, 0),
			"mark": Vector3(1.5, 0, 0), "reach": Vector3(1, 1, 0)}],
		[2.15, "lin", {"torso": Vector3(-57, 0, 0), "head": Vector3(28, 0, 0), "jaw": Vector3(14, 0, 0), "arm_r": Vector3(94, 0, 16), "arm_l": Vector3(94, 0, -16), "mark": Vector3(1.5, 0, 0), "reach": Vector3(1, 1, 0)}],
		[2.6, "io", {"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30), "reach": Vector3.ZERO}],
	],
	"grab": [
		[0.7, "out", {"torso": Vector3(-24, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(48, 0, 0), "arm_r": Vector3(70, 0, 96), "elbow_r": Vector3(20, 0, -20), "arm_l": Vector3(70, 0, -96), "elbow_l": Vector3(20, 0, 20),
			"mark": Vector3(4.5, 1.2, 0), "reach": Vector3(0.5, 0.5, 0)}],
		[0.95, "io", {"torso": Vector3(-30, 0, 0), "mark": Vector3(4.5, 0.2, 0), "reach": Vector3(1, 1, 0)}],
		[1.14, "in", {"torso": Vector3(-52, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(36, 0, 0), "jaw": Vector3(52, 0, 0), "arm_r": Vector3(96, 0, 6), "elbow_r": Vector3(10, 0, 0), "arm_l": Vector3(96, 0, -6), "elbow_l": Vector3(10, 0, 0),
			"mark": Vector3(0.9, 0.2, 0), "reach": Vector3(1, 1, 0)}],
		[1.35, "lin", {"mark": Vector3(0.9, 0.3, 0), "reach": Vector3(1, 1, 0)}],
		# Puxa o que pegou para a boca.
		[1.75, "io", {"torso": Vector3(-30, 0, 0), "head": Vector3(4, 0, 0), "arm_r": Vector3(72, 0, 10), "elbow_r": Vector3(96, 0, -26), "arm_l": Vector3(72, 0, -10), "elbow_l": Vector3(96, 0, 26), "jaw": Vector3(54, 0, 0), "reach": Vector3.ZERO}],
		[1.9, "in", {"jaw": Vector3(2, 0, 0)}],
		[2.2, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(12, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30)}],
	],
	# A boca aponta para cima; a praga sai em 0,95.
	"spit": [
		[0.7, "io", {"torso": Vector3(-44, 0, 0), "neck": Vector3(-24, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(4, 0, 0), "arm_r": Vector3(70, 0, 80), "elbow_r": Vector3(60, 0, -40), "arm_l": Vector3(70, 0, -80), "elbow_l": Vector3(60, 0, 40)}],
		[0.94, "in", {"torso": Vector3(4, 0, 0), "neck": Vector3(28, 0, 0), "head": Vector3(46, 0, 0), "jaw": Vector3(58, 0, 0), "arm_r": Vector3(20, 0, 70), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(20, 0, -70), "elbow_l": Vector3(40, 0, 0)}],
		[1.4, "lin", {"torso": Vector3(2, 0, 0), "neck": Vector3(26, 0, 0), "head": Vector3(44, 0, 0), "jaw": Vector3(52, 0, 0)}],
		[1.8, "io", {"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30)}],
	],
	# Chama os dois mega ghouls.
	"scream": [
		[0.7, "io", {"torso": Vector3(-56, 0, 0), "neck": Vector3(-20, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(4, 0, 0), "arm_r": Vector3(70, 0, 90), "elbow_r": Vector3(60, 0, -40), "arm_l": Vector3(70, 0, -90), "elbow_l": Vector3(60, 0, 40)}],
		[1.0, "out", {"torso": Vector3(-6, 0, 0), "neck": Vector3(-4, 0, 0), "head": Vector3(18, 0, 0), "jaw": Vector3(62, 0, 0), "arm_r": Vector3(20, 0, 112), "elbow_r": Vector3(30, 0, 40), "arm_l": Vector3(20, 0, -112), "elbow_l": Vector3(30, 0, -40)}],
		[1.25, "io", {"head": Vector3(14, 16, 6), "torso": Vector3(-8, 6, 0)}],
		[1.5, "io", {"head": Vector3(18, -16, -6), "torso": Vector3(-5, -6, 0)}],
		[1.75, "io", {"head": Vector3(14, 14, 6), "torso": Vector3(-8, 5, 0)}],
		[2.0, "io", {"head": Vector3(18, -14, -6), "torso": Vector3(-5, -5, 0)}],
		[2.4, "io", {"head": Vector3(14, 0, 0), "torso": Vector3(-8, 0, 0), "jaw": Vector3(58, 0, 0), "arm_r": Vector3(20, 0, 106), "elbow_r": Vector3(30, 0, 40), "arm_l": Vector3(20, 0, -106), "elbow_l": Vector3(30, 0, -40)}],
		[3.0, "io", {"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30)}],
	],
	# O primeiro quadro está todo debaixo d'água. As mãos agarram a ponte e ela sobe.
	"rise": [
		[0.0, "lin", {"torso": Vector3(0, 0, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(2, 0, 0), "arm_r": Vector3(-16, 0, 20), "elbow_r": Vector3(6, 0, 0), "arm_l": Vector3(-16, 0, -20), "elbow_l": Vector3(6, 0, 0),
			"arm2_r": Vector3(174, 0, 30), "elbow2_r": Vector3(10, 0, 0), "arm2_l": Vector3(174, 0, -30), "elbow2_l": Vector3(10, 0, 0), "reach": Vector3(0, 0, 14), "hold": Vector3.ZERO}],
		[0.5, "out", {"reach": Vector3(0, 0, 4.8), "hold": Vector3.ZERO, "arm2_r": Vector3(174, 0, 34), "elbow2_r": Vector3(6, 0, 0), "arm2_l": Vector3(174, 0, -34), "elbow2_l": Vector3(6, 0, 0)}],
		[0.72, "in", {"reach": Vector3(0, 0, 2.5), "hold": Vector3(1, 0, 0), "torso": Vector3(-2, 0, 0)}],
		[0.95, "in", {"reach": Vector3(0, 0, 2.1), "hold": Vector3(1, 1, 0), "torso": Vector3(-6, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(4, 0, 0), "arm_r": Vector3(-20, 0, 50), "arm_l": Vector3(-20, 0, -50)}],
		[1.2, "lin", {"reach": Vector3(0, 0, 2.3), "hold": Vector3(1, 1, 0), "torso": Vector3(-8, 0, 0), "neck": Vector3(-10, 0, 0), "arm_r": Vector3(-20, 0, 60), "arm_l": Vector3(-20, 0, -60)}],
		[1.7, "io", {"reach": Vector3.ZERO, "torso": Vector3(-10, 0, 0), "neck": Vector3(0, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(20, 0, 0), "arm_r": Vector3(10, 0, 100), "arm_l": Vector3(10, 0, -100)}],
		[1.95, "out", {"torso": Vector3(0, 0, 0), "neck": Vector3(4, 0, 0), "head": Vector3(24, 0, 0), "jaw": Vector3(56, 0, 0), "arm_r": Vector3(20, 0, 100), "elbow_r": Vector3(40, 0, 20), "arm_l": Vector3(20, 0, -100), "elbow_l": Vector3(40, 0, -20)}],
		[2.6, "io", {"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30)}],
	],
	"flinch": [
		[0.08, "out", {"torso": Vector3(-10, 8, 0), "head": Vector3(30, -14, 10), "jaw": Vector3(36, 0, 0)}],
		[0.4, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(10, 0, 0)}],
	],
	"parried": [
		[0.14, "out", {"torso": Vector3(-4, -14, 0), "neck": Vector3(8, 0, 0), "head": Vector3(28, 10, 0), "jaw": Vector3(44, 0, 0), "arm_r": Vector3(120, 0, 76), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(60, 0, -90), "elbow_l": Vector3(40, 0, 0), "reach": Vector3.ZERO}],
		[0.6, "io", {"torso": Vector3(-40, 8, 0), "neck": Vector3(-20, 0, 0), "head": Vector3(0, 0, 12), "arm_r": Vector3(50, 0, 30), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(50, 0, -40)}],
		[1.1, "io", {"torso": Vector3(-20, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(12, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(78, 0, 56), "elbow_r": Vector3(70, 0, -30), "arm_l": Vector3(78, 0, -56), "elbow_l": Vector3(70, 0, 30)}],
	],
	# Desaba por cima do parapeito: a cabeça fica no piso, ao alcance da estaca. O último quadro se segura.
	"broken": [
		[0.25, "out", {"torso": Vector3(-4, 10, 0), "head": Vector3(36, 0, 14), "jaw": Vector3(46, 0, 0), "arm_r": Vector3(90, 0, 70), "arm_l": Vector3(90, 0, -70), "elbow_r": Vector3(30, 0, 0), "elbow_l": Vector3(30, 0, 0), "reach": Vector3.ZERO}],
		[0.8, "in", {"torso": Vector3(-63, 0, 0), "neck": Vector3(-60, 0, 0), "head": Vector3(0, 0, 10), "jaw": Vector3(28, 0, 0), "mark": Vector3(4.2, 0, -1.0), "reach": Vector3(1, 1, 0), "arm_r": Vector3(96, 0, 40), "elbow_r": Vector3(10, 0, 0), "arm_l": Vector3(96, 0, -40), "elbow_l": Vector3(10, 0, 0)}],
		[1.0, "out", {"torso": Vector3(-59, 0, 0), "neck": Vector3(-55, 0, 0)}],
		[1.2, "in", {"torso": Vector3(-63, 0, 0), "neck": Vector3(-60, 0, 0), "head": Vector3(0, 0, 12)}],
		[3.0, "lin", {"torso": Vector3(-60, 0, 0), "neck": Vector3(-59, 0, 0), "head": Vector3(0, 0, 10), "jaw": Vector3(20, 0, 0), "mark": Vector3(4.2, 0, -1.0), "reach": Vector3(1, 1, 0)}],
	],
	# Solta a ponte, uma mão de cada vez, e afunda no rio.
	"death": [
		[0.4, "out", {"torso": Vector3(-10, 12, 0), "neck": Vector3(10, 0, 0), "head": Vector3(40, 0, 0), "jaw": Vector3(62, 0, 0), "arm_r": Vector3(100, 0, 90), "elbow_r": Vector3(60, 0, 0), "arm_l": Vector3(90, 0, -90), "elbow_l": Vector3(60, 0, 0),
			"reach": Vector3.ZERO, "hold": Vector3(1, 1, 0), "arm2_r": Vector3(120, 0, 50), "elbow2_r": Vector3(30, 0, 0), "arm2_l": Vector3(120, 0, -50), "elbow2_l": Vector3(30, 0, 0)}],
		[1.2, "io", {"torso": Vector3(10, -10, 0), "head": Vector3(30, 16, 10), "arm_r": Vector3(150, 0, 50), "arm_l": Vector3(120, 0, -60), "reach": Vector3(0, 0, 0.6), "hold": Vector3(1, 1, 0)}],
		[1.45, "io", {"hold": Vector3(1, 0, 0), "reach": Vector3(0, 0, 1.6)}],
		[1.7, "in", {"hold": Vector3(1, 0, 0), "reach": Vector3(0, 0, 2.2)}],
		[1.9, "in", {"torso": Vector3(22, 14, 0), "neck": Vector3(20, 0, 0), "head": Vector3(30, 0, 10), "hold": Vector3(0, 0, 0), "reach": Vector3(0, 0, 4.4)}],
		[2.1, "lin", {"hold": Vector3(0, 0, 0), "reach": Vector3(0, 0, 7.4)}],
		[3.0, "in", {"torso": Vector3(30, 0, 0), "arm_r": Vector3(170, 0, 30), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(160, 0, -30), "elbow_l": Vector3(20, 0, 0), "jaw": Vector3(30, 0, 0), "reach": Vector3(0, 0, 18)}],
	],
}

## "hop" é o que o chefe comum faz depois da estaca; ela só recua a cabeça.
static var CLIPS := OWN_CLIPS.merged({"hop": OWN_CLIPS.parried, "slam_l": _other_hand(OWN_CLIPS.slam_r),
	# Na luz da cruz: inclina-se para longe da ponte, com as mãos de cima no rosto e as de baixo presas.
	"cower": GhoulMoves.cowering({"torso": Vector3(6, 16, 0), "neck": Vector3(2, 0, 0), "head": Vector3(-10, -24, 10), "jaw": Vector3(40, 0, 0),
		"arm_r": Vector3(92, 26, 0), "elbow_r": Vector3(100, 0, 0), "arm_l": Vector3(80, -30, 0), "elbow_l": Vector3(110, 0, 0), "reach": Vector3.ZERO})})


## O mesmo golpe com a outra mão: troca também qual delas segue o alvo.
static func _other_hand(clip: Array) -> Array:
	var result := PoseAnimator.mirrored(clip)
	for i in clip.size():
		var pose: Dictionary = clip[i][2]
		if pose.has("reach"):
			result[i][2]["reach"] = Vector3(pose.reach.y, pose.reach.x, pose.reach.z)
		if pose.has("hold"):
			result[i][2]["hold"] = Vector3(pose.hold.y, pose.hold.x, 0)
	return result
