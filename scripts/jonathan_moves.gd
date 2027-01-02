class_name JonathanMoves
## Movimentos de Jonathan, no formato de PoseAnimator. Os números dos golpes ficam em warlock.gd.
## Os do ar não sobem nem descem: a altura é `lift`, escrita pela luta.

const CLIPS := {
	# Dois talhos com a mão aberta: direita em 0,50, esquerda em 0,95.
	"slash": [
		[0.3, "out", {"torso": Vector3(4, -44, 0), "head": Vector3(0, 34, 0), "arm_r": Vector3(96, -62, 0), "elbow_r": Vector3(62, 0, 0), "arm_l": Vector3(56, 20, 0), "elbow_l": Vector3(54, 0, 0),
			"leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.38, "lin", {"torso": Vector3(4, -48, 0)}],
		[0.52, "in", {"torso": Vector3(-20, 36, 0), "head": Vector3(12, -24, 0), "arm_r": Vector3(70, 52, 0), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(20, 0, -44), "elbow_l": Vector3(50, 0, 0),
			"leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-18, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.76, "io", {"torso": Vector3(-4, 50, 0), "head": Vector3(6, -40, 0), "arm_r": Vector3(36, 30, 0), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(104, 60, 0), "elbow_l": Vector3(66, 0, 0),
			"leg_l": Vector3(-14, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-38, 0, 0)}],
		[0.84, "lin", {"torso": Vector3(-4, 54, 0)}],
		[0.97, "in", {"torso": Vector3(-26, -38, 0), "head": Vector3(16, 26, 0), "arm_l": Vector3(64, -50, 0), "elbow_l": Vector3(8, 0, 0), "arm_r": Vector3(-20, 0, 42), "elbow_r": Vector3(40, 0, 0),
			"leg_l": Vector3(48, 0, 0), "knee_l": Vector3(-54, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[1.35, "out", {"torso": Vector3(-28, -44, 0)}],
		[1.7, "io", {"torso": Vector3(-2, 0, 0), "head": Vector3(0, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(16, 0, 0), "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(16, 0, 0),
			"leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
	],
	# Três disparos com a palma: 0,60, 0,95 e 1,30.
	"bolt": [
		[0.42, "out", {"torso": Vector3(4, -40, 0), "head": Vector3(0, 36, 0), "arm_r": Vector3(70, -30, 0), "elbow_r": Vector3(112, 0, 0), "arm_l": Vector3(88, 34, 0), "elbow_l": Vector3(10, 0, 0),
			"leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.52, "lin", {"torso": Vector3(5, -44, 0)}],
		[0.6, "out", {"torso": Vector3(-10, 22, 0), "head": Vector3(4, -18, 0), "arm_r": Vector3(92, 18, 0), "elbow_r": Vector3(2, 0, 0), "arm_l": Vector3(10, 0, -34), "elbow_l": Vector3(70, 0, 0),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-42, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.84, "io", {"torso": Vector3(4, -16, 0), "head": Vector3(0, 14, 0), "arm_r": Vector3(74, -16, 0), "elbow_r": Vector3(92, 0, 0), "leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-34, 0, 0)}],
		[0.95, "out", {"torso": Vector3(-12, 24, 0), "head": Vector3(6, -20, 0), "arm_r": Vector3(94, 18, 0), "elbow_r": Vector3(2, 0, 0), "leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-44, 0, 0)}],
		[1.18, "io", {"torso": Vector3(6, -26, 0), "head": Vector3(0, 22, 0), "arm_r": Vector3(74, -26, 0), "elbow_r": Vector3(108, 0, 0), "leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-32, 0, 0)}],
		[1.3, "out", {"torso": Vector3(-18, 32, 0), "head": Vector3(10, -26, 0), "arm_r": Vector3(98, 24, 0), "elbow_r": Vector3(0, 0, 0), "leg_l": Vector3(42, 0, 0), "knee_l": Vector3(-52, 0, 0), "leg_r": Vector3(-30, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[1.55, "lin", {"torso": Vector3(-16, 30, 0), "arm_r": Vector3(92, 22, 0)}],
		[1.9, "io", {"torso": Vector3(-2, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(16, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(16, 0, 0),
			"leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
	],
	# Agacha e crava a mão direita no chão em 0,80.
	"roots": [
		[0.5, "out", {"torso": Vector3(8, -14, 0), "head": Vector3(6, 10, 0), "arm_r": Vector3(168, -10, 0), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(20, 0, -44), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(-12, 0, 0), "knee_r": Vector3(-12, 0, 0)}],
		[0.64, "lin", {"arm_r": Vector3(174, -10, 0), "torso": Vector3(10, -16, 0)}],
		[0.8, "in", {"torso": Vector3(-82, 14, 0), "head": Vector3(66, -10, 0), "arm_r": Vector3(92, 6, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(-30, 0, -50), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(86, 0, 0), "knee_l": Vector3(-92, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[1.4, "lin", {"torso": Vector3(-80, 12, 0), "head": Vector3(62, -8, 0), "arm_r": Vector3(90, 6, 0), "arm_l": Vector3(-34, 0, -54), "leg_l": Vector3(86, 0, 0), "knee_l": Vector3(-92, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[1.8, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(8, 0, 12), "elbow_r": Vector3(16, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(16, 0, 0),
			"leg_l": Vector3(12, 0, 0), "knee_l": Vector3(-18, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
	],
	# Recolhe os braços e abre tudo em 0,90.
	"burst": [
		[0.55, "io", {"torso": Vector3(-34, 0, 0), "head": Vector3(-10, 0, 0), "arm_r": Vector3(64, 38, 0), "elbow_r": Vector3(124, 0, 0), "arm_l": Vector3(64, -38, 0), "elbow_l": Vector3(124, 0, 0),
			"leg_l": Vector3(38, 0, 0), "knee_l": Vector3(-66, 0, 0), "leg_r": Vector3(22, 0, 0), "knee_r": Vector3(-60, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(-40, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(64, 42, 0), "elbow_r": Vector3(128, 0, 0), "arm_l": Vector3(64, -42, 0), "elbow_l": Vector3(128, 0, 0)}],
		[0.92, "out", {"torso": Vector3(18, 0, 0), "head": Vector3(20, 0, 0), "arm_r": Vector3(20, 0, 98), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(20, 0, -98), "elbow_l": Vector3(4, 0, 0),
			"leg_l": Vector3(14, 0, -12), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-8, 0, 12), "knee_r": Vector3(-12, 0, 0)}],
		[1.35, "lin", {"torso": Vector3(14, 0, 0), "arm_r": Vector3(14, 0, 90), "arm_l": Vector3(14, 0, -90)}],
		[1.8, "io", {"torso": Vector3(-2, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(16, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(16, 0, 0),
			"leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
	],
	"hop": [
		[0.14, "out", {"torso": Vector3(-20, 0, 0), "arm_r": Vector3(-26, 0, 40), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(-26, 0, -40), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-56, 0, 0), "leg_r": Vector3(18, 0, 0), "knee_r": Vector3(-46, 0, 0)}],
		[0.45, "io", {"torso": Vector3(-4, 0, 0), "arm_r": Vector3(0, 0, 16), "arm_l": Vector3(0, 0, -16), "leg_l": Vector3(12, 0, 0), "knee_l": Vector3(-18, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
	],
	"flinch": [
		[0.08, "out", {"torso": Vector3(16, 16, 0), "head": Vector3(10, -24, 8), "arm_r": Vector3(-10, 0, 30), "arm_l": Vector3(30, 0, -30), "elbow_l": Vector3(50, 0, 0)}],
		[0.4, "io", {"torso": Vector3(0, 0, 0), "head": Vector3.ZERO, "arm_r": Vector3(4, 0, 12), "arm_l": Vector3(4, 0, -12), "elbow_l": Vector3(16, 0, 0)}],
	],
	"parried": [
		[0.14, "out", {"torso": Vector3(24, -24, 0), "head": Vector3(18, 16, 0), "arm_r": Vector3(112, 0, 64), "elbow_r": Vector3(30, 0, 0), "arm_l": Vector3(-20, 0, -52), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-26, 0, 0)}],
		[0.6, "io", {"torso": Vector3(-26, -10, 0), "head": Vector3(-10, 6, 0), "arm_r": Vector3(44, 20, 0), "elbow_r": Vector3(76, 0, 0), "arm_l": Vector3(48, -30, 0), "elbow_l": Vector3(70, 0, 0),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[1.1, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3.ZERO, "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(18, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(18, 0, 0),
			"leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
	],
	"broken": [
		[0.2, "out", {"torso": Vector3(20, 10, 0), "head": Vector3(26, 0, 10), "arm_r": Vector3(30, 0, 50), "arm_l": Vector3(30, 0, -50), "leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(10, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.55, "in", {"torso": Vector3(-34, 0, 0), "head": Vector3(-22, 0, 6), "arm_r": Vector3(36, 0, 14), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(70, -24, 0), "elbow_l": Vector3(96, 0, 0),
			"leg_l": Vector3(6, 0, -6), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(2, 0, 6), "knee_r": Vector3(-92, 0, 0)}],
		[1.4, "io", {"torso": Vector3(-40, 0, 0), "head": Vector3(-28, 0, 4)}],
		[2.3, "io", {"torso": Vector3(-33, 0, 0), "head": Vector3(-20, 0, 6)}],
		[3.2, "io", {"torso": Vector3(-40, 0, 0), "head": Vector3(-26, 0, 4)}],
	],
	"death": [
		[0.3, "out", {"torso": Vector3(24, 14, 0), "head": Vector3(30, 0, 10), "arm_r": Vector3(50, 0, 60), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(70, -20, 0), "elbow_l": Vector3(90, 0, 0),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-24, 0, 0), "root": Vector3.ZERO, "pos": Vector3.ZERO}],
		[0.9, "in", {"torso": Vector3(-24, 0, 0), "head": Vector3(-20, 0, 0), "arm_r": Vector3(30, 0, 16), "elbow_r": Vector3(20, 0, 0),
			"leg_l": Vector3(6, 0, -6), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(4, 0, 6), "knee_r": Vector3(-94, 0, 0), "root": Vector3.ZERO, "pos": Vector3.ZERO}],
		# Ergue a mão para o que lhe prometeram.
		[1.5, "io", {"torso": Vector3(12, 0, 0), "head": Vector3(34, 0, 0), "arm_r": Vector3(134, -8, 0), "elbow_r": Vector3(14, 0, 0), "arm_l": Vector3(20, 0, -20), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(6, 0, -6), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(4, 0, 6), "knee_r": Vector3(-94, 0, 0), "root": Vector3(4, 0, 0), "pos": Vector3.ZERO}],
		[2.1, "in", {"torso": Vector3(2, 0, 0), "head": Vector3(-4, 0, 26), "arm_r": Vector3(16, 0, 70), "elbow_r": Vector3(24, 0, 0), "arm_l": Vector3(8, 0, -56), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(20, 0, -8), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(4, 0, 10), "knee_r": Vector3(-10, 0, 0), "root": Vector3(88, 0, 0), "pos": Vector3(0, 0.13, -0.7)}],
		[2.4, "out", {"arm_r": Vector3(8, 0, 74), "elbow_r": Vector3(14, 0, 0)}],
	],
	# Curva-se de dor, abre os braços e sobe; auge em 1,4.
	"transform": [
		[0.7, "io", {"torso": Vector3(-46, 0, 0), "head": Vector3(-20, 0, 0), "arm_r": Vector3(58, 36, 0), "elbow_r": Vector3(120, 0, 0), "arm_l": Vector3(58, -36, 0), "elbow_l": Vector3(120, 0, 0),
			"leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-64, 0, 0), "leg_r": Vector3(16, 0, 0), "knee_r": Vector3(-56, 0, 0)}],
		[1.0, "lin", {"torso": Vector3(-50, 4, 0), "head": Vector3(-24, 0, 0), "arm_r": Vector3(58, 40, 0), "elbow_r": Vector3(124, 0, 0), "arm_l": Vector3(58, -40, 0), "elbow_l": Vector3(124, 0, 0)}],
		[1.4, "out", {"torso": Vector3(28, 0, 0), "head": Vector3(38, 0, 0), "arm_r": Vector3(-10, 0, 104), "elbow_r": Vector3(16, 0, 0), "arm_l": Vector3(-10, 0, -104), "elbow_l": Vector3(16, 0, 0),
			"leg_l": Vector3(-6, 0, -4), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(-14, 0, 4), "knee_r": Vector3(-40, 0, 0)}],
		[2.0, "io", {"torso": Vector3(24, 0, 0), "head": Vector3(30, 0, 0), "arm_r": Vector3(-6, 0, 96), "arm_l": Vector3(-6, 0, -96)}],
		[2.6, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(14, 0, 44), "elbow_r": Vector3(26, 0, 0), "arm_l": Vector3(14, 0, -44), "elbow_l": Vector3(26, 0, 0),
			"leg_l": Vector3(8, 0, -3), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 3), "knee_r": Vector3(-34, 0, 0)}],
	],
	# Flutua, de pernas soltas; começa e termina igual e se repete sozinho.
	"hover": [
		[0.0, "lin", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(14, 0, 44), "elbow_r": Vector3(26, 0, 0), "arm_l": Vector3(14, 0, -44), "elbow_l": Vector3(26, 0, 0),
			"leg_l": Vector3(8, 0, -3), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 3), "knee_r": Vector3(-34, 0, 0)}],
		[1.0, "io", {"torso": Vector3(0, 5, 0), "head": Vector3(-10, -4, 0), "arm_r": Vector3(8, 0, 54), "elbow_r": Vector3(34, 0, 0), "arm_l": Vector3(8, 0, -54), "elbow_l": Vector3(34, 0, 0),
			"leg_l": Vector3(2, 0, -3), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-2, 0, 3), "knee_r": Vector3(-22, 0, 0)}],
		[2.0, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(14, 0, 44), "elbow_r": Vector3(26, 0, 0), "arm_l": Vector3(14, 0, -44), "elbow_l": Vector3(26, 0, 0),
			"leg_l": Vector3(8, 0, -3), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 3), "knee_r": Vector3(-34, 0, 0)}],
	],
	# Ergue o objeto com um gesto até 0,9 e o lança em 1,20.
	"throw": [
		[0.9, "io", {"torso": Vector3(12, -30, 0), "head": Vector3(0, 26, 0), "arm_r": Vector3(158, -20, 0), "elbow_r": Vector3(30, 0, 0), "arm_l": Vector3(60, 20, -10), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-36, 0, 0)}],
		[1.08, "lin", {"torso": Vector3(18, -38, 0), "arm_r": Vector3(170, -24, 0)}],
		[1.2, "in", {"torso": Vector3(-30, 28, 0), "head": Vector3(10, -20, 0), "arm_r": Vector3(84, 20, 0), "elbow_r": Vector3(2, 0, 0), "arm_l": Vector3(-30, 0, -46), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(26, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[1.45, "lin", {"torso": Vector3(-28, 28, 0), "arm_r": Vector3(74, 24, 0)}],
		[1.9, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(14, 0, 44), "elbow_r": Vector3(26, 0, 0), "arm_l": Vector3(14, 0, -44), "elbow_l": Vector3(26, 0, 0),
			"leg_l": Vector3(8, 0, -3), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 3), "knee_r": Vector3(-34, 0, 0)}],
	],
	# Os dois braços erguidos até 1,1; lança com direita, esquerda, direita, esquerda.
	"volley": [
		[0.9, "io", {"torso": Vector3(16, 0, 0), "head": Vector3(8, 0, 0), "arm_r": Vector3(158, 0, 26), "elbow_r": Vector3(22, 0, 0), "arm_l": Vector3(158, 0, -26), "elbow_l": Vector3(22, 0, 0),
			"leg_l": Vector3(4, 0, -4), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(-10, 0, 4), "knee_r": Vector3(-56, 0, 0)}],
		[1.1, "lin", {"torso": Vector3(20, -14, 0), "arm_r": Vector3(168, 0, 26), "arm_l": Vector3(164, 0, -26)}],
		[1.2, "in", {"torso": Vector3(-16, 24, 0), "head": Vector3(6, -18, 0), "arm_r": Vector3(80, 14, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(164, 0, -26)}],
		[1.45, "io", {"torso": Vector3(10, 18, 0), "arm_r": Vector3(150, 0, 30), "elbow_r": Vector3(30, 0, 0), "arm_l": Vector3(170, 0, -26)}],
		[1.55, "in", {"torso": Vector3(-16, -24, 0), "head": Vector3(6, 18, 0), "arm_l": Vector3(80, -14, 0), "elbow_l": Vector3(4, 0, 0), "arm_r": Vector3(164, 0, 26)}],
		[1.8, "io", {"torso": Vector3(10, -18, 0), "arm_l": Vector3(150, 0, -30), "elbow_l": Vector3(30, 0, 0), "arm_r": Vector3(170, 0, 26)}],
		[1.9, "in", {"torso": Vector3(-16, 24, 0), "head": Vector3(6, -18, 0), "arm_r": Vector3(80, 14, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(164, 0, -26)}],
		[2.15, "io", {"torso": Vector3(12, 20, 0), "arm_r": Vector3(40, 0, 50), "elbow_r": Vector3(30, 0, 0), "arm_l": Vector3(172, 0, -26)}],
		[2.25, "in", {"torso": Vector3(-26, -28, 0), "head": Vector3(10, 20, 0), "arm_l": Vector3(80, -18, 0), "elbow_l": Vector3(2, 0, 0)}],
		[2.45, "lin", {"torso": Vector3(-26, -28, 0), "arm_l": Vector3(72, -20, 0)}],
		[2.9, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(14, 0, 44), "elbow_r": Vector3(26, 0, 0), "arm_l": Vector3(14, 0, -44), "elbow_l": Vector3(26, 0, 0),
			"leg_l": Vector3(8, 0, -3), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 3), "knee_r": Vector3(-34, 0, 0)}],
	],
	# Recolhe-se no ar e cai de pés e punho; impacto em 1,00.
	"slam": [
		[0.6, "io", {"torso": Vector3(-30, -20, 0), "head": Vector3(0, 14, 0), "arm_r": Vector3(150, -10, 0), "elbow_r": Vector3(80, 0, 0), "arm_l": Vector3(70, -20, 0), "elbow_l": Vector3(100, 0, 0),
			"leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-110, 0, 0), "leg_r": Vector3(64, 0, 0), "knee_r": Vector3(-116, 0, 0)}],
		[0.88, "lin", {"torso": Vector3(-10, -24, 0), "arm_r": Vector3(168, -10, 0), "elbow_r": Vector3(50, 0, 0), "arm_l": Vector3(20, 0, -60), "elbow_l": Vector3(30, 0, 0),
			"leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-60, 0, 0), "leg_r": Vector3(10, 0, 0), "knee_r": Vector3(-60, 0, 0)}],
		[1.0, "in", {"torso": Vector3(-82, 14, 0), "head": Vector3(66, -10, 0), "arm_r": Vector3(92, 4, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(-44, 0, -56), "elbow_l": Vector3(10, 0, 0),
			"leg_l": Vector3(88, 0, 0), "knee_l": Vector3(-94, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-86, 0, 0)}],
		[1.3, "lin", {"torso": Vector3(-80, 14, 0), "arm_r": Vector3(90, 4, 0), "leg_l": Vector3(88, 0, 0), "knee_l": Vector3(-94, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-86, 0, 0)}],
		[1.6, "io", {"torso": Vector3(-20, 4, 0), "head": Vector3(14, 0, 0), "arm_r": Vector3(30, 0, 14), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(0, 0, -24), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
	],
	# Derrubado do ar: toca o chão em 0,45 e fica de joelhos, como "tired" começa.
	"knocked": [
		[0.12, "out", {"torso": Vector3(30, 10, 0), "head": Vector3(30, 0, 10), "arm_r": Vector3(70, 0, 70), "elbow_r": Vector3(20, 0, 0), "arm_l": Vector3(80, 0, -60), "elbow_l": Vector3(20, 0, 0),
			"leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(36, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.45, "in", {"torso": Vector3(-78, 0, 0), "head": Vector3(10, 0, 0), "arm_r": Vector3(88, 0, 10), "elbow_r": Vector3(6, 0, 0), "arm_l": Vector3(88, 0, -10), "elbow_l": Vector3(6, 0, 0),
			"leg_l": Vector3(14, 0, -5), "knee_l": Vector3(-104, 0, 0), "leg_r": Vector3(8, 0, 5), "knee_r": Vector3(-98, 0, 0)}],
		[0.8, "out", {"torso": Vector3(-44, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(50, 0, 12), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(50, 0, -12), "elbow_l": Vector3(8, 0, 0),
			"leg_l": Vector3(44, 0, -7), "knee_l": Vector3(-130, 0, 0), "leg_r": Vector3(40, 0, 7), "knee_r": Vector3(-127, 0, 0)}],
	],
	# De joelhos, ofegante; começa e termina igual.
	"tired": [
		[0.0, "lin", {"torso": Vector3(-44, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(50, 0, 12), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(50, 0, -12), "elbow_l": Vector3(8, 0, 0),
			"leg_l": Vector3(44, 0, -7), "knee_l": Vector3(-130, 0, 0), "leg_r": Vector3(40, 0, 7), "knee_r": Vector3(-127, 0, 0)}],
		[0.5, "io", {"torso": Vector3(-36, 0, 0), "head": Vector3(-6, 0, 0), "arm_r": Vector3(42, 0, 14), "arm_l": Vector3(42, 0, -14)}],
		[1.0, "io", {"torso": Vector3(-45, 0, 0), "head": Vector3(-16, 0, 0), "arm_r": Vector3(51, 0, 12), "arm_l": Vector3(51, 0, -12)}],
		[1.5, "io", {"torso": Vector3(-37, 0, 0), "head": Vector3(-7, 0, 0), "arm_r": Vector3(43, 0, 14), "arm_l": Vector3(43, 0, -14)}],
		[2.0, "io", {"torso": Vector3(-44, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(50, 0, 12), "arm_l": Vector3(50, 0, -12),
			"leg_l": Vector3(44, 0, -7), "knee_l": Vector3(-130, 0, 0), "leg_r": Vector3(40, 0, 7), "knee_r": Vector3(-127, 0, 0)}],
	],
	# Cena: parado, quase imóvel, para ser visto de costas.
	"stand": [
		[0.0, "lin", {"torso": Vector3(1, 0, 0), "head": Vector3(-5, 0, 0), "arm_r": Vector3(2, 0, 9), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(2, 0, -9), "elbow_l": Vector3(8, 0, 0),
			"leg_l": Vector3(1, 0, -4), "knee_l": Vector3(-2, 0, 0), "leg_r": Vector3(0, 0, 4), "knee_r": Vector3(-1, 0, 0)}],
		[1.5, "io", {"torso": Vector3(3, 0, 0), "head": Vector3(-7, 0, 0), "arm_r": Vector3(1, 0, 11), "arm_l": Vector3(1, 0, -11)}],
		[3.0, "io", {"torso": Vector3(1, 0, 0), "head": Vector3(-5, 0, 0), "arm_r": Vector3(2, 0, 9), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(2, 0, -9), "elbow_l": Vector3(8, 0, 0),
			"leg_l": Vector3(1, 0, -4), "knee_l": Vector3(-2, 0, 0), "leg_r": Vector3(0, 0, 4), "knee_r": Vector3(-1, 0, 0)}],
	],
	# Cena: ergue a mão aberta à altura do rosto.
	"greet": [
		[0.9, "io", {"torso": Vector3(2, -8, 0), "head": Vector3(-6, 6, 8), "arm_r": Vector3(58, -14, 0), "elbow_r": Vector3(104, 0, 0), "arm_l": Vector3(2, 0, -9), "elbow_l": Vector3(10, 0, 0),
			"leg_l": Vector3(4, 0, -4), "knee_l": Vector3(-6, 0, 0), "leg_r": Vector3(-2, 0, 4), "knee_r": Vector3(-2, 0, 0)}],
		[1.7, "io", {"torso": Vector3(2, -10, 0), "head": Vector3(-8, 8, 10), "arm_r": Vector3(62, -14, 0), "elbow_r": Vector3(108, 0, 0)}],
		[2.4, "io", {"torso": Vector3(0, -8, 0), "head": Vector3(-10, 6, 6), "arm_r": Vector3(58, -14, 0), "elbow_r": Vector3(104, 0, 0)}],
	],
}
