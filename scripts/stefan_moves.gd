class_name StefanMoves
## Movimentos de Stefan na forma humana, para as cenas. Mesmo formato de GhoulMoves.

const CLIPS := {
	# De pé, cabeça baixa. Começa e termina igual: dá para repetir.
	"stand": [
		[0.0, "lin", {"torso": Vector3(-9, 0, 0), "head": Vector3(-26, 0, 0), "arm_r": Vector3(5, 0, 7), "elbow_r": Vector3(14, 0, 0), "arm_l": Vector3(5, 0, -7), "elbow_l": Vector3(14, 0, 0)}],
		[1.5, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(-23, 0, 0), "arm_r": Vector3(6, 0, 9), "arm_l": Vector3(6, 0, -9)}],
		[3.0, "io", {"torso": Vector3(-9, 0, 0), "head": Vector3(-26, 0, 0), "arm_r": Vector3(5, 0, 7), "elbow_r": Vector3(14, 0, 0), "arm_l": Vector3(5, 0, -7), "elbow_l": Vector3(14, 0, 0)}],
	],
	# Recua um pé e estende a mão aberta: não chegue perto.
	"reach": [
		[0.15, "out", {"torso": Vector3(-4, -8, 0), "head": Vector3(-10, 6, 0), "arm_r": Vector3(20, 0, 14), "elbow_r": Vector3(50, 0, 0), "arm_l": Vector3(4, 0, -12), "elbow_l": Vector3(20, 0, 0)}],
		[0.6, "out", {"torso": Vector3(-12, 22, 0), "head": Vector3(6, -18, 0), "arm_r": Vector3(80, -4, 0), "elbow_r": Vector3(14, 0, 0), "arm_l": Vector3(-18, 0, -26), "elbow_l": Vector3(38, 0, 0),
			"leg_l": Vector3(-22, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-36, 0, 0)}],
		[1.2, "io", {"arm_r": Vector3(76, -2, 0), "elbow_r": Vector3(20, 0, 0), "torso": Vector3(-14, 20, 0)}],
		[2.0, "io", {"arm_r": Vector3(82, -4, 0), "elbow_r": Vector3(12, 0, 0), "torso": Vector3(-13, 23, 0), "head": Vector3(8, -19, 0), "leg_l": Vector3(-22, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-36, 0, 0)}],
	],
	# A dor o dobra, ele agarra a cabeça, cai de joelhos e se abre. O lobisomem entra aos 2,6 s.
	"change": [
		[0.3, "in", {"torso": Vector3(-44, 8, 0), "head": Vector3(-20, 0, 0), "arm_r": Vector3(28, 46, 0), "elbow_r": Vector3(104, 0, 0), "arm_l": Vector3(30, -42, 0), "elbow_l": Vector3(104, 0, 0),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(16, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.8, "io", {"torso": Vector3(-34, -14, 0), "head": Vector3(-8, 0, 12), "arm_r": Vector3(22, 54, 0), "arm_l": Vector3(26, -48, 0), "leg_l": Vector3(22, 0, 0), "knee_l": Vector3(-36, 0, 0),
			"leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-28, 0, 0)}],
		[1.3, "in", {"torso": Vector3(-30, 6, 0), "head": Vector3(-34, 0, -8), "arm_r": Vector3(106, 12, 10), "elbow_r": Vector3(124, 0, 0), "arm_l": Vector3(106, -12, -10), "elbow_l": Vector3(124, 0, 0),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[1.7, "out", {"torso": Vector3(-46, -6, 0), "head": Vector3(-36, 0, 8)}],
		[2.2, "io", {"torso": Vector3(-54, 0, 0), "head": Vector3(-38, 0, 0), "arm_r": Vector3(102, 16, 6), "elbow_r": Vector3(128, 0, 0), "arm_l": Vector3(102, -16, -6), "elbow_l": Vector3(128, 0, 0)}],
		[2.6, "in", {"torso": Vector3(30, 0, 0), "head": Vector3(46, 0, 0), "arm_r": Vector3(10, 0, 92), "elbow_r": Vector3(34, 0, 0), "arm_l": Vector3(10, 0, -92), "elbow_l": Vector3(34, 0, 0)}],
		[3.0, "lin", {"torso": Vector3(34, 0, 0), "head": Vector3(50, 0, 0),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
	],
	# Vencido: de joelhos, a mão no peito, sem ar. Começa e termina igual.
	"fallen": [
		[0.0, "lin", {"root": Vector3.ZERO, "pos": Vector3.ZERO, "torso": Vector3(-24, 0, 4), "head": Vector3(-18, 0, 4), "arm_r": Vector3(26, 46, 0), "elbow_r": Vector3(100, 0, 0), "arm_l": Vector3(8, 0, -10), "elbow_l": Vector3(16, 0, 0),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[0.9, "io", {"torso": Vector3(-17, 0, 4), "head": Vector3(-12, 0, 4)}],
		[2.0, "io", {"torso": Vector3(-25, 0, 4), "head": Vector3(-16, 0, 2)}],
		[2.9, "io", {"torso": Vector3(-16, 0, 4), "head": Vector3(8, 0, 4)}],
		[4.0, "io", {"torso": Vector3(-24, 0, 4), "head": Vector3(-18, 0, 4), "arm_r": Vector3(26, 46, 0), "elbow_r": Vector3(100, 0, 0), "arm_l": Vector3(8, 0, -10), "elbow_l": Vector3(16, 0, 0),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
	],
	# A partir de "fallen": o corpo cede e cai de costas. O último quadro é o corpo que fica na fase.
	"die": [
		[0.5, "io", {"root": Vector3.ZERO, "pos": Vector3.ZERO, "torso": Vector3(6, 0, 4), "head": Vector3(20, 0, 0), "arm_r": Vector3(24, 44, 0), "elbow_r": Vector3(94, 0, 0), "arm_l": Vector3(0, 0, -16), "elbow_l": Vector3(12, 0, 0),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[1.15, "in", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.215, -0.55), "torso": Vector3(2, 0, 0), "head": Vector3(-4, 24, 0), "arm_r": Vector3(20, 46, 0), "elbow_r": Vector3(94, 0, 0),
			"arm_l": Vector3(-4, 0, -52), "elbow_l": Vector3(16, 0, 0), "leg_l": Vector3(30, 0, -6), "knee_l": Vector3(-54, 0, 0), "leg_r": Vector3(14, 0, 8), "knee_r": Vector3(-26, 0, 0)}],
		[1.3, "out", {"pos": Vector3(0, 0.245, -0.55), "head": Vector3(6, 26, 0)}],
		[1.45, "in", {"pos": Vector3(0, 0.215, -0.55), "head": Vector3(-4, 30, 0)}],
		[2.0, "io", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.215, -0.55), "torso": Vector3(0, 0, 0), "head": Vector3(-2, 38, 0), "arm_r": Vector3(18, 46, 0), "elbow_r": Vector3(94, 0, 0),
			"arm_l": Vector3(-4, 0, -56), "elbow_l": Vector3(20, 0, 0), "leg_l": Vector3(2, 0, -7), "knee_l": Vector3(-4, 0, 0), "leg_r": Vector3(2, 0, 9), "knee_r": Vector3(-4, 0, 0)}],
	],
}
