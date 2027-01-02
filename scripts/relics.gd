class_name Relics
## Fogo grego, água benta e cruz: números e efeitos. Tempos em segundos, distâncias em metros.

## Explode onde cai: fere e incendeia todos na área. Gasta uma unidade;
## descansar repõe. moment = quando sai da mão; fills e boss_fills = parte da barra de stun que enche
## nos comuns, que se ajoelham para a estaca, e nos chefes; stun = atordoamento dos chefes (ver Boss);
## own_damage = dano em Matteo, se ele estiver na área (a armadura reduz, a esquiva evita);
## burn = [dano por segundo, duração].
const FIRE := {
	"moment": 0.32, "chain": 0.46, "total": 0.66, "range": 10.0, "radius": 3.4,
	"damage": 40.0, "posture": 30.0, "push": 4.0, "stop": 0.1, "heavy": true,
	"fills": 1.0, "boss_fills": 0.4, "stun": 1.2, "burn": [8.0, 5.0], "shake": 0.9, "splash": true, "own_damage": 40.0,
}
## O dano inteiro do fogo grego de uma vez, em área. Não queima, não atordoa e não fere Matteo.
const WATER := {
	"moment": 0.32, "chain": 0.46, "total": 0.66, "range": 10.0, "radius": 3.4,
	"damage": 80.0, "posture": 0.0, "push": 2.0, "stop": 0.08, "heavy": false,
	"shake": 0.35, "splash": true,
}
## Luz contínua em cone à frente, por `time`. Quem fica nela por `ash` vira cinzas, sem precisar da estaca;
## quem sai antes, e os chefes, só levam `damage` por segundo. Não se gasta: recarrega sozinha em
## `recharge`, ou em parte disso se for interrompida antes. ash é um pouco menor que time, para perdoar
## quem escapa da luz por um instante.
const CROSS := {
	"moment": 0.42, "time": 3.0, "rest": 0.25, "ash": 2.85, "reach": 6.0, "arc": 60.0, "turn": 5.0,
	"damage": 40.0, "recharge": 30.0,
}
## Quantos fogos gregos o primeiro achado dá. Cada outro achado aumenta um.
const FIRST_FIRES := 2
## O mesmo, para a água benta.
const FIRST_WATERS := 3
