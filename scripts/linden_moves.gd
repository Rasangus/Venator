class_name LindenMoves
## Golpes de Van Der Linden. Mesmo formato de GhoulMoves; os clipes ficam em LindenClips.
## Nos golpes à distância, "hits" é só o instante do gesto: o que fere sai em Linden._on_swing.

const ATTACKS := {
	# Um virote de cada besta, em sequência. Aparados, voltam.
	"twin": {
		"hits": [[0.7, 0.75], [1.05, 1.1], [1.4, 1.45]], "track": [[0.0, 1.4]], "moves": [], "total": 1.9,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	# Leque das duas: passa-se entre os virotes ou esquiva-se na hora.
	"fan": {
		"hits": [[0.95, 1.0]], "track": [[0.0, 0.8]], "moves": [], "total": 1.7,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "ghoul_grito",
	},
	# As duas juntas numa linha marcada no chão.
	"pierce": {
		"hits": [[1.3, 1.35]], "track": [[0.0, 1.0]], "moves": [[1.32, 1.42, -7.0]], "total": 2.0,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "ghoul_rosnado",
	},
	"slash": {
		"hits": [[0.46, 0.56], [0.86, 0.97]], "track": [[0.0, 0.38], [0.56, 0.76]], "moves": [[0.36, 0.52, 7.0], [0.76, 0.92, 8.0]], "total": 1.45,
		"damage": 17.0, "reach": 2.2, "arc": 130.0, "push": 4.0, "parryable": true, "sound": "ghoul_rosnado",
	},
	"kick": {
		"hits": [[0.52, 0.64]], "track": [[0.0, 0.42]], "moves": [[0.42, 0.58, 6.0]], "total": 0.9,
		"damage": 15.0, "reach": 2.1, "arc": 90.0, "push": 13.0, "parryable": false, "sound": "ghoul_grito",
	},
	"traps": {
		"hits": [[0.6, 0.65]], "track": [[0.0, 0.5]], "moves": [], "total": 1.2,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": true, "sound": "aparar_gesto",
	},
	# Segunda fase: cada tiro para o alto vira dois círculos no chão.
	"rain": {
		"hits": [[0.8, 0.85], [1.05, 1.1], [1.3, 1.35], [1.55, 1.6]], "track": [], "moves": [], "total": 2.3,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "ghoul_grito",
	},
}

static var CLIPS := GhoulMoves.CLIPS.merged(LindenClips.CLIPS, true)
