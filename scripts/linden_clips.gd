class_name LindenClips
## Movimentos de Van Der Linden. Mesmo formato de GhoulMoves; dor, aparado e ajoelhado são os do ghoul comum.

const OWN_CLIPS := {
	# Três tiros alternados: direita, esquerda, direita. O ombro que atira vai à frente.
	"twin": [
		[0.4, "out", {"torso": Vector3(-5, 18, 0), "head": Vector3(2, -16, 0), "arm_r": Vector3(94, -18, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(44, 0, -10), "elbow_l": Vector3(96, 0, 0), "sword_l": Vector3(-172, 0, 0), "leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-16, 0, 0)}],
		[0.69, "lin", {"torso": Vector3(-6, 20, 0), "arm_r": Vector3(96, -20, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[0.76, "out", {"torso": Vector3(4, 8, 0), "arm_r": Vector3(116, 0, 0), "elbow_r": Vector3(26, 0, 0)}],
		[0.98, "io", {"torso": Vector3(-6, -20, 0), "head": Vector3(2, 18, 0), "arm_r": Vector3(44, 0, 10), "elbow_r": Vector3(96, 0, 0), "sword": Vector3(-172, 0, 0), "arm_l": Vector3(96, 20, 0), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.04, "lin", {"torso": Vector3(-6, -20, 0), "arm_l": Vector3(96, 20, 0), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.11, "out", {"torso": Vector3(4, -8, 0), "arm_l": Vector3(116, 0, 0), "elbow_l": Vector3(26, 0, 0)}],
		[1.33, "io", {"torso": Vector3(-6, 20, 0), "head": Vector3(2, -18, 0), "arm_r": Vector3(96, -20, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(44, 0, -10), "elbow_l": Vector3(96, 0, 0), "sword_l": Vector3(-172, 0, 0)}],
		[1.39, "lin", {"torso": Vector3(-6, 20, 0), "arm_r": Vector3(96, -20, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[1.47, "out", {"torso": Vector3(8, 4, 0), "arm_r": Vector3(116, 0, 0), "elbow_r": Vector3(26, 0, 0)}],
		[1.85, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0)}],
	],
	# Cruza os braços e os abre, atirando em leque.
	"fan": [
		[0.42, "out", {"torso": Vector3(-30, 0, 0), "head": Vector3(20, 0, 0), "arm_r": Vector3(74, 44, 0), "arm_l": Vector3(74, -44, 0), "elbow_r": Vector3(62, 0, 0), "elbow_l": Vector3(62, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0), "leg_l": Vector3(20, 0, -12), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(6, 0, 14), "knee_r": Vector3(-34, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(-36, 0, 0), "head": Vector3(26, 0, 0), "arm_r": Vector3(78, 50, 0), "arm_l": Vector3(78, -50, 0), "elbow_r": Vector3(66, 0, 0), "elbow_l": Vector3(66, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[0.94, "in", {"torso": Vector3(6, 0, 0), "head": Vector3(-4, 0, 0), "arm_r": Vector3(86, -38, 0), "arm_l": Vector3(86, 38, 0), "elbow_r": Vector3(2, 0, 0), "elbow_l": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.04, "out", {"torso": Vector3(14, 0, 0), "arm_r": Vector3(104, -52, 0), "arm_l": Vector3(104, 52, 0), "elbow_r": Vector3(16, 0, 0), "elbow_l": Vector3(16, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.6, "io", {"torso": Vector3(-8, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0)}],
	],
	# Junta as duas bestas e mira longamente; o coice o empurra.
	"pierce": [
		[0.45, "out", {"torso": Vector3(-10, 0, 0), "head": Vector3(4, 0, 0), "arm_r": Vector3(98, 13, 0), "arm_l": Vector3(98, -13, 0), "elbow_r": Vector3(2, 0, 0), "elbow_l": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0), "leg_l": Vector3(38, 0, 0), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[1.31, "lin", {"torso": Vector3(-14, 0, 0), "head": Vector3(8, 0, 0), "arm_r": Vector3(103, 14, 0), "arm_l": Vector3(103, -14, 0), "elbow_r": Vector3(0, 0, 0), "elbow_l": Vector3(0, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0), "leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-52, 0, 0), "leg_r": Vector3(-30, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[1.4, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(128, -4, 0), "arm_l": Vector3(128, 4, 0), "elbow_r": Vector3(34, 0, 0), "elbow_l": Vector3(34, 0, 0), "sword": Vector3(-180, 0, 0), "sword_l": Vector3(-180, 0, 0), "leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-28, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[1.9, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0), "leg_l": Vector3(16, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-18, 0, 0)}],
	],
	# Dois cortes com as lâminas das bestas: direita, depois esquerda.
	"slash": [
		[0.38, "out", {"torso": Vector3(6, -48, 0), "head": Vector3(0, 40, 0), "arm_r": Vector3(112, -58, 0), "elbow_r": Vector3(58, 0, 0), "sword": Vector3(-150, 60, 0), "arm_l": Vector3(36, 0, -16), "elbow_l": Vector3(70, 0, 0), "sword_l": Vector3(-172, 0, 0), "leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.45, "lin", {"torso": Vector3(6, -54, 0)}],
		[0.57, "in", {"torso": Vector3(-22, 46, 0), "head": Vector3(14, -30, 0), "arm_r": Vector3(68, 48, 0), "elbow_r": Vector3(8, 0, 0), "sword": Vector3(-184, 60, 0), "leg_l": Vector3(-22, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(44, 0, 0), "knee_r": Vector3(-48, 0, 0)}],
		[0.8, "out", {"torso": Vector3(2, 58, 0), "head": Vector3(2, -46, 0), "arm_r": Vector3(36, 0, 16), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-172, 0, 0), "arm_l": Vector3(112, 58, 0), "elbow_l": Vector3(58, 0, 0), "sword_l": Vector3(-150, -60, 0)}],
		[0.86, "lin", {"torso": Vector3(2, 62, 0)}],
		[0.98, "in", {"torso": Vector3(-24, -48, 0), "head": Vector3(14, 32, 0), "arm_l": Vector3(68, -48, 0), "elbow_l": Vector3(8, 0, 0), "sword_l": Vector3(-184, -60, 0), "leg_l": Vector3(46, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[1.4, "out", {"torso": Vector3(-16, -38, 0), "head": Vector3(8, 26, 0), "sword_l": Vector3(-172, 0, 0)}],
	],
	# Chute de frente, com a sola da bota.
	"kick": [
		[0.34, "out", {"torso": Vector3(-12, 10, 0), "head": Vector3(6, -8, 0), "arm_r": Vector3(20, 0, 26), "arm_l": Vector3(20, 0, -26), "elbow_r": Vector3(60, 0, 0), "elbow_l": Vector3(60, 0, 0), "sword": Vector3(-160, 0, 0), "sword_l": Vector3(-160, 0, 0), "leg_l": Vector3(-10, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(64, 0, 0), "knee_r": Vector3(-104, 0, 0)}],
		[0.5, "lin", {"torso": Vector3(2, 8, 0), "leg_l": Vector3(-8, 0, 0), "knee_l": Vector3(-18, 0, 0), "leg_r": Vector3(86, 0, 0), "knee_r": Vector3(-112, 0, 0)}],
		[0.58, "in", {"torso": Vector3(26, -10, 0), "head": Vector3(-16, 10, 0), "arm_r": Vector3(6, 0, 48), "arm_l": Vector3(6, 0, -48), "elbow_r": Vector3(40, 0, 0), "elbow_l": Vector3(40, 0, 0), "sword": Vector3(-150, 0, 0), "sword_l": Vector3(-150, 0, 0), "leg_l": Vector3(-10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(98, 0, 0), "knee_r": Vector3(-6, 0, 0)}],
		[0.66, "lin", {"torso": Vector3(28, -10, 0), "leg_l": Vector3(-10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(98, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
		[0.88, "io", {"torso": Vector3(-10, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0), "leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(18, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
	],
	# Espalha armadilhas com um giro de braço rente ao chão.
	"traps": [
		[0.34, "out", {"torso": Vector3(-26, 46, 0), "head": Vector3(10, -36, 0), "arm_l": Vector3(30, 0, -20), "elbow_l": Vector3(60, 0, 0), "arm_r": Vector3(54, 56, 0), "elbow_r": Vector3(52, 0, 0), "sword": Vector3(-170, 0, 0), "sword_l": Vector3(-170, 0, 0), "leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-58, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.5, "lin", {"torso": Vector3(-32, 54, 0)}],
		[0.66, "in", {"torso": Vector3(-36, -40, 0), "head": Vector3(18, 34, 0), "arm_r": Vector3(44, -60, 0), "elbow_r": Vector3(6, 0, 0), "leg_l": Vector3(48, 0, 0), "knee_l": Vector3(-64, 0, 0), "leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[1.1, "io", {"torso": Vector3(-8, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0), "leg_l": Vector3(16, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
	],
	# Descarrega as duas para o alto.
	"rain": [
		[0.5, "out", {"torso": Vector3(12, 0, 0), "head": Vector3(22, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0), "leg_l": Vector3(20, 0, -12), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(6, 0, 14), "knee_r": Vector3(-34, 0, 0)}],
		[0.79, "lin", {"torso": Vector3(14, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[0.87, "out", {"torso": Vector3(8, -8, 0), "arm_r": Vector3(146, 0, 14), "elbow_r": Vector3(44, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.0, "io", {"torso": Vector3(14, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.12, "out", {"torso": Vector3(8, 8, 0), "arm_l": Vector3(146, 0, -14), "elbow_l": Vector3(44, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[1.25, "io", {"torso": Vector3(14, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[1.37, "out", {"torso": Vector3(8, -8, 0), "arm_r": Vector3(146, 0, 14), "elbow_r": Vector3(44, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.5, "io", {"torso": Vector3(14, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0)}],
		[1.62, "out", {"torso": Vector3(8, 8, 0), "arm_l": Vector3(146, 0, -14), "elbow_l": Vector3(44, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[1.75, "io", {"torso": Vector3(14, 0, 0), "arm_l": Vector3(168, 0, -8), "elbow_l": Vector3(4, 0, 0), "sword_l": Vector3(-180, 0, 0), "arm_r": Vector3(168, 0, 8), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[2.2, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0)}],
	],
	# Salto rasante para a direita dele; para a esquerda, mirrored().
	"side": [
		[0.08, "out", {"pos": Vector3(0, 0.04, 0), "torso": Vector3(-22, -16, -16), "head": Vector3(8, 14, 8), "arm_r": Vector3(40, 0, 24), "arm_l": Vector3(40, 0, -24), "elbow_r": Vector3(70, 0, 0), "elbow_l": Vector3(70, 0, 0), "sword": Vector3(-170, 0, 0), "sword_l": Vector3(-170, 0, 0), "leg_l": Vector3(16, 0, -10), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(44, 0, 14), "knee_r": Vector3(-70, 0, 0)}],
		[0.26, "out", {"pos": Vector3(0, 0.3, 0), "torso": Vector3(-34, -10, -30), "head": Vector3(16, 10, 20), "leg_l": Vector3(44, 0, -8), "knee_l": Vector3(-76, 0, 0), "leg_r": Vector3(50, 0, 8), "knee_r": Vector3(-88, 0, 0)}],
		[0.4, "in", {"pos": Vector3(0, 0, 0), "torso": Vector3(-30, 0, 10), "head": Vector3(18, 0, -6), "leg_l": Vector3(34, 0, -12), "knee_l": Vector3(-62, 0, 0), "leg_r": Vector3(24, 0, 14), "knee_r": Vector3(-44, 0, 0)}],
		[0.45, "lin", {"pos": Vector3(0, 0, 0), "torso": Vector3(-20, 0, 4)}],
	],
	# Salto para trás, sem tirar os olhos da presa.
	"hop": [
		[0.1, "out", {"pos": Vector3(0, 0.16, 0), "torso": Vector3(-26, 0, 0), "head": Vector3(18, 0, 0), "arm_r": Vector3(62, 0, 20), "arm_l": Vector3(62, 0, -20), "elbow_r": Vector3(50, 0, 0), "elbow_l": Vector3(50, 0, 0), "sword": Vector3(-176, 0, 0), "sword_l": Vector3(-176, 0, 0), "leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.26, "lin", {"pos": Vector3(0, 0.26, 0), "torso": Vector3(-18, 0, 0), "leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-76, 0, 0), "leg_r": Vector3(10, 0, 0), "knee_r": Vector3(-70, 0, 0)}],
		[0.4, "in", {"pos": Vector3(0, 0, 0), "torso": Vector3(-34, 0, 0), "head": Vector3(26, 0, 0), "leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-62, 0, 0), "leg_r": Vector3(-22, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.45, "lin", {"pos": Vector3(0, 0, 0)}],
	],
	# Um joelho em terra: arma uma besta com a mão da outra, depois troca. É a hora de bater nele.
	"reload": [
		[0.35, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(-10, 0, 0), "arm_r": Vector3(52, 0, -4), "elbow_r": Vector3(58, 0, 0), "sword": Vector3(-196, 0, 0), "arm_l": Vector3(52, 0, 4), "elbow_l": Vector3(58, 0, 0), "sword_l": Vector3(-196, 0, 0), "leg_l": Vector3(82, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[0.7, "io", {"torso": Vector3(-26, -10, 0), "head": Vector3(-16, 6, 0), "arm_r": Vector3(64, 10, 0), "elbow_r": Vector3(40, 0, 0), "arm_l": Vector3(66, -30, 0), "elbow_l": Vector3(36, 0, 0), "leg_l": Vector3(82, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[1.05, "in", {"torso": Vector3(-10, -18, 0), "arm_l": Vector3(40, -18, 0), "elbow_l": Vector3(92, 0, 0)}],
		[1.3, "io", {"torso": Vector3(-26, 10, 0), "head": Vector3(-16, -6, 0), "arm_l": Vector3(64, -10, 0), "elbow_l": Vector3(40, 0, 0), "arm_r": Vector3(66, 30, 0), "elbow_r": Vector3(36, 0, 0), "leg_l": Vector3(82, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[1.7, "in", {"torso": Vector3(-10, 18, 0), "arm_r": Vector3(40, 18, 0), "elbow_r": Vector3(92, 0, 0)}],
		[1.95, "io", {"torso": Vector3(-14, 0, 0), "head": Vector3(6, 0, 0), "arm_r": Vector3(52, 0, -4), "elbow_r": Vector3(58, 0, 0), "sword": Vector3(-196, 0, 0), "arm_l": Vector3(52, 0, 4), "elbow_l": Vector3(58, 0, 0), "sword_l": Vector3(-196, 0, 0), "leg_l": Vector3(82, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-88, 0, 0)}],
		[2.35, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0), "leg_l": Vector3(16, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
	],
	# Cruza as bestas no peito; no atrito os virotes pegam fogo (1,2 s) e ele abre os braços.
	"enrage": [
		[0.5, "out", {"torso": Vector3(-24, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(66, 34, 0), "arm_l": Vector3(66, -34, 0), "elbow_r": Vector3(84, 0, 0), "elbow_l": Vector3(84, 0, 0), "sword": Vector3(-196, 0, 0), "sword_l": Vector3(-196, 0, 0), "leg_l": Vector3(20, 0, -12), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(6, 0, 14), "knee_r": Vector3(-34, 0, 0)}],
		[1.05, "lin", {"torso": Vector3(-34, 0, 0), "head": Vector3(-18, 0, 0), "arm_r": Vector3(70, 40, 0), "arm_l": Vector3(70, -40, 0), "elbow_r": Vector3(90, 0, 0), "elbow_l": Vector3(90, 0, 0), "sword": Vector3(-196, 0, 0), "sword_l": Vector3(-196, 0, 0)}],
		[1.22, "in", {"torso": Vector3(16, 0, 0), "head": Vector3(14, 0, 0), "arm_r": Vector3(70, -40, 40), "arm_l": Vector3(70, 40, -40), "elbow_r": Vector3(20, 0, 0), "elbow_l": Vector3(20, 0, 0), "sword": Vector3(-170, 0, 0), "sword_l": Vector3(-170, 0, 0)}],
		[1.7, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(20, 0, 0), "arm_r": Vector3(76, -48, 44), "arm_l": Vector3(76, 48, -44), "elbow_r": Vector3(14, 0, 0), "elbow_l": Vector3(14, 0, 0), "sword": Vector3(-166, 0, 0), "sword_l": Vector3(-166, 0, 0)}],
		[2.15, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(38, 0, 8), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(38, 0, -8), "elbow_l": Vector3(46, 0, 0), "sword_l": Vector3(-170, 0, 0)}],
	],
	# À espera: uma besta caída ao lado do corpo, a outra no ombro. Começa e termina igual.
	"stand": [
		[0.0, "lin", {"torso": Vector3(-2, -8, 0), "head": Vector3(-4, 8, 0), "arm_r": Vector3(12, 0, 14), "elbow_r": Vector3(18, 0, 0), "sword": Vector3(-168, 0, 0), "arm_l": Vector3(34, 0, -10), "elbow_l": Vector3(92, 0, 0), "sword_l": Vector3(-238, 0, 0), "leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
		[1.5, "io", {"torso": Vector3(-5, -6, 0), "head": Vector3(-8, 2, 0), "arm_r": Vector3(8, 0, 16), "elbow_r": Vector3(18, 0, 0), "sword": Vector3(-168, 0, 0), "arm_l": Vector3(34, 0, -10), "elbow_l": Vector3(92, 0, 0), "sword_l": Vector3(-238, 0, 0), "leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
		[3.0, "io", {"torso": Vector3(-2, -8, 0), "head": Vector3(-4, 8, 0), "arm_r": Vector3(12, 0, 14), "elbow_r": Vector3(18, 0, 0), "sword": Vector3(-168, 0, 0), "arm_l": Vector3(34, 0, -10), "elbow_l": Vector3(92, 0, 0), "sword_l": Vector3(-238, 0, 0), "leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-8, 0, 0)}],
	],
	# Ergue a besta devagar e a aponta para a presa enquanto fala.
	"present": [
		[0.4, "io", {"torso": Vector3(0, -22, 0), "head": Vector3(-2, 18, 0), "arm_r": Vector3(40, 0, 16), "elbow_r": Vector3(60, 0, 0), "sword": Vector3(-170, 0, 0), "arm_l": Vector3(30, 0, -12), "elbow_l": Vector3(70, 0, 0), "sword_l": Vector3(-200, 0, 0), "leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-16, 0, 0)}],
		[0.9, "out", {"torso": Vector3(-4, 26, 0), "head": Vector3(0, -22, 0), "arm_r": Vector3(94, -26, 0), "elbow_r": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[2.4, "io", {"torso": Vector3(-7, 28, 0), "head": Vector3(-3, -24, 6), "arm_r": Vector3(96, -28, 0), "elbow_r": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0)}],
		[4.0, "io", {"torso": Vector3(-4, 26, 0), "head": Vector3(0, -22, -2), "arm_r": Vector3(94, -26, 0), "elbow_r": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0)}],
	],
	# Cai de joelhos, tenta erguer a besta e dobra sobre si mesmo.
	"death": [
		[0.2, "out", {"torso": Vector3(20, 14, 0), "head": Vector3(24, 0, 0), "arm_r": Vector3(50, 0, 50), "arm_l": Vector3(50, 0, -50), "elbow_r": Vector3(30, 0, 0), "elbow_l": Vector3(30, 0, 0), "sword": Vector3(-150, 0, 0), "sword_l": Vector3(-150, 0, 0), "leg_l": Vector3(-16, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.6, "in", {"torso": Vector3(-24, 0, 0), "head": Vector3(-20, 0, 0), "arm_r": Vector3(18, 0, 18), "arm_l": Vector3(18, 0, -18), "elbow_r": Vector3(16, 0, 0), "elbow_l": Vector3(16, 0, 0), "sword": Vector3(-118, 0, 0), "sword_l": Vector3(-118, 0, 0), "pos": Vector3(0, 0, 0), "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(8, 0, 0), "knee_r": Vector3(-98, 0, 0)}],
		[1.1, "io", {"torso": Vector3(-8, 10, 0), "head": Vector3(6, -6, 0), "arm_r": Vector3(64, 0, 8), "elbow_r": Vector3(20, 0, 0), "sword": Vector3(-170, 0, 0), "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(8, 0, 0), "knee_r": Vector3(-98, 0, 0)}],
		[1.3, "lin", {"torso": Vector3(-10, 10, 0), "arm_r": Vector3(66, 0, 8)}],
		[1.9, "in", {"torso": Vector3(-58, 4, 6), "head": Vector3(-26, 0, 8), "arm_r": Vector3(44, 0, 18), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-100, 40, 0), "arm_l": Vector3(50, 0, -22), "elbow_l": Vector3(8, 0, 0), "sword_l": Vector3(-98, -40, 0), "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(8, 0, 0), "knee_r": Vector3(-98, 0, 0)}],
		[2.0, "lin", {"torso": Vector3(-58, 4, 6)}],
	],
	# Ajoelhado, com a postura quebrada: o do ghoul, com as bestas acima do chão.
	"broken": [
		[0.3, "in", {"sword": Vector3(-112, 0, 0), "sword_l": Vector3(-112, 0, 0), "pos": Vector3(0, -0.44, 0), "torso": Vector3(-26, 0, 0), "head": Vector3(-26, 0, 10), "arm_l": Vector3(20, 0, -14), "arm_r": Vector3(20, 0, 14),
			"elbow_l": Vector3(10, 0, 0), "elbow_r": Vector3(10, 0, 0), "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(8, 0, 0), "knee_r": Vector3(-98, 0, 0), "root": Vector3.ZERO}],
		[3.0, "lin", {"torso": Vector3(-20, 6, 0), "head": Vector3(-20, 0, -10)}],
	],
}

static var CLIPS := GhoulMoves.CLIPS.merged(OWN_CLIPS, true)
