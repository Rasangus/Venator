class_name MatriarcaMoves
## Golpes da Matriarca. Mesmo formato de GhoulMoves. Ela não sai do lugar e nunca usa "pos" nem "root".
## Juntas a mais, lidas por matriarca_model.gd: arm2, elbow2, neck e jaw.

const ATTACKS := {
	# Mão de cima, de punho, na frente.
	"slam_r": {
		"hits": [[0.95, 1.08]], "track": [[0.0, 0.74]], "moves": [], "total": 1.8,
		"damage": 24.0, "reach": 4.4, "arc": 60.0, "push": 9.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	"slam_l": {
		"hits": [[0.95, 1.08]], "track": [[0.0, 0.74]], "moves": [], "total": 1.8,
		"damage": 24.0, "reach": 4.4, "arc": 60.0, "push": 9.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	# Os braços de baixo varrem rente ao chão, da direita para a esquerda.
	"sweep": {
		"hits": [[1.0, 1.3]], "track": [[0.0, 0.7]], "moves": [], "total": 2.0,
		"damage": 20.0, "reach": 3.4, "arc": 200.0, "push": 10.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	# As quatro mãos no chão: o tremor pega em volta toda e, na segunda fase, corre pela ponte (GroundWave).
	"crush": {
		"hits": [[1.38, 1.5]], "track": [[0.0, 1.0]], "moves": [], "total": 2.6,
		"damage": 32.0, "reach": 4.8, "arc": 360.0, "push": 14.0, "parryable": false, "sound": "matriarca_rosnado",
	},
	"grab": {
		"hits": [[1.1, 1.25]], "track": [[0.0, 0.9]], "moves": [], "total": 2.2,
		"damage": 34.0, "reach": 3.9, "arc": 80.0, "push": 6.0, "parryable": false, "sound": "matriarca_rosnado",
	},
	# A praga sobe em arco e cai em círculos marcados (PlagueGlob). A boca em si não acerta ninguém.
	"spit": {
		"hits": [[0.95, 1.0]], "track": [[0.0, 0.8]], "moves": [], "total": 1.8,
		"damage": 0.0, "reach": 0.0, "arc": 0.0, "push": 0.0, "parryable": true, "sound": "matriarca_rosnado",
	},
}

const OWN_CLIPS := {
	"slam_r": [
		[0.55, "out", {"torso": Vector3(2, -24, 4), "neck": Vector3(-10, 14, 0), "head": Vector3(0, 10, 0), "jaw": Vector3(24, 0, 0), "arm_r": Vector3(168, 0, 26), "elbow_r": Vector3(54, 0, 0),
			"arm_l": Vector3(44, 0, -40), "elbow_l": Vector3(20, 0, 20), "arm2_r": Vector3(10, 0, 50), "elbow2_r": Vector3(70, 0, 0), "arm2_l": Vector3(30, 0, -40), "elbow2_l": Vector3(80, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(6, -28, 4), "arm_r": Vector3(176, 0, 26)}],
		[1.0, "in", {"torso": Vector3(-58, 12, 0), "neck": Vector3(-6, 0, 0), "head": Vector3(30, 0, 0), "jaw": Vector3(36, 0, 0), "arm_r": Vector3(94, 0, 8), "elbow_r": Vector3(6, 0, 0),
			"arm_l": Vector3(50, 0, -56), "elbow_l": Vector3(30, 0, 20), "arm2_r": Vector3(-10, 0, 50), "arm2_l": Vector3(10, 0, -50)}],
		[1.4, "lin", {"torso": Vector3(-59, 12, 0), "arm_r": Vector3(93, 0, 8), "jaw": Vector3(16, 0, 0)}],
		[1.8, "io", {"torso": Vector3(-30, 2, 0), "arm_r": Vector3(44, 0, 40), "elbow_r": Vector3(26, 0, -18)}],
	],
	"sweep": [
		[0.7, "out", {"torso": Vector3(-34, -62, 0), "neck": Vector3(-6, 30, 0), "head": Vector3(24, 24, 0), "jaw": Vector3(26, 0, 0), "arm_r": Vector3(60, 0, 74), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(70, 0, -50), "elbow_l": Vector3(50, 0, 0),
			"arm2_r": Vector3(44, 0, 56), "elbow2_r": Vector3(10, 0, 0), "arm2_l": Vector3(80, 0, 20), "elbow2_l": Vector3(30, 0, 0)}],
		[0.95, "lin", {"torso": Vector3(-38, -68, 0), "arm2_r": Vector3(40, 0, 52)}],
		[1.32, "io", {"torso": Vector3(-48, 62, 0), "neck": Vector3(-6, -24, 0), "head": Vector3(30, -20, 0), "jaw": Vector3(40, 0, 0), "arm_r": Vector3(70, 0, 50), "elbow_r": Vector3(50, 0, 0), "arm_l": Vector3(60, 0, -74), "elbow_l": Vector3(40, 0, 0),
			"arm2_r": Vector3(84, 0, 10), "elbow2_r": Vector3(8, 0, 0), "arm2_l": Vector3(50, 0, -64), "elbow2_l": Vector3(8, 0, 0)}],
		[1.65, "out", {"torso": Vector3(-46, 66, 0), "jaw": Vector3(14, 0, 0)}],
	],
	"crush": [
		[0.8, "io", {"torso": Vector3(14, 0, 0), "neck": Vector3(10, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(44, 0, 0), "arm_r": Vector3(160, 0, 34), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(160, 0, -34), "elbow_l": Vector3(40, 0, 0),
			"arm2_r": Vector3(120, 0, 50), "elbow2_r": Vector3(40, 0, 0), "arm2_l": Vector3(120, 0, -50), "elbow2_l": Vector3(40, 0, 0)}],
		[1.2, "lin", {"torso": Vector3(18, 0, 0), "arm_r": Vector3(170, 0, 34), "arm_l": Vector3(170, 0, -34), "jaw": Vector3(50, 0, 0)}],
		[1.4, "in", {"torso": Vector3(-60, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(36, 0, 0), "jaw": Vector3(30, 0, 0), "arm_r": Vector3(91, 0, 26), "elbow_r": Vector3(6, 0, 0), "arm_l": Vector3(91, 0, -26), "elbow_l": Vector3(6, 0, 0),
			"arm2_r": Vector3(48, 0, 50), "elbow2_r": Vector3(4, 0, 0), "arm2_l": Vector3(48, 0, -50), "elbow2_l": Vector3(4, 0, 0)}],
		[2.15, "lin", {"torso": Vector3(-62, 0, 0), "head": Vector3(30, 0, 0), "jaw": Vector3(14, 0, 0), "arm_r": Vector3(92, 0, 26), "arm_l": Vector3(92, 0, -26)}],
		[2.6, "io", {"torso": Vector3(-28, 0, 0), "head": Vector3(26, 0, 0), "arm_r": Vector3(42, 0, 42), "elbow_r": Vector3(16, 0, -14), "arm_l": Vector3(42, 0, -42), "elbow_l": Vector3(16, 0, 14)}],
	],
	"grab": [
		[0.7, "out", {"torso": Vector3(-10, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(46, 0, 0), "arm_r": Vector3(50, -30, 86), "elbow_r": Vector3(0, 0, -30), "arm_l": Vector3(50, 30, -86), "elbow_l": Vector3(0, 0, 30),
			"arm2_r": Vector3(40, 0, 60), "elbow2_r": Vector3(20, 0, 0), "arm2_l": Vector3(40, 0, -60), "elbow2_l": Vector3(20, 0, 0)}],
		[0.95, "lin", {"torso": Vector3(-8, 0, 0)}],
		[1.14, "in", {"torso": Vector3(-54, 0, 0), "neck": Vector3(-8, 0, 0), "head": Vector3(38, 0, 0), "jaw": Vector3(50, 0, 0), "arm_r": Vector3(92, 0, -2), "elbow_r": Vector3(14, 0, -22), "arm_l": Vector3(92, 0, 2), "elbow_l": Vector3(14, 0, 22),
			"arm2_r": Vector3(82, 0, 6), "elbow2_r": Vector3(20, 0, -16), "arm2_l": Vector3(82, 0, -6), "elbow2_l": Vector3(20, 0, 16)}],
		# Puxa o que pegou para a boca.
		[1.6, "io", {"torso": Vector3(-30, 0, 0), "head": Vector3(6, 0, 0), "arm_r": Vector3(70, 0, 20), "elbow_r": Vector3(92, 0, -34), "arm_l": Vector3(70, 0, -20), "elbow_l": Vector3(92, 0, 34), "jaw": Vector3(52, 0, 0)}],
		[1.8, "in", {"jaw": Vector3(2, 0, 0)}],
	],
	# A boca aponta para cima; a praga sai em 0,95.
	"spit": [
		[0.7, "io", {"torso": Vector3(-34, 0, 0), "neck": Vector3(-24, 0, 0), "head": Vector3(-10, 0, 0), "jaw": Vector3(4, 0, 0), "arm_r": Vector3(48, 0, 46), "elbow_r": Vector3(30, 0, -20), "arm_l": Vector3(48, 0, -46), "elbow_l": Vector3(30, 0, 20),
			"arm2_r": Vector3(50, 0, 6), "elbow2_r": Vector3(100, 0, -30), "arm2_l": Vector3(50, 0, -6), "elbow2_l": Vector3(100, 0, 30)}],
		[0.94, "in", {"torso": Vector3(10, 0, 0), "neck": Vector3(30, 0, 0), "head": Vector3(48, 0, 0), "jaw": Vector3(56, 0, 0), "arm_r": Vector3(6, 0, 52), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(6, 0, -52), "elbow_l": Vector3(20, 0, 0)}],
		[1.4, "lin", {"torso": Vector3(8, 0, 0), "neck": Vector3(28, 0, 0), "jaw": Vector3(50, 0, 0)}],
		[1.8, "io", {"torso": Vector3(-24, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(42, 0, 38), "arm_l": Vector3(42, 0, -38)}],
	],
	# Chama os dois mega ghouls.
	"scream": [
		[0.7, "io", {"torso": Vector3(-56, 0, 0), "neck": Vector3(-20, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(4, 0, 0), "arm_r": Vector3(60, 0, 20), "elbow_r": Vector3(70, 0, -20), "arm_l": Vector3(60, 0, -20), "elbow_l": Vector3(70, 0, 20),
			"arm2_r": Vector3(50, 0, 0), "elbow2_r": Vector3(110, 0, -30), "arm2_l": Vector3(50, 0, 0), "elbow2_l": Vector3(110, 0, 30)}],
		[1.0, "out", {"torso": Vector3(10, 0, 0), "neck": Vector3(-4, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(60, 0, 0), "arm_r": Vector3(20, 0, 104), "elbow_r": Vector3(30, 0, 40), "arm_l": Vector3(20, 0, -104), "elbow_l": Vector3(30, 0, -40),
			"arm2_r": Vector3(20, 0, 66), "elbow2_r": Vector3(50, 0, 0), "arm2_l": Vector3(20, 0, -66), "elbow2_l": Vector3(50, 0, 0)}],
		[1.25, "io", {"head": Vector3(18, 16, 6), "torso": Vector3(8, 6, 0)}],
		[1.5, "io", {"head": Vector3(22, -16, -6), "torso": Vector3(11, -6, 0)}],
		[1.75, "io", {"head": Vector3(18, 14, 6), "torso": Vector3(8, 5, 0)}],
		[2.0, "io", {"head": Vector3(22, -14, -6), "torso": Vector3(11, -5, 0)}],
		[2.4, "io", {"head": Vector3(18, 0, 0), "torso": Vector3(8, 0, 0), "jaw": Vector3(56, 0, 0), "arm_r": Vector3(20, 0, 100), "arm_l": Vector3(20, 0, -100)}],
		[3.0, "io", {"torso": Vector3(-30, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(42, 0, 38), "elbow_r": Vector3(16, 0, -14), "arm_l": Vector3(42, 0, -38), "elbow_l": Vector3(16, 0, 14),
			"arm2_r": Vector3(34, 0, 34), "elbow2_r": Vector3(92, 0, -20), "arm2_l": Vector3(34, 0, -34), "elbow2_l": Vector3(92, 0, 20)}],
	],
	# O primeiro quadro é ela dormindo, encolhida sobre o monte.
	"rise": [
		[0.0, "lin", {"torso": Vector3(-96, 0, 0), "neck": Vector3(-34, 10, 0), "head": Vector3(-14, 10, 10), "jaw": Vector3(2, 0, 0), "arm_r": Vector3(137, 0, 44), "elbow_r": Vector3(22, 0, -50), "arm_l": Vector3(131, 0, -56), "elbow_l": Vector3(24, 0, 50),
			"arm2_r": Vector3(60, 0, 50), "elbow2_r": Vector3(80, 0, -60), "arm2_l": Vector3(60, 0, -50), "elbow2_l": Vector3(80, 0, 60)}],
		[0.8, "io", {"torso": Vector3(-84, 0, 0), "neck": Vector3(-10, -10, 0), "head": Vector3(30, -10, -10), "arm_r": Vector3(104, 0, 56), "elbow_r": Vector3(20, 0, -20), "arm_l": Vector3(113, 0, -54), "elbow_l": Vector3(24, 0, 46)}],
		[1.3, "io", {"torso": Vector3(-58, 8, 0), "neck": Vector3(-10, 0, 0), "head": Vector3(34, 0, 0), "jaw": Vector3(8, 0, 0), "arm_r": Vector3(70, 0, 50), "elbow_r": Vector3(40, 0, -20), "arm_l": Vector3(70, 0, -50), "elbow_l": Vector3(40, 0, 20),
			"arm2_r": Vector3(40, 0, 50), "elbow2_r": Vector3(60, 0, 0), "arm2_l": Vector3(40, 0, -50), "elbow2_l": Vector3(60, 0, 0)}],
		[1.9, "io", {"torso": Vector3(6, 0, 0), "neck": Vector3(4, 0, 0), "head": Vector3(20, 0, 0), "jaw": Vector3(50, 0, 0), "arm_r": Vector3(10, 0, 66), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(10, 0, -66), "elbow_l": Vector3(40, 0, 0)}],
		[2.6, "io", {"torso": Vector3(-30, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(42, 0, 38), "elbow_r": Vector3(16, 0, -14), "arm_l": Vector3(42, 0, -38), "elbow_l": Vector3(16, 0, 14),
			"arm2_r": Vector3(34, 0, 34), "elbow2_r": Vector3(92, 0, -20), "arm2_l": Vector3(34, 0, -34), "elbow2_l": Vector3(92, 0, 20)}],
	],
	"flinch": [
		[0.08, "out", {"torso": Vector3(-14, 10, 0), "head": Vector3(36, -14, 10), "jaw": Vector3(34, 0, 0)}],
		[0.4, "io", {"torso": Vector3(-30, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(10, 0, 0)}],
	],
	"parried": [
		[0.14, "out", {"torso": Vector3(18, -16, 0), "neck": Vector3(10, 0, 0), "head": Vector3(30, 10, 0), "jaw": Vector3(40, 0, 0), "arm_r": Vector3(110, 0, 70), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(40, 0, -80), "elbow_l": Vector3(40, 0, 0),
			"arm2_r": Vector3(40, 0, 60), "elbow2_r": Vector3(40, 0, 0), "arm2_l": Vector3(20, 0, -60), "elbow2_l": Vector3(40, 0, 0)}],
		[0.6, "io", {"torso": Vector3(-30, 10, 0), "neck": Vector3(-20, 0, 0), "head": Vector3(0, 0, 12), "arm_r": Vector3(30, 0, 40), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(30, 0, -50)}],
		[1.1, "io", {"torso": Vector3(-30, 0, 0), "neck": Vector3(-14, 0, 0), "head": Vector3(26, 0, 0), "jaw": Vector3(10, 0, 0), "arm_r": Vector3(42, 0, 38), "elbow_r": Vector3(16, 0, -14), "arm_l": Vector3(42, 0, -38), "elbow_l": Vector3(16, 0, 14)}],
	],
	# Desaba para a frente: a cabeça fica baixa, ao alcance da estaca. O último quadro se segura.
	"broken": [
		[0.25, "out", {"torso": Vector3(8, 12, 0), "head": Vector3(40, 0, 14), "jaw": Vector3(44, 0, 0), "arm_r": Vector3(60, 0, 60), "arm_l": Vector3(60, 0, -60)}],
		[0.8, "in", {"torso": Vector3(-102, 0, 0), "neck": Vector3(0, 0, 0), "head": Vector3(20, 0, 10), "jaw": Vector3(26, 0, 0), "arm_r": Vector3(115, 0, 60), "elbow_r": Vector3(16, 0, -10), "arm_l": Vector3(114, 0, -64), "elbow_l": Vector3(10, 0, 10),
			"arm2_r": Vector3(70, 0, 66), "elbow2_r": Vector3(20, 0, 0), "arm2_l": Vector3(60, 0, -66), "elbow2_l": Vector3(30, 0, 0)}],
		[1.0, "out", {"torso": Vector3(-97, 0, 0), "head": Vector3(26, 0, 10)}],
		[1.2, "in", {"torso": Vector3(-102, 0, 0), "head": Vector3(18, 0, 12)}],
		[3.0, "lin", {"torso": Vector3(-101, 0, 0), "head": Vector3(20, 0, 10), "jaw": Vector3(20, 0, 0)}],
	],
	"death": [
		[0.5, "out", {"torso": Vector3(-40, 14, 0), "neck": Vector3(20, 0, 0), "head": Vector3(46, 0, 0), "jaw": Vector3(60, 0, 0), "arm_r": Vector3(80, 0, 90), "elbow_r": Vector3(60, 0, 0), "arm_l": Vector3(60, 0, -90), "elbow_l": Vector3(60, 0, 0),
			"arm2_r": Vector3(60, 0, 50), "elbow2_r": Vector3(90, 0, 0), "arm2_l": Vector3(60, 0, -50), "elbow2_l": Vector3(90, 0, 0)}],
		[1.4, "io", {"torso": Vector3(4, -12, 0), "neck": Vector3(10, 0, 0), "head": Vector3(30, 20, 10), "jaw": Vector3(56, 0, 0), "arm_r": Vector3(30, 0, 60), "arm_l": Vector3(90, 0, -50)}],
		[2.2, "in", {"torso": Vector3(-106, 0, 0), "neck": Vector3(-4, 0, 0), "head": Vector3(6, 0, 24), "jaw": Vector3(30, 0, 0), "arm_r": Vector3(136, 0, 50), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(98, 0, -66), "elbow_l": Vector3(14, 0, 0),
			"arm2_r": Vector3(70, 0, 70), "elbow2_r": Vector3(10, 0, 0), "arm2_l": Vector3(60, 0, -76), "elbow2_l": Vector3(16, 0, 0)}],
		[2.4, "out", {"torso": Vector3(-102, 0, 0)}],
		[3.0, "io", {"torso": Vector3(-106, 0, 0), "head": Vector3(4, 0, 26), "jaw": Vector3(38, 0, 0)}],
	],
}

## "hop" é o que o chefe comum faz depois da estaca; ela só recua a cabeça.
static var CLIPS := OWN_CLIPS.merged({"slam_l": PoseAnimator.mirrored(OWN_CLIPS.slam_r), "hop": OWN_CLIPS.parried})
