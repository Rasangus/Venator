class_name PlayerMoves
## Golpes e animações de Matteo. Tempos em segundos.
## hit = [início, fim] do corte; chain = quando andar ou o próximo golpe pode sair (a esquiva sai a qualquer momento);
## lunge = [início, fim, velocidade] do avanço; stop = congelamento no impacto.

## Cada arma diz por qual golpe começa. Uma arma nova é uma entrada aqui, com clipes em CLIPS.

const WEAPONS := {
	"sabre": {
		"light": "light1", "heavy": "heavy",
		"attacks": {
			"light1": {
				"next": "light2", "hit": [0.14, 0.22], "chain": 0.28, "total": 0.46, "lunge": [0.08, 0.22, 5.5],
				"damage": 18.0, "posture": 12.0, "stamina": 14.0, "reach": 2.35, "arc": 130.0,
				"stop": 0.06, "shake": 0.22, "push": 3.0, "sound": "corte_leve", "heavy": false,
			},
			"light2": {
				"next": "light3", "hit": [0.13, 0.21], "chain": 0.28, "total": 0.46, "lunge": [0.06, 0.2, 5.5],
				"damage": 18.0, "posture": 12.0, "stamina": 14.0, "reach": 2.35, "arc": 130.0,
				"stop": 0.06, "shake": 0.22, "push": 3.0, "sound": "corte_leve", "heavy": false,
			},
			"light3": {
				"next": "light1", "hit": [0.25, 0.32], "chain": 0.42, "total": 0.62, "lunge": [0.14, 0.32, 7.5],
				"damage": 27.0, "posture": 20.0, "stamina": 18.0, "reach": 2.55, "arc": 80.0,
				"stop": 0.09, "shake": 0.35, "push": 6.0, "sound": "corte_leve", "heavy": false,
			},
			"heavy": {
				"next": "light1", "hit": [0.5, 0.6], "chain": 0.68, "total": 0.9, "lunge": [0.36, 0.56, 9.0],
				"damage": 42.0, "posture": 38.0, "stamina": 30.0, "reach": 2.7, "arc": 160.0,
				"stop": 0.13, "shake": 0.6, "push": 8.0, "sound": "corte_pesado", "heavy": true,
			},
		},
	},
}

const CLIPS := {
	# Corte da direita para a esquerda.
	"light1": [
		[0.09, "out", {"torso": Vector3(-4, -42, 0), "arm_r": Vector3(98, -72, 0), "elbow_r": Vector3(45, 0, 0),
			"sword": Vector3(-125, 80, 0), "arm_l": Vector3(25, 0, -25), "elbow_l": Vector3(50, 0, 0),
			"leg_l": Vector3(18, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.19, "io", {"torso": Vector3(-14, 46, 0), "arm_r": Vector3(68, 50, 0), "elbow_r": Vector3(8, 0, 0),
			"sword": Vector3(-172, 80, 0), "arm_l": Vector3(-35, 0, -30), "pos": Vector3(0, -0.07, 0),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(34, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.38, "out", {"torso": Vector3(-12, 52, 0), "arm_r": Vector3(62, 56, 0)}],
	],
	# Revés da esquerda para a direita.
	"light2": [
		[0.08, "out", {"torso": Vector3(-8, 52, 0), "arm_r": Vector3(92, 74, 0), "elbow_r": Vector3(55, 0, 0),
			"sword": Vector3(-125, -80, 0), "arm_l": Vector3(-20, 0, -25), "elbow_l": Vector3(40, 0, 0),
			"leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-22, 0, 0), "leg_l": Vector3(-16, 0, 0), "knee_l": Vector3(-14, 0, 0)}],
		[0.18, "io", {"torso": Vector3(-14, -40, 0), "arm_r": Vector3(84, -66, 0), "elbow_r": Vector3(6, 0, 0),
			"sword": Vector3(-172, -80, 0), "arm_l": Vector3(30, 0, -35), "pos": Vector3(0, -0.07, 0),
			"leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-16, 0, 0), "leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-34, 0, 0)}],
		[0.38, "out", {"torso": Vector3(-12, -46, 0), "arm_r": Vector3(80, -74, 0)}],
	],
	# Corte vertical.
	"light3": [
		[0.18, "out", {"torso": Vector3(12, -14, 0), "arm_r": Vector3(178, -8, 0), "elbow_r": Vector3(40, 0, 0),
			"sword": Vector3(-118, 0, 0), "arm_l": Vector3(60, 0, -20), "elbow_l": Vector3(50, 0, 0), "pos": Vector3(0, 0.05, 0),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[0.3, "in", {"torso": Vector3(-34, 12, 0), "arm_r": Vector3(52, 12, 0), "elbow_r": Vector3(4, 0, 0),
			"sword": Vector3(-165, 0, 0), "arm_l": Vector3(-40, 0, -25), "pos": Vector3(0, -0.16, 0),
			"leg_l": Vector3(48, 0, 0), "knee_l": Vector3(-52, 0, 0), "leg_r": Vector3(-34, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.5, "out", {"torso": Vector3(-36, 14, 0)}],
	],
	# Golpe carregado, girando o corpo inteiro.
	"heavy": [
		[0.28, "out", {"torso": Vector3(-10, -78, 0), "arm_r": Vector3(74, -82, 0), "elbow_r": Vector3(25, 0, 0),
			"sword": Vector3(-145, 80, 0), "arm_l": Vector3(70, 30, 0), "elbow_l": Vector3(60, 0, 0), "pos": Vector3(0, -0.16, 0),
			"leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-52, 0, 0), "leg_r": Vector3(-24, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[0.44, "io", {"torso": Vector3(-8, -86, 0), "arm_r": Vector3(80, -88, 0)}],
		[0.58, "io", {"torso": Vector3(-20, 74, 0), "arm_r": Vector3(80, 66, 0), "elbow_r": Vector3(2, 0, 0),
			"sword": Vector3(-178, 80, 0), "arm_l": Vector3(-45, 0, -40), "pos": Vector3(0, -0.2, 0),
			"leg_l": Vector3(-34, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(50, 0, 0), "knee_r": Vector3(-56, 0, 0)}],
		[0.8, "out", {"torso": Vector3(-18, 84, 0), "arm_r": Vector3(70, 76, 0)}],
	],
	# Salto rasante: os dois pés saem do chão e ele pousa na perna da frente.
	"dodge": [
		[0.07, "out", {"torso": Vector3(-34, 0, 0), "head": Vector3(22, 0, 0), "pos": Vector3(0, 0.1, 0), "arm_r": Vector3(-42, 0, 26), "arm_l": Vector3(-46, 0, -28),
			"elbow_l": Vector3(34, 0, 0), "elbow_r": Vector3(24, 0, 0), "sword": Vector3(-90, 0, 0),
			"leg_l": Vector3(74, 0, 0), "knee_l": Vector3(-78, 0, 0), "leg_r": Vector3(-36, 0, 0), "knee_r": Vector3(-24, 0, 0)}],
		[0.2, "lin", {"pos": Vector3(0, 0.13, 0), "torso": Vector3(-30, 0, 0), "leg_l": Vector3(62, 0, 0), "knee_l": Vector3(-44, 0, 0),
			"leg_r": Vector3(-46, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.3, "in", {"pos": Vector3.ZERO, "torso": Vector3(-26, 0, 0), "leg_l": Vector3(44, 0, 0), "knee_l": Vector3(-52, 0, 0),
			"leg_r": Vector3(-30, 0, 0), "knee_r": Vector3(-62, 0, 0), "arm_l": Vector3(-10, 0, -24), "arm_r": Vector3(-12, 0, 22)}],
		[0.44, "io", {"torso": Vector3(-8, 0, 0), "head": Vector3.ZERO, "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-14, 0, 0),
			"leg_r": Vector3(-2, 0, 0), "knee_r": Vector3(-18, 0, 0), "arm_l": Vector3(4, 0, -12), "arm_r": Vector3(6, 0, 12)}],
	],
	"backstep": [
		[0.1, "out", {"torso": Vector3(-26, 0, 0), "pos": Vector3(0, 0.1, 0), "arm_r": Vector3(40, -20, 20), "arm_l": Vector3(30, 0, -35),
			"leg_l": Vector3(48, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-60, 0, 0)}],
		[0.28, "in", {"pos": Vector3(0, -0.16, 0), "leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-50, 0, 0),
			"leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.44, "io", {"pos": Vector3.ZERO, "torso": Vector3(-4, 0, 0)}],
	],
	# Lâmina atravessada diante do corpo.
	"parry": [
		[0.05, "out", {"torso": Vector3(-4, 16, 0), "arm_r": Vector3(72, 8, 0), "elbow_r": Vector3(42, 0, 0), "sword": Vector3(-90, 0, 72),
			"arm_l": Vector3(50, -12, 0), "elbow_l": Vector3(70, 0, 0), "leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-26, 0, 0),
			"leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-14, 0, 0), "pos": Vector3(0, -0.06, 0)}],
		[0.22, "out", {"torso": Vector3(-6, -24, 0), "arm_r": Vector3(84, -40, 0)}],
		[0.46, "io", {"torso": Vector3(0, -6, 0), "arm_r": Vector3(40, -14, 0), "sword": Vector3(-72, 0, 20)}],
	],
	"heal": [
		[0.3, "io", {"arm_l": Vector3(74, -28, 0), "elbow_l": Vector3(112, 0, 0), "torso": Vector3(4, -8, 0), "sword": Vector3(-95, 0, 20)}],
		[0.75, "io", {"torso": Vector3(16, -8, 0), "arm_l": Vector3(86, -28, 0)}],
		[1.1, "io", {"torso": Vector3(0, 0, 0), "arm_l": Vector3(20, 0, -8), "elbow_l": Vector3(20, 0, 0)}],
	],
	"hurt": [
		[0.06, "out", {"torso": Vector3(22, 24, 0), "arm_r": Vector3(-10, 0, 40), "arm_l": Vector3(10, 0, -45), "pos": Vector3(0, -0.08, 0),
			"leg_l": Vector3(-26, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(18, 0, 0), "knee_r": Vector3(-26, 0, 0)}],
		[0.42, "io", {"torso": Vector3(-4, 0, 0), "pos": Vector3.ZERO, "arm_r": Vector3(8, 0, 9), "arm_l": Vector3(0, 0, -7)}],
	],
	# Crava a estaca com a mão esquerda, apoiada pelo joelho.
	"stake": [
		[0.3, "out", {"torso": Vector3(10, -18, 0), "arm_l": Vector3(165, 0, 0), "elbow_l": Vector3(45, 0, 0), "arm_r": Vector3(-20, 0, 30),
			"leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-30, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[0.42, "in", {"torso": Vector3(-62, 20, 0), "arm_l": Vector3(74, -14, 0), "elbow_l": Vector3(4, 0, 0), "pos": Vector3(0, -0.36, 0),
			"leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-76, 0, 0)}],
		[0.75, "lin", {"torso": Vector3(-64, 20, 0)}],
		[1.0, "io", {"torso": Vector3.ZERO, "arm_l": Vector3(10, 0, -7), "elbow_l": Vector3(12, 0, 0), "pos": Vector3.ZERO,
			"leg_l": Vector3.ZERO, "knee_l": Vector3.ZERO, "leg_r": Vector3.ZERO, "knee_r": Vector3.ZERO}],
	],
	"death": [
		[0.5, "out", {"pos": Vector3(0, -0.42, 0), "torso": Vector3(-20, 10, 0), "arm_r": Vector3(10, 0, 20), "arm_l": Vector3(30, 0, -10),
			"leg_l": Vector3(5, 0, 0), "knee_l": Vector3(-92, 0, 0), "leg_r": Vector3(5, 0, 0), "knee_r": Vector3(-92, 0, 0), "root": Vector3.ZERO}],
		[1.1, "in", {"root": Vector3(-88, 0, 0), "pos": Vector3(0, 0.14, 0.5), "torso": Vector3(-6, 10, 0),
			"arm_r": Vector3(120, 0, 30), "arm_l": Vector3(80, 0, -40), "knee_l": Vector3(-20, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
	],
}
