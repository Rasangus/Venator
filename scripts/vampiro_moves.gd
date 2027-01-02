class_name VampiroMoves
## Golpes do vampiro, chefe final. Mesmo formato de GhoulMoves.
## Na primeira fase luta de sabre; depois de "transform", usa as garras.
## A junta "cape" ergue a capa: x = para trás, z = para os lados, em graus.

const ATTACKS := {
	# Fase 1: sabre.
	"combo": {
		"hits": [[0.42, 0.52], [0.8, 0.9], [1.36, 1.46]], "track": [[0.0, 0.34], [0.52, 0.7], [0.92, 1.22]],
		"moves": [[0.34, 0.48, 6.5], [0.7, 0.86, 6.5], [1.24, 1.42, 9.0]], "total": 2.0,
		"damage": 17.0, "reach": 2.7, "arc": 130.0, "push": 4.0, "parryable": true, "sound": "corte_leve",
	},
	"thrust": {
		"hits": [[0.62, 0.74]], "track": [[0.0, 0.52]], "moves": [[0.54, 0.7, 15.0]], "total": 1.3,
		"damage": 28.0, "reach": 2.9, "arc": 40.0, "push": 7.0, "parryable": true, "sound": "corte_pesado",
	},
	# Gira com a capa aberta, acertando em volta.
	"cape_spin": {
		"hits": [[0.66, 0.92]], "track": [[0.0, 0.5]], "moves": [[0.56, 0.86, 5.0]], "total": 1.6,
		"damage": 24.0, "reach": 2.9, "arc": 360.0, "push": 9.0, "parryable": false, "sound": "corte_pesado",
	},
	# Fase 2: garras.
	"claw_dash": {
		"hits": [[0.5, 0.72]], "track": [[0.0, 0.42]], "moves": [[0.44, 0.7, 19.0]], "total": 1.2,
		"damage": 30.0, "reach": 2.0, "arc": 160.0, "push": 8.0, "parryable": true, "sound": "vampiro_grito",
	},
	"dive": {
		"hits": [[1.12, 1.32]], "track": [[0.0, 1.0]], "moves": [[0.95, 1.2, 14.0]], "total": 2.1,
		"damage": 36.0, "reach": 2.4, "arc": 360.0, "push": 12.0, "parryable": false, "sound": "vampiro_grito",
	},
	# Só o gesto: os projéteis ou a névoa saem no instante de hits[0][0].
	"cast": {
		"hits": [[0.8, 0.8]], "track": [[0.0, 0.8]], "moves": [], "total": 1.5,
		"damage": 0.0, "reach": 0.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "vampiro_sopro",
	},
}

const OWN_CLIPS := {
	"combo": [
		[0.28, "out", {"torso": Vector3(-2, -44, 0), "arm_r": Vector3(96, -68, 0), "elbow_r": Vector3(44, 0, 0), "sword": Vector3(-125, 80, 0),
			"arm_l": Vector3(-30, 0, -14), "elbow_l": Vector3(70, 0, 0), "cape": Vector3(6, 0, 0),
			"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-22, 0, 0), "leg_r": Vector3(-16, 0, 0), "knee_r": Vector3(-14, 0, 0)}],
		[0.5, "io", {"torso": Vector3(-12, 44, 0), "arm_r": Vector3(70, 48, 0), "elbow_r": Vector3(8, 0, 0), "sword": Vector3(-172, 80, 0), "cape": Vector3(30, 0, 10),
			"leg_l": Vector3(-22, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(36, 0, 0), "knee_r": Vector3(-36, 0, 0)}],
		[0.7, "out", {"torso": Vector3(-8, 54, 0), "arm_r": Vector3(92, 62, 0), "elbow_r": Vector3(50, 0, 0), "sword": Vector3(-125, -80, 0), "cape": Vector3(10, 0, 0)}],
		[0.88, "io", {"torso": Vector3(-12, -42, 0), "arm_r": Vector3(84, -64, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-172, -80, 0), "cape": Vector3(30, 0, 10),
			"leg_r": Vector3(-22, 0, 0), "knee_r": Vector3(-16, 0, 0), "leg_l": Vector3(36, 0, 0), "knee_l": Vector3(-36, 0, 0)}],
		[1.2, "out", {"torso": Vector3(10, -16, 0), "arm_r": Vector3(174, -8, 0), "elbow_r": Vector3(40, 0, 0), "sword": Vector3(-118, 0, 0), "cape": Vector3(8, 0, 0),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-36, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[1.44, "in", {"torso": Vector3(-30, 12, 0), "arm_r": Vector3(54, 12, 0), "elbow_r": Vector3(4, 0, 0), "sword": Vector3(-165, 0, 0), "cape": Vector3(44, 0, 14),
			"leg_l": Vector3(50, 0, 0), "knee_l": Vector3(-54, 0, 0), "leg_r": Vector3(-32, 0, 0), "knee_r": Vector3(-20, 0, 0)}],
		[1.8, "out", {"torso": Vector3(-30, 14, 0), "cape": Vector3(4, 0, 0)}],
	],
	"thrust": [
		[0.4, "out", {"torso": Vector3(2, -64, 0), "arm_r": Vector3(64, -50, 0), "elbow_r": Vector3(100, 0, 0), "sword": Vector3(-176, 0, 0),
			"arm_l": Vector3(84, 40, 0), "elbow_l": Vector3(10, 0, 0), "cape": Vector3(4, 0, 0),
			"leg_l": Vector3(34, 0, 0), "knee_l": Vector3(-38, 0, 0), "leg_r": Vector3(-22, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.54, "lin", {"torso": Vector3(4, -68, 0)}],
		[0.64, "out", {"torso": Vector3(-18, 36, 0), "arm_r": Vector3(86, 30, 0), "elbow_r": Vector3(2, 0, 0), "sword": Vector3(-180, 0, 0), "arm_l": Vector3(-50, 0, -30), "cape": Vector3(64, 0, 0),
			"leg_l": Vector3(-38, 0, 0), "knee_l": Vector3(-12, 0, 0), "leg_r": Vector3(64, 0, 0), "knee_r": Vector3(-64, 0, 0)}],
		[1.0, "lin", {"torso": Vector3(-20, 34, 0), "cape": Vector3(10, 0, 0)}],
	],
	"cape_spin": [
		[0.44, "out", {"torso": Vector3(-20, -70, 0), "arm_l": Vector3(70, -40, 0), "elbow_l": Vector3(90, 0, 0), "arm_r": Vector3(40, -30, 0), "elbow_r": Vector3(80, 0, 0), "sword": Vector3(-60, 0, 0),
			"cape": Vector3(0, 0, 0), "leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-60, 0, 0), "leg_r": Vector3(10, 0, 0), "knee_r": Vector3(-56, 0, 0), "spin": Vector3.ZERO}],
		[0.58, "lin", {"torso": Vector3(-22, -76, 0)}],
		[0.92, "io", {"torso": Vector3(-6, 30, 0), "arm_l": Vector3(20, 0, -84), "elbow_l": Vector3(6, 0, 0), "arm_r": Vector3(20, 0, 84), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-170, 0, 0),
			"cape": Vector3(40, 0, 60), "leg_l": Vector3(14, 0, 0), "knee_l": Vector3(-16, 0, 0), "leg_r": Vector3(-14, 0, 0), "knee_r": Vector3(-16, 0, 0), "spin": Vector3(0, 360, 0)}],
		[1.3, "out", {"torso": Vector3(-4, 10, 0), "cape": Vector3(4, 0, 0), "arm_l": Vector3(4, 0, -28), "arm_r": Vector3(10, 0, 28)}],
	],
	"claw_dash": [
		[0.34, "out", {"torso": Vector3(-30, -54, 0), "head": Vector3(20, 40, 0), "arm_r": Vector3(60, -70, 0), "elbow_r": Vector3(70, 0, 0), "arm_l": Vector3(60, 0, -16), "elbow_l": Vector3(50, 0, 0), "cape": Vector3(10, 0, 0),
			"leg_l": Vector3(56, 0, 0), "knee_l": Vector3(-76, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-60, 0, 0)}],
		[0.46, "lin", {"torso": Vector3(-32, -60, 0)}],
		[0.68, "io", {"torso": Vector3(-44, 56, 0), "head": Vector3(34, -36, 0), "arm_r": Vector3(70, 54, 0), "elbow_r": Vector3(4, 0, 0), "arm_l": Vector3(-50, 0, -30), "cape": Vector3(78, 0, 10),
			"leg_l": Vector3(-34, 0, 0), "knee_l": Vector3(-18, 0, 0), "leg_r": Vector3(64, 0, 0), "knee_r": Vector3(-66, 0, 0)}],
		[1.0, "out", {"torso": Vector3(-40, 50, 0), "cape": Vector3(8, 0, 0)}],
	],
	# Sobe com a capa aberta como asas e cai sobre o alvo.
	"dive": [
		[0.24, "out", {"torso": Vector3(-34, 0, 0), "leg_l": Vector3(60, 0, 0), "knee_l": Vector3(-84, 0, 0), "leg_r": Vector3(30, 0, 0), "knee_r": Vector3(-84, 0, 0), "cape": Vector3(0, 0, 0), "pos": Vector3.ZERO, "root": Vector3.ZERO}],
		[0.6, "out", {"pos": Vector3(0, 2.1, 0), "torso": Vector3(10, 0, 0), "head": Vector3(-16, 0, 0), "arm_l": Vector3(30, 0, -100), "arm_r": Vector3(30, 0, 100), "elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(20, 0, 0),
			"cape": Vector3(34, 0, 70), "leg_l": Vector3(16, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(-10, 0, 0), "knee_r": Vector3(-30, 0, 0)}],
		[0.95, "lin", {"pos": Vector3(0, 2.25, 0)}],
		[1.14, "in", {"pos": Vector3.ZERO, "torso": Vector3(-64, 0, 0), "head": Vector3(44, 0, 0), "arm_l": Vector3(66, 0, -8), "arm_r": Vector3(66, 0, 8), "elbow_l": Vector3(4, 0, 0), "elbow_r": Vector3(4, 0, 0),
			"cape": Vector3(96, 0, 20), "leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-98, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-92, 0, 0)}],
		[1.7, "io", {"torso": Vector3(-56, 0, 0), "cape": Vector3(6, 0, 0)}],
	],
	"cast": [
		[0.5, "out", {"torso": Vector3(8, -20, 0), "head": Vector3(4, 10, 0), "arm_l": Vector3(150, -10, -20), "elbow_l": Vector3(30, 0, 0), "arm_r": Vector3(-10, 0, 30), "elbow_r": Vector3(40, 0, 0), "cape": Vector3(16, 0, 24),
			"leg_l": Vector3(14, 0, 0), "knee_l": Vector3(-14, 0, 0), "leg_r": Vector3(-12, 0, 0), "knee_r": Vector3(-10, 0, 0)}],
		[0.7, "lin", {"arm_l": Vector3(156, -10, -20)}],
		[0.82, "in", {"torso": Vector3(-18, 26, 0), "arm_l": Vector3(84, -6, 0), "elbow_l": Vector3(2, 0, 0), "cape": Vector3(36, 0, 30)}],
		[1.25, "lin", {"torso": Vector3(-16, 24, 0), "cape": Vector3(4, 0, 0)}],
	],
	# Recua em névoa: o deslocamento é do código, o corpo só se recolhe.
	"step": [
		[0.1, "out", {"torso": Vector3(-20, 30, 0), "arm_l": Vector3(70, -50, 0), "elbow_l": Vector3(90, 0, 0), "cape": Vector3(-10, 0, 0),
			"leg_l": Vector3(40, 0, 0), "knee_l": Vector3(-50, 0, 0), "leg_r": Vector3(10, 0, 0), "knee_r": Vector3(-50, 0, 0)}],
		[0.4, "io", {"torso": Vector3(0, 0, 0), "arm_l": Vector3(6, 0, -14), "elbow_l": Vector3(24, 0, 0), "cape": Vector3(20, 0, 0)}],
	],
	# Mudança de fase: encolhe, ergue-se no ar e abre a capa.
	"transform": [
		[0.6, "io", {"torso": Vector3(-50, 0, 0), "head": Vector3(-10, 0, 0), "arm_l": Vector3(60, 30, 0), "arm_r": Vector3(60, -30, 0), "elbow_l": Vector3(110, 0, 0), "elbow_r": Vector3(110, 0, 0), "sword": Vector3(-30, 0, 0), "cape": Vector3(-6, 0, 0),
			"leg_l": Vector3(54, 0, 0), "knee_l": Vector3(-84, 0, 0), "leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-84, 0, 0), "pos": Vector3.ZERO}],
		[1.1, "lin", {"torso": Vector3(-54, 0, 0)}],
		[1.5, "out", {"torso": Vector3(22, 0, 0), "head": Vector3(26, 0, 0), "arm_l": Vector3(10, 0, -112), "arm_r": Vector3(10, 0, 112), "elbow_l": Vector3(24, 0, 0), "elbow_r": Vector3(24, 0, 0), "cape": Vector3(30, 0, 72),
			"leg_l": Vector3(6, 0, -4), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(-8, 0, 4), "knee_r": Vector3(-30, 0, 0), "pos": Vector3(0, 0.9, 0)}],
		[2.4, "lin", {"pos": Vector3(0, 1.1, 0), "cape": Vector3(40, 0, 78)}],
		[2.9, "io", {"pos": Vector3.ZERO, "torso": Vector3(-14, 0, 0), "head": Vector3(8, 0, 0), "arm_l": Vector3(20, 0, -30), "arm_r": Vector3(20, 0, 30), "cape": Vector3(6, 0, 0)}],
	],
	# Recolhe os braços e ergue as mãos abertas: os mortos obedecem.
	"summon": [
		[0.45, "io", {"torso": Vector3(-34, 0, 0), "head": Vector3(-6, 0, 0), "arm_l": Vector3(50, 10, -16), "arm_r": Vector3(50, -10, 16), "elbow_l": Vector3(60, 0, 0), "elbow_r": Vector3(60, 0, 0), "cape": Vector3(0, 0, 10),
			"leg_l": Vector3(26, 0, 0), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(-6, 0, 0), "knee_r": Vector3(-34, 0, 0)}],
		[0.7, "lin", {"torso": Vector3(-38, 0, 0)}],
		[0.88, "out", {"torso": Vector3(16, 0, 0), "head": Vector3(18, 0, 0), "arm_l": Vector3(140, 0, -42), "arm_r": Vector3(140, 0, 42), "elbow_l": Vector3(26, 0, 0), "elbow_r": Vector3(26, 0, 0), "cape": Vector3(20, 0, 46),
			"leg_l": Vector3(8, 0, -6), "knee_l": Vector3(-8, 0, 0), "leg_r": Vector3(-8, 0, 6), "knee_r": Vector3(-8, 0, 0)}],
		[1.45, "lin", {"torso": Vector3(18, 0, 0), "arm_l": Vector3(146, 0, -46), "arm_r": Vector3(146, 0, 46)}],
	],
	"flinch": [
		[0.07, "out", {"torso": Vector3(18, 24, 0), "arm_l": Vector3(10, 0, -40), "arm_r": Vector3(-6, 0, 36), "cape": Vector3(-8, 0, 0)}],
		[0.38, "io", {"torso": Vector3(-2, 0, 0), "cape": Vector3(4, 0, 0)}],
	],
	"parried": [
		[0.1, "out", {"torso": Vector3(20, -34, 0), "arm_r": Vector3(130, -50, 40), "elbow_r": Vector3(20, 0, 0), "sword": Vector3(-60, 0, 0), "arm_l": Vector3(40, 0, -60), "cape": Vector3(-10, 0, 0),
			"leg_l": Vector3(-24, 0, 0), "knee_l": Vector3(-24, 0, 0), "leg_r": Vector3(24, 0, 0), "knee_r": Vector3(-36, 0, 0)}],
		[0.8, "lin", {"torso": Vector3(12, -26, 0), "arm_r": Vector3(100, -40, 36)}],
		[1.1, "io", {"torso": Vector3(-2, 0, 0), "arm_r": Vector3(14, 0, 12)}],
	],
	"broken": [
		[0.35, "in", {"torso": Vector3(-34, 0, 0), "head": Vector3(-14, 0, 0), "arm_l": Vector3(40, -20, 0), "elbow_l": Vector3(70, 0, 0), "arm_r": Vector3(34, 0, 10), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-118, 0, 0), "cape": Vector3(0, 0, 0),
			"leg_l": Vector3(78, 0, 0), "knee_l": Vector3(-84, 0, 0), "leg_r": Vector3(0, 0, 0), "knee_r": Vector3(-94, 0, 0), "root": Vector3.ZERO}],
		[3.0, "lin", {"torso": Vector3(-30, 0, 0), "head": Vector3(-8, 0, 6)}],
	],
	# De joelhos, braços abertos e cabeça para trás, antes de virar cinzas.
	"death": [
		[0.25, "out", {"torso": Vector3(20, 0, 0), "head": Vector3(30, 0, 0), "arm_l": Vector3(70, 0, -50), "arm_r": Vector3(70, 0, 50), "cape": Vector3(20, 0, 20), "root": Vector3.ZERO}],
		[0.9, "io", {"torso": Vector3(-16, 0, 0), "head": Vector3(-20, 0, 0), "arm_l": Vector3(20, 0, -14), "arm_r": Vector3(20, 0, 14), "cape": Vector3(0, 0, 0),
			"leg_l": Vector3(4, 0, 0), "knee_l": Vector3(-96, 0, 0), "leg_r": Vector3(4, 0, 0), "knee_r": Vector3(-96, 0, 0)}],
		[1.6, "io", {"torso": Vector3(28, 0, 0), "head": Vector3(44, 0, 0), "arm_l": Vector3(20, 0, -96), "arm_r": Vector3(20, 0, 96), "elbow_l": Vector3(20, 0, 0), "elbow_r": Vector3(20, 0, 0), "cape": Vector3(24, 0, 50)}],
		[2.4, "lin", {"torso": Vector3(32, 0, 0), "head": Vector3(50, 0, 0)}],
	],
}

## O salto para trás dos outros inimigos é, aqui, o passo de névoa.
static var CLIPS := OWN_CLIPS.merged({"hop": OWN_CLIPS.step})
