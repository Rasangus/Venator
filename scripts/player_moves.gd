class_name PlayerMoves
## Golpes e animações de Matteo. Tempos em segundos.
## hit = [início, fim] do corte; chain = quando andar ou o próximo golpe pode sair (a esquiva sai a qualquer momento);
## lunge = [início, fim, velocidade] do avanço; stop = congelamento no impacto.

## Cada arma diz por qual golpe começa. Uma arma nova é uma entrada aqui, com clipes em CLIPS.
## carry = pose de andar com ela; trail = [base, ponta] do rastro da lâmina.

const WEAPONS := {
	"sabre": {
		"id": "sabre", "name": "Sabre", "scene": preload("res://scenes/weapons/sabre.tscn"),
		"carry": {}, "trail": [Vector3(0, 0.3, 0), Vector3(0, 1.09, 0.07)],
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
	# Lento. Derruba a postura muito mais rápido e interrompe o inimigo até no golpe leve.
	"machado": {
		"id": "machado", "name": "Machado", "scene": preload("res://scenes/weapons/machado.tscn"),
		"carry": {"sword": Vector3(-62, 0, 0), "elbow_r": Vector3(34, 0, 0)},
		"trail": [Vector3(0, 0.6, -0.25), Vector3(0, 1.05, -0.3)],
		"light": "axe1", "heavy": "axe_heavy",
		"attacks": {
			"axe1": {
				"next": "axe2", "hit": [0.36, 0.46], "chain": 0.58, "total": 0.85, "lunge": [0.24, 0.42, 6.0],
				"damage": 38.0, "posture": 52.0, "stamina": 20.0, "reach": 2.45, "arc": 110.0,
				"stop": 0.1, "shake": 0.4, "push": 6.0, "sound": "corte_pesado", "heavy": true,
			},
			"axe2": {
				"next": "axe1", "hit": [0.34, 0.44], "chain": 0.58, "total": 0.85, "lunge": [0.22, 0.4, 6.0],
				"damage": 38.0, "posture": 52.0, "stamina": 20.0, "reach": 2.45, "arc": 110.0,
				"stop": 0.1, "shake": 0.4, "push": 6.0, "sound": "corte_pesado", "heavy": true,
			},
			"axe_heavy": {
				"next": "axe1", "hit": [0.66, 0.76], "chain": 0.9, "total": 1.15, "lunge": [0.5, 0.7, 8.5],
				"damage": 64.0, "posture": 80.0, "stamina": 36.0, "reach": 2.7, "arc": 90.0,
				"stop": 0.17, "shake": 0.8, "push": 9.0, "sound": "corte_pesado", "heavy": true,
			},
		},
	},
	# A mais lenta, com o maior dano e alcance; varre vários inimigos.
	"claymore": {
		"id": "claymore", "name": "Claymore", "scene": preload("res://scenes/weapons/claymore.tscn"),
		"carry": {"arm_r": Vector3(38, 0, 12), "elbow_r": Vector3(88, 0, 0), "sword": Vector3(34, 0, 0)},
		"trail": [Vector3(0, 0.5, 0), Vector3(0, 1.6, 0)],
		"light": "clay1", "heavy": "clay_heavy",
		"attacks": {
			"clay1": {
				"next": "clay2", "hit": [0.46, 0.58], "chain": 0.72, "total": 1.0, "lunge": [0.32, 0.52, 5.5],
				"damage": 50.0, "posture": 26.0, "stamina": 25.0, "reach": 3.3, "arc": 150.0,
				"stop": 0.11, "shake": 0.45, "push": 7.0, "sound": "corte_pesado", "heavy": false,
			},
			"clay2": {
				"next": "clay1", "hit": [0.44, 0.56], "chain": 0.72, "total": 1.0, "lunge": [0.3, 0.5, 5.5],
				"damage": 50.0, "posture": 26.0, "stamina": 25.0, "reach": 3.3, "arc": 150.0,
				"stop": 0.11, "shake": 0.45, "push": 7.0, "sound": "corte_pesado", "heavy": false,
			},
			"clay_heavy": {
				"next": "clay1", "hit": [0.78, 0.88], "chain": 1.02, "total": 1.3, "lunge": [0.6, 0.82, 8.0],
				"damage": 84.0, "posture": 45.0, "stamina": 42.0, "reach": 3.6, "arc": 70.0,
				"stop": 0.18, "shake": 0.9, "push": 10.0, "sound": "corte_pesado", "heavy": true,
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
	# Cambaleia com a mão no peito, cai de joelhos, solta a arma e tomba para a frente.
	"death": [
		[0.14, "out", {"torso": Vector3(24, 14, 0), "head": Vector3(26, 0, 0), "arm_r": Vector3(-16, 0, 46), "arm_l": Vector3(20, 0, -46), "elbow_r": Vector3(24, 0, 0),
			"elbow_l": Vector3(30, 0, 0), "leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-18, 0, 0), "leg_r": Vector3(22, 0, 0), "knee_r": Vector3(-30, 0, 0), "root": Vector3.ZERO, "pos": Vector3.ZERO}],
		[0.55, "io", {"torso": Vector3(-30, -10, 0), "head": Vector3(-16, 0, 0), "arm_l": Vector3(44, -38, 0), "elbow_l": Vector3(104, 0, 0), "arm_r": Vector3(14, 0, 20), "elbow_r": Vector3(18, 0, 0),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.92, "in", {"pos": Vector3(0, -0.42, 0), "torso": Vector3(-12, 6, 0), "head": Vector3(-30, 0, 6), "arm_r": Vector3(4, 0, 14), "elbow_r": Vector3(10, 0, 0),
			"leg_l": Vector3(5, 0, 0), "knee_l": Vector3(-94, 0, 0), "leg_r": Vector3(5, 0, 0), "knee_r": Vector3(-94, 0, 0)}],
		[1.4, "io", {"torso": Vector3(8, 8, 6), "head": Vector3(22, 0, 10), "arm_l": Vector3(8, 0, -14), "elbow_l": Vector3(16, 0, 0), "root": Vector3.ZERO, "pos": Vector3(0, -0.42, 0),
			"knee_l": Vector3(-94, 0, 0), "knee_r": Vector3(-94, 0, 0)}],
		[1.84, "in", {"root": Vector3(-88, 0, 0), "pos": Vector3(0, 0.14, 0.5), "torso": Vector3(-4, 12, 0), "head": Vector3(8, 52, 0),
			"arm_r": Vector3(128, 0, 34), "elbow_r": Vector3(24, 0, 0), "arm_l": Vector3(26, 0, -38), "elbow_l": Vector3(34, 0, 0),
			"leg_l": Vector3(4, 0, -6), "knee_l": Vector3(-34, 0, 0), "leg_r": Vector3(-2, 0, 8), "knee_r": Vector3(-22, 0, 0)}],
		[1.94, "out", {"pos": Vector3(0, 0.19, 0.5), "knee_l": Vector3(-44, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[2.1, "in", {"pos": Vector3(0, 0.14, 0.5), "knee_l": Vector3(-10, 0, 0), "knee_r": Vector3(-4, 0, 0)}],
	],
	# Queda em um buraco: braços e pernas se debatem enquanto o corpo tomba.
	"fall": [
		[0.18, "out", {"root": Vector3(-24, 0, 0), "pos": Vector3.ZERO, "torso": Vector3(14, 0, 0), "head": Vector3(20, 0, 0), "arm_l": Vector3(150, 0, -40), "arm_r": Vector3(120, 0, 60), "elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(20, 0, 0),
			"leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-60, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-50, 0, 0)}],
		[0.42, "io", {"arm_l": Vector3(70, 0, -80), "arm_r": Vector3(170, 0, 30), "leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(56, 0, 0), "knee_r": Vector3(-70, 0, 0)}],
		[0.66, "io", {"arm_l": Vector3(170, 0, -30), "arm_r": Vector3(70, 0, 80), "leg_l": Vector3(56, 0, 0), "knee_l": Vector3(-70, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-40, 0, 0)}],
		[0.9, "io", {"arm_l": Vector3(70, 0, -80), "arm_r": Vector3(170, 0, 30), "leg_l": Vector3(-20, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(56, 0, 0), "knee_r": Vector3(-70, 0, 0)}],
		[1.3, "io", {"root": Vector3(-120, 0, 0), "arm_l": Vector3(160, 0, -40), "arm_r": Vector3(80, 0, 70)}],
	],
	# Renasce ajoelhado, apoiado na arma; ergue a cabeça e se levanta.
	"wake": [
		[0.0, "lin", {"root": Vector3.ZERO, "pos": Vector3(0, -0.36, 0), "torso": Vector3(-38, 0, 0), "head": Vector3(-24, 0, 0), "arm_l": Vector3(34, 0, -6), "elbow_l": Vector3(40, 0, 0),
			"arm_r": Vector3(58, -6, 0), "elbow_r": Vector3(26, 0, 0), "sword": Vector3(-226, 0, 0),
			"leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-78, 0, 0)}],
		[0.6, "lin", {"torso": Vector3(-34, 0, 0), "head": Vector3(-18, 0, 0), "pos": Vector3(0, -0.36, 0), "sword": Vector3(-226, 0, 0), "leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-88, 0, 0),
			"leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-78, 0, 0), "arm_r": Vector3(58, -6, 0)}],
		[0.95, "io", {"torso": Vector3(-26, 0, 0), "head": Vector3(22, 0, 0)}],
		[1.4, "io", {"torso": Vector3(-22, 0, 0), "head": Vector3(8, 0, 0), "pos": Vector3(0, -0.1, 0), "leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-52, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-30, 0, 0),
			"sword": Vector3(-170, 0, 0), "arm_r": Vector3(40, 0, 6), "arm_l": Vector3(16, 0, -10), "elbow_l": Vector3(24, 0, 0)}],
		[1.75, "io", {"torso": Vector3(-2, 0, 0), "head": Vector3.ZERO, "pos": Vector3.ZERO, "leg_l": Vector3(8, 0, 0), "knee_l": Vector3(-12, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-10, 0, 0),
			"sword": Vector3(-90, 0, 0), "arm_r": Vector3(14, 0, 8)}],
	],
	# Machadada do ombro direito para baixo.
	"axe1": [
		[0.26, "out", {"torso": Vector3(6, -54, 0), "arm_r": Vector3(150, -50, 0), "elbow_r": Vector3(50, 0, 0), "sword": Vector3(-110, 40, 0), "arm_l": Vector3(120, -10, 0), "elbow_l": Vector3(70, 0, 0), "pos": Vector3(0, 0.02, 0), "leg_l": Vector3(-28, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.34, "lin", {"torso": Vector3(8, -60, 0)}],
		[0.44, "in", {"torso": Vector3(-28, 42, 0), "arm_r": Vector3(54, 40, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-168, 45, 0), "arm_l": Vector3(40, -20, 0), "elbow_l": Vector3(30, 0, 0), "pos": Vector3(0, -0.14, 0), "leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.72, "out", {"torso": Vector3(-30, 48, 0), "arm_r": Vector3(44, 44, 0)}],
	],
	# Volta, da esquerda para a direita.
	"axe2": [
		[0.24, "out", {"torso": Vector3(0, 58, 0), "arm_r": Vector3(118, 70, 0), "elbow_r": Vector3(60, 0, 0), "sword": Vector3(-115, -60, 0), "arm_l": Vector3(70, -30, 0), "elbow_l": Vector3(60, 0, 0), "pos": Vector3(0, 0, 0), "leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.32, "lin", {"torso": Vector3(2, 62, 0)}],
		[0.42, "in", {"torso": Vector3(-20, -44, 0), "arm_r": Vector3(70, -58, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-170, -70, 0), "arm_l": Vector3(30, 0, -35), "elbow_l": Vector3(30, 0, 0), "pos": Vector3(0, -0.12, 0), "leg_l": Vector3(-28, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.72, "out", {"torso": Vector3(-20, -50, 0), "arm_r": Vector3(62, -66, 0)}],
	],
	# Machado erguido com as duas mãos.
	"axe_heavy": [
		[0.42, "out", {"torso": Vector3(20, -10, 0), "arm_r": Vector3(188, -6, 0), "elbow_r": Vector3(56, 0, 0), "sword": Vector3(-82, 0, 0), "arm_l": Vector3(178, 10, 0), "elbow_l": Vector3(60, 0, 0), "pos": Vector3(0, 0.06, 0), "leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[0.6, "lin", {"torso": Vector3(24, -12, 0), "arm_r": Vector3(194, -6, 0)}],
		[0.74, "in", {"torso": Vector3(-44, 8, 0), "arm_r": Vector3(48, 8, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-165, 0, 0), "arm_l": Vector3(48, -16, 0), "elbow_l": Vector3(10, 0, 0), "pos": Vector3(0, -0.24, 0), "leg_l": Vector3(58, 0, 0), "knee_l": Vector3(-66, 0, 0), "leg_r": Vector3(-36, 0, 0), "knee_r": Vector3(-28, 0, 0)}],
		[1.05, "out", {"torso": Vector3(-46, 8, 0)}],
	],
	# Varrida larga da direita para a esquerda.
	"clay1": [
		[0.32, "out", {"torso": Vector3(-4, -72, 0), "arm_r": Vector3(82, -74, 0), "elbow_r": Vector3(36, 0, 0), "sword": Vector3(-135, 80, 0), "arm_l": Vector3(84, 40, 0), "elbow_l": Vector3(50, 0, 0), "pos": Vector3(0, -0.1, 0), "leg_l": Vector3(-28, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.43, "lin", {"torso": Vector3(-6, -80, 0)}],
		[0.57, "io", {"torso": Vector3(-16, 70, 0), "arm_r": Vector3(76, 62, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-176, 80, 0), "arm_l": Vector3(70, -10, 0), "elbow_l": Vector3(40, 0, 0), "pos": Vector3(0, -0.18, 0), "leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.86, "out", {"torso": Vector3(-16, 80, 0), "arm_r": Vector3(68, 70, 0)}],
	],
	"clay2": [
		[0.3, "out", {"torso": Vector3(-4, 74, 0), "arm_r": Vector3(84, 76, 0), "elbow_r": Vector3(46, 0, 0), "sword": Vector3(-130, -80, 0), "arm_l": Vector3(60, -20, 0), "elbow_l": Vector3(60, 0, 0), "pos": Vector3(0, -0.1, 0), "leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-22, 0, 0)}],
		[0.41, "lin", {"torso": Vector3(-6, 80, 0)}],
		[0.55, "io", {"torso": Vector3(-16, -62, 0), "arm_r": Vector3(82, -68, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-176, -80, 0), "arm_l": Vector3(60, 10, -20), "elbow_l": Vector3(40, 0, 0), "pos": Vector3(0, -0.18, 0), "leg_l": Vector3(-28, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(40, 0, 0), "knee_r": Vector3(-44, 0, 0)}],
		[0.86, "out", {"torso": Vector3(-16, -72, 0), "arm_r": Vector3(76, -76, 0)}],
	],
	# Claymore erguida e cravada à frente.
	"clay_heavy": [
		[0.5, "out", {"torso": Vector3(20, -10, 0), "arm_r": Vector3(188, -6, 0), "elbow_r": Vector3(56, 0, 0), "sword": Vector3(-82, 0, 0), "arm_l": Vector3(178, 10, 0), "elbow_l": Vector3(60, 0, 0), "pos": Vector3(0, 0.06, 0), "leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-46, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[0.72, "lin", {"torso": Vector3(24, -12, 0), "arm_r": Vector3(194, -6, 0)}],
		[0.86, "in", {"torso": Vector3(-44, 8, 0), "arm_r": Vector3(54, 8, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-165, 0, 0), "arm_l": Vector3(54, -16, 0), "elbow_l": Vector3(10, 0, 0), "pos": Vector3(0, -0.24, 0), "leg_l": Vector3(58, 0, 0), "knee_l": Vector3(-66, 0, 0), "leg_r": Vector3(-36, 0, 0), "knee_r": Vector3(-28, 0, 0)}],
		[1.2, "out", {"torso": Vector3(-46, 8, 0)}],
	],
	# Arremessa o fogo grego com a mão esquerda, por cima do ombro.
	"throw": [
		[0.2, "out", {"torso": Vector3(14, 44, 0), "arm_l": Vector3(186, 0, -16), "elbow_l": Vector3(62, 0, 0), "arm_r": Vector3(40, 0, 24),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[0.34, "in", {"torso": Vector3(-24, -36, 0), "arm_l": Vector3(84, -10, 0), "elbow_l": Vector3(4, 0, 0), "arm_r": Vector3(-26, 0, 28),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-16, 0, 0)}],
		[0.58, "out", {"torso": Vector3(-26, -42, 0), "arm_l": Vector3(48, -20, 0)}],
	],
	# Ergue a cruz diante do corpo; o clarão sai com o braço esticado.
	"cross": [
		[0.2, "out", {"torso": Vector3(-8, -12, 0), "head": Vector3(-8, 0, 0), "arm_l": Vector3(52, -30, 0), "elbow_l": Vector3(104, 0, 0), "arm_r": Vector3(-10, 0, 20),
			"leg_l": Vector3(10, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-12, 0, 0)}],
		[0.42, "in", {"torso": Vector3(8, -34, 0), "head": Vector3(6, 24, 0), "arm_l": Vector3(104, 30, 0), "elbow_l": Vector3(0, 0, 0), "arm_r": Vector3(-34, 0, 40),
			"leg_l": Vector3(30, 0, 0), "knee_l": Vector3(-28, 0, 0), "leg_r": Vector3(-26, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[0.85, "lin", {"torso": Vector3(10, -34, 0), "arm_l": Vector3(106, 30, 0)}],
	],
	# Mira com a mão esquerda até o tiro sair.
	"shoot": [
		[0.1, "out", {"torso": Vector3(0, -34, 0), "arm_l": Vector3(90, 34, 0), "elbow_l": Vector3(0, 0, 0), "arm_r": Vector3(-14, 0, 26),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
	],
	# O coice ergue o braço.
	"recoil": [
		[0.07, "out", {"torso": Vector3(8, -28, 0), "arm_l": Vector3(112, 30, 0), "elbow_l": Vector3(16, 0, 0), "arm_r": Vector3(-14, 0, 26),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-20, 0, 0), "leg_r": Vector3(-18, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[0.34, "io", {"torso": Vector3(0, -30, 0), "arm_l": Vector3(84, 30, 0), "elbow_l": Vector3(6, 0, 0)}],
	],
	# Arma longa: a esquerda sustenta o cano, a direita segura o punho junto ao ombro.
	"shoot_long": [
		[0.16, "out", {"torso": Vector3(-4, -38, 0), "arm_l": Vector3(84, 30, 0), "elbow_l": Vector3(0, 0, 0), "arm_r": Vector3(40, 34, 0), "elbow_r": Vector3(66, 0, 0),
			"leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-12, 0, 0)}],
	],
	"recoil_long": [
		[0.07, "out", {"torso": Vector3(10, -32, 0), "arm_l": Vector3(100, 28, 0), "elbow_l": Vector3(10, 0, 0), "arm_r": Vector3(34, 34, 0), "elbow_r": Vector3(84, 0, 0),
			"leg_l": Vector3(24, 0, 0), "knee_l": Vector3(-26, 0, 0), "leg_r": Vector3(-20, 0, 0), "knee_r": Vector3(-12, 0, 0)}],
		[0.45, "io", {"torso": Vector3(-2, -36, 0), "arm_l": Vector3(80, 30, 0), "elbow_l": Vector3(4, 0, 0), "arm_r": Vector3(40, 34, 0), "elbow_r": Vector3(66, 0, 0)}],
	],
	# Recarga: a mão direita trabalha na arma, erguida diante do peito.
	# Pólvora, ou abrir o tambor.
	"reload_0": [
		[0.14, "out", {"torso": Vector3(-8, 10, 0), "arm_l": Vector3(44, -22, 0), "elbow_l": Vector3(92, 0, 0), "arm_r": Vector3(78, 34, 0), "elbow_r": Vector3(92, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.31, "io", {"arm_r": Vector3(84, 34, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.48, "io", {"arm_r": Vector3(78, 34, 0), "elbow_r": Vector3(92, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.65, "io", {"arm_r": Vector3(84, 34, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.82, "io", {"arm_r": Vector3(78, 34, 0), "elbow_r": Vector3(92, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.99, "io", {"arm_r": Vector3(84, 34, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.16, "io", {"arm_r": Vector3(78, 34, 0), "elbow_r": Vector3(92, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.33, "io", {"arm_r": Vector3(84, 34, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.5, "io", {"arm_r": Vector3(78, 34, 0), "elbow_r": Vector3(92, 0, 0), "sword": Vector3(-40, 0, 0)}],
	],
	# Bala, ou ejetar os cartuchos.
	"reload_1": [
		[0.14, "out", {"torso": Vector3(-8, 10, 0), "arm_l": Vector3(44, -22, 0), "elbow_l": Vector3(92, 0, 0), "arm_r": Vector3(30, 20, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.38, "io", {"arm_r": Vector3(80, 36, 0), "elbow_r": Vector3(86, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.62, "io", {"arm_r": Vector3(30, 20, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.86, "io", {"arm_r": Vector3(80, 36, 0), "elbow_r": Vector3(86, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.1, "io", {"arm_r": Vector3(30, 20, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.34, "io", {"arm_r": Vector3(80, 36, 0), "elbow_r": Vector3(86, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.58, "io", {"arm_r": Vector3(30, 20, 0), "elbow_r": Vector3(70, 0, 0), "sword": Vector3(-40, 0, 0)}],
	],
	# Vareta, ou carregar o tambor.
	"reload_2": [
		[0.14, "out", {"torso": Vector3(-8, 10, 0), "arm_l": Vector3(44, -22, 0), "elbow_l": Vector3(92, 0, 0), "arm_r": Vector3(104, 30, 0), "elbow_r": Vector3(66, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.34, "io", {"arm_r": Vector3(58, 34, 0), "elbow_r": Vector3(98, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.54, "io", {"arm_r": Vector3(104, 30, 0), "elbow_r": Vector3(66, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.74, "io", {"arm_r": Vector3(58, 34, 0), "elbow_r": Vector3(98, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.94, "io", {"arm_r": Vector3(104, 30, 0), "elbow_r": Vector3(66, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.14, "io", {"arm_r": Vector3(58, 34, 0), "elbow_r": Vector3(98, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.34, "io", {"arm_r": Vector3(104, 30, 0), "elbow_r": Vector3(66, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.54, "io", {"arm_r": Vector3(58, 34, 0), "elbow_r": Vector3(98, 0, 0), "sword": Vector3(-40, 0, 0)}],
	],
	# Armar o cão, ou fechar o tambor.
	"reload_3": [
		[0.14, "out", {"torso": Vector3(-8, 10, 0), "arm_l": Vector3(44, -22, 0), "elbow_l": Vector3(92, 0, 0), "arm_r": Vector3(46, 34, 0), "elbow_r": Vector3(84, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.38, "io", {"arm_r": Vector3(38, 34, 0), "elbow_r": Vector3(104, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.62, "io", {"arm_r": Vector3(46, 34, 0), "elbow_r": Vector3(84, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.86, "io", {"arm_r": Vector3(38, 34, 0), "elbow_r": Vector3(104, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.1, "io", {"arm_r": Vector3(46, 34, 0), "elbow_r": Vector3(84, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.34, "io", {"arm_r": Vector3(38, 34, 0), "elbow_r": Vector3(104, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[1.58, "io", {"arm_r": Vector3(46, 34, 0), "elbow_r": Vector3(84, 0, 0), "sword": Vector3(-40, 0, 0)}],
	],
	# Estágio travado por um erro.
	"jam": [
		[0.06, "out", {"torso": Vector3(-20, 18, 0), "arm_l": Vector3(44, -22, 0), "elbow_l": Vector3(92, 0, 0), "arm_r": Vector3(60, 38, 0), "elbow_r": Vector3(100, 0, 0), "sword": Vector3(-40, 0, 0)}],
		[0.18, "io", {"torso": Vector3(-14, 4, 0), "arm_l": Vector3(50, -30, 0), "arm_r": Vector3(52, 30, 0)}],
		[0.3, "io", {"torso": Vector3(-20, 18, 0), "arm_l": Vector3(40, -16, 0), "arm_r": Vector3(64, 40, 0)}],
		[0.42, "io", {"torso": Vector3(-14, 4, 0), "arm_l": Vector3(50, -30, 0), "arm_r": Vector3(52, 30, 0)}],
		[0.6, "io", {"torso": Vector3(-18, 12, 0), "arm_l": Vector3(44, -22, 0), "arm_r": Vector3(60, 36, 0)}],
	],
}
