class_name MatriarcaMoves
## Golpes da Matriarca. Mesmo formato de GhoulMoves; `reach` conta do centro do corpo.
## Clipes provisórios até o modelo dela chegar.

const ATTACKS := {
	# Um braço de cima esmaga à frente, seguindo Matteo até quase cair.
	"slam_r": {
		"hits": [[0.95, 1.08]], "track": [[0.0, 0.72]], "moves": [], "total": 1.8,
		"damage": 24.0, "reach": 5.0, "arc": 62.0, "push": 9.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	"slam_l": {
		"hits": [[0.95, 1.08]], "track": [[0.0, 0.72]], "moves": [], "total": 1.8,
		"damage": 24.0, "reach": 5.0, "arc": 62.0, "push": 9.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	# Os braços de baixo varrem rente ao chão, também dos lados.
	"sweep": {
		"hits": [[1.0, 1.3]], "track": [[0.0, 0.6]], "moves": [], "total": 2.0,
		"damage": 20.0, "reach": 4.6, "arc": 220.0, "push": 11.0, "parryable": true, "sound": "matriarca_rosnado",
	},
	# As quatro mãos no chão: pega em volta toda e, na segunda fase, solta uma onda que corre pela ponte.
	"crush": {
		"hits": [[1.4, 1.52]], "track": [[0.0, 0.7]], "moves": [], "total": 2.6,
		"damage": 32.0, "reach": 4.8, "arc": 360.0, "push": 14.0, "parryable": false, "sound": "matriarca_grito",
	},
	# Bote: longe e estreito.
	"grab": {
		"hits": [[1.1, 1.25]], "track": [[0.0, 0.82]], "moves": [], "total": 2.2,
		"damage": 34.0, "reach": 6.4, "arc": 44.0, "push": 10.0, "parryable": false, "sound": "matriarca_grito",
	},
	# A praga sobe em arco e cai em círculos marcados (ver PlagueGlob). De perto, a boca não acerta ninguém.
	"spit": {
		"hits": [[0.95, 1.0]], "track": [[0.0, 0.8]], "moves": [], "total": 1.8,
		"damage": 0.0, "reach": 0.0, "arc": 0.0, "push": 0.0, "parryable": true, "sound": "matriarca_rosnado",
	},
}

static var CLIPS := GhoulMoves.CLIPS.merged({
	"slam_r": MegaMoves.OWN_CLIPS.swat, "slam_l": PoseAnimator.mirrored(MegaMoves.OWN_CLIPS.swat), "sweep": MegaMoves.OWN_CLIPS.swat,
	"crush": MegaMoves.OWN_CLIPS.slam, "grab": MegaMoves.OWN_CLIPS.slam, "spit": MegaMoves.OWN_CLIPS.slam,
	"scream": MegaMoves.OWN_CLIPS.slam, "rise": GhoulMoves.CLIPS.rise, "death": GhoulMoves.CLIPS.down,
}, true)
