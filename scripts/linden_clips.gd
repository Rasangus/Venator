class_name LindenClips
## PROVISÓRIO: movimentos de Van Der Linden até chegarem os do modelo definitivo. Mesmo formato de GhoulMoves.
## Em "sword" e "sword_l", -180 alinha a besta ao antebraço.

const AIM := Vector3(-180, 0, 0)

const CLIPS := {
	"twin": [
		[0.4, "out", {"torso": Vector3(-4, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(86, 4, 0), "elbow_r": Vector3(4, 0, 0), "sword": AIM, "arm_l": Vector3(70, -4, 0), "elbow_l": Vector3(14, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-28, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.69, "lin", {"torso": Vector3(-4, 4, 0), "arm_r": Vector3(86, 4, 0)}],
		[0.76, "out", {"torso": Vector3(4, -14, 0), "arm_r": Vector3(112, 4, 0)}],
		[1.03, "io", {"torso": Vector3(-4, -6, 0), "arm_r": Vector3(80, 4, 0), "arm_l": Vector3(86, -4, 0)}],
		[1.11, "out", {"torso": Vector3(4, 14, 0), "arm_l": Vector3(112, -4, 0)}],
		[1.38, "io", {"torso": Vector3(-4, 4, 0), "arm_l": Vector3(76, -4, 0), "arm_r": Vector3(86, 4, 0)}],
		[1.46, "out", {"torso": Vector3(4, -14, 0), "arm_r": Vector3(112, 4, 0)}],
		[1.8, "io", {"torso": Vector3(-4, 0, 0), "arm_r": Vector3(60, 4, 0)}],
	],
	"fan": [
		[0.5, "out", {"torso": Vector3(-22, 0, 0), "head": Vector3(18, 0, 0), "arm_r": Vector3(70, 50, 0), "elbow_r": Vector3(30, 0, 0), "sword": AIM, "arm_l": Vector3(70, -50, 0), "elbow_l": Vector3(30, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.86, "lin", {"torso": Vector3(-26, 0, 0)}],
		[0.96, "in", {"torso": Vector3(4, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(86, -34, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(86, 34, 0), "elbow_l": Vector3(4, 0, 0)}],
		[1.5, "io", {"torso": Vector3(-4, 0, 0), "arm_r": Vector3(50, -20, 0), "arm_l": Vector3(50, 20, 0)}],
	],
	"pierce": [
		[0.5, "out", {"torso": Vector3(-8, 0, 0), "head": Vector3(2, 0, 0), "arm_r": Vector3(86, 12, 0), "elbow_r": Vector3(4, 0, 0), "sword": AIM, "arm_l": Vector3(86, -12, 0), "elbow_l": Vector3(4, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-56, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[1.29, "lin", {"torso": Vector3(-12, 0, 0), "arm_r": Vector3(86, 12, 0), "arm_l": Vector3(86, -12, 0)}],
		[1.38, "out", {"torso": Vector3(18, 0, 0), "arm_r": Vector3(124, 12, 0), "arm_l": Vector3(124, -12, 0)}],
		[1.9, "io", {"torso": Vector3(-4, 0, 0), "arm_r": Vector3(50, 6, 0), "arm_l": Vector3(50, -6, 0)}],
	],
	"slash": [
		[0.34, "out", {"torso": Vector3(-8, -46, 0), "head": Vector3(6, 38, 0), "arm_r": Vector3(100, -50, 0), "elbow_r": Vector3(40, 0, 0), "sword": AIM, "arm_l": Vector3(40, 0, -16), "elbow_l": Vector3(50, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(28, 0, 0), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.54, "in", {"torso": Vector3(-28, 44, 0), "head": Vector3(20, -34, 0), "arm_r": Vector3(66, 46, 0), "elbow_r": Vector3(6, 0, 0), "arm_l": Vector3(100, 40, 0),
			"leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(44, 0, 0), "knee_r": Vector3(-48, 0, 0)}],
		[0.76, "lin", {"torso": Vector3(-20, 50, 0), "arm_l": Vector3(104, 50, 0)}],
		[0.95, "in", {"torso": Vector3(-30, -44, 0), "head": Vector3(22, 34, 0), "arm_l": Vector3(66, -46, 0), "elbow_l": Vector3(6, 0, 0), "arm_r": Vector3(20, 0, 20),
			"leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-48, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[1.3, "out", {"torso": Vector3(-26, -46, 0)}],
	],
	"kick": [
		[0.38, "out", {"torso": Vector3(-10, 0, 0), "head": Vector3(6, 0, 0), "arm_r": Vector3(20, 0, 40), "arm_l": Vector3(20, 0, -40), "leg_r": Vector3(80, 0, 0), "knee_r": Vector3(-110, 0, 0), "leg_l": Vector3(0, 0, 0), "knee_l": Vector3(-20, 0, 0)}],
		[0.56, "in", {"torso": Vector3(22, 0, 0), "head": Vector3(-10, 0, 0), "leg_r": Vector3(92, 0, 0), "knee_r": Vector3(-4, 0, 0), "leg_l": Vector3(-8, 0, 0), "knee_l": Vector3(-10, 0, 0)}],
		[0.85, "io", {"torso": Vector3(0, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-30, 0, 0), "leg_l": Vector3(-10, 0, 0), "knee_l": Vector3(-10, 0, 0)}],
	],
	"traps": [
		[0.36, "out", {"torso": Vector3(-10, 50, 0), "head": Vector3(0, -40, 0), "arm_l": Vector3(20, -40, -50), "elbow_l": Vector3(50, 0, 0),
			"leg_l": Vector3(-14, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(28, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.62, "in", {"torso": Vector3(-26, -40, 0), "head": Vector3(10, 34, 0), "arm_l": Vector3(80, 20, 0), "elbow_l": Vector3(4, 0, 0)}],
		[1.1, "io", {"torso": Vector3(-6, 0, 0), "head": Vector3(0, 0, 0), "arm_l": Vector3(30, 0, -10)}],
	],
	"rain": [
		[0.6, "out", {"torso": Vector3(14, 0, 0), "head": Vector3(30, 0, 0), "arm_r": Vector3(164, 0, 12), "elbow_r": Vector3(4, 0, 0), "sword": AIM, "arm_l": Vector3(164, 0, -12), "elbow_l": Vector3(4, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.79, "lin", {"arm_r": Vector3(164, 0, 12)}],
		[0.86, "out", {"arm_r": Vector3(140, 0, 20), "arm_l": Vector3(164, 0, -12)}],
		[1.04, "lin", {"arm_r": Vector3(164, 0, 12)}],
		[1.11, "out", {"arm_l": Vector3(140, 0, -20)}],
		[1.29, "lin", {"arm_l": Vector3(164, 0, -12)}],
		[1.36, "out", {"arm_r": Vector3(140, 0, 20)}],
		[1.54, "lin", {"arm_r": Vector3(164, 0, 12), "arm_l": Vector3(164, 0, -12)}],
		[1.61, "out", {"arm_l": Vector3(140, 0, -20)}],
		[2.2, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(40, 0, 10), "arm_l": Vector3(40, 0, -10)}],
	],
	# Para a direita dele; para a esquerda, a luta espelha.
	"side": [
		[0.1, "out", {"pos": Vector3(0, 0.2, 0), "torso": Vector3(-20, 0, -24), "arm_l": Vector3(50, 0, -50), "arm_r": Vector3(50, 0, 30)}],
		[0.32, "in", {"pos": Vector3(0, -0.28, 0), "torso": Vector3(-40, 0, -10)}],
		[0.45, "io", {"pos": Vector3(0, 0, 0), "torso": Vector3(-10, 0, 0)}],
	],
	"reload": [
		[0.35, "io", {"torso": Vector3(-40, 0, 0), "head": Vector3(-6, 0, 0), "arm_r": Vector3(50, 10, 0), "elbow_r": Vector3(20, 0, 0), "sword": AIM, "arm_l": Vector3(66, -10, 0), "elbow_l": Vector3(4, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(60, 0, -4), "knee_l": Vector3(-90, 0, 0), "leg_r": Vector3(0, 0, 4), "knee_r": Vector3(-90, 0, 0)}],
		[1.1, "io", {"torso": Vector3(-16, 0, 0), "arm_l": Vector3(30, -10, 0), "elbow_l": Vector3(86, 0, 0)}],
		[1.3, "in", {"torso": Vector3(-40, 0, 0), "arm_l": Vector3(50, -10, 0), "elbow_l": Vector3(20, 0, 0), "arm_r": Vector3(66, 10, 0), "elbow_r": Vector3(4, 0, 0)}],
		[2.0, "io", {"torso": Vector3(-16, 0, 0), "arm_r": Vector3(30, 10, 0), "elbow_r": Vector3(86, 0, 0)}],
		[2.4, "io", {"torso": Vector3(-4, 0, 0), "head": Vector3(0, 0, 0), "leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
	],
	"enrage": [
		[0.7, "io", {"torso": Vector3(-30, 0, 0), "head": Vector3(-10, 0, 0), "arm_r": Vector3(80, 46, 0), "elbow_r": Vector3(50, 0, 0), "sword": AIM, "arm_l": Vector3(80, -46, 0), "elbow_l": Vector3(50, 0, 0), "sword_l": AIM,
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[1.1, "lin", {"torso": Vector3(-36, 0, 0)}],
		[1.25, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(24, 0, 0), "arm_r": Vector3(70, -70, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(70, 70, 0), "elbow_l": Vector3(4, 0, 0)}],
		[2.1, "io", {"torso": Vector3(4, 0, 0), "head": Vector3(4, 0, 0)}],
	],
	# À espera: começa e termina igual.
	"stand": [
		[0.0, "lin", {"torso": Vector3(0, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(8, 0, 0), "sword": AIM, "sword_l": AIM}],
		[1.5, "io", {"torso": Vector3(3, 0, 0), "head": Vector3(-10, 0, 0)}],
		[3.0, "io", {"torso": Vector3(0, 0, 0), "head": Vector3(-14, 0, 0)}],
	],
	# Ergue uma besta, aponta para Matteo e segura.
	"present": [
		[0.0, "lin", {"torso": Vector3(0, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(8, 0, 0), "arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(8, 0, 0), "sword": AIM, "sword_l": AIM}],
		[0.5, "lin", {"head": Vector3(-14, 0, 0)}],
		[0.9, "out", {"torso": Vector3(-4, 20, 0), "head": Vector3(4, -16, 0), "arm_r": Vector3(84, 0, 0), "elbow_r": Vector3(4, 0, 0)}],
		[4.0, "lin", {"torso": Vector3(-4, 24, 0), "head": Vector3(8, -20, 0)}],
	],
	"death": [
		[0.25, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(30, 0, 0), "arm_l": Vector3(70, 0, -50), "arm_r": Vector3(70, 0, 50), "root": Vector3.ZERO}],
		[0.9, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(-20, 0, 0), "arm_l": Vector3(20, 0, -14), "arm_r": Vector3(20, 0, 14),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[1.7, "in", {"root": Vector3(88, 0, 0), "pos": Vector3(0, 0.16, -0.7), "torso": Vector3(4, 0, 0), "head": Vector3(-6, 0, 24), "arm_l": Vector3(10, 0, -74), "arm_r": Vector3(30, 0, 58),
			"leg_l": Vector3(20, 0, -8), "knee_l": Vector3(-44, 0, 0), "leg_r": Vector3(4, 0, 10), "knee_r": Vector3(-10, 0, 0)}],
	],
}
