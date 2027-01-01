class_name Relics
## Fogo grego e cruz: números e efeitos. Tempos em segundos, distâncias em metros.

## Explode onde cai: fere, atordoa e incendeia todos na área. Gasta uma unidade; descansar repõe.
## moment = quando sai da mão; stun = atordoamento (chefes têm limite próprio, ver Boss);
## burn = [dano por segundo, duração].
const FIRE := {
	"moment": 0.32, "chain": 0.46, "total": 0.66, "range": 10.0, "radius": 3.4,
	"damage": 40.0, "posture": 30.0, "push": 4.0, "stop": 0.1, "heavy": true,
	"stun": 2.5, "burn": [8.0, 5.0], "shake": 0.9,
}
## Clarão em cone à frente. Não se gasta: recarrega sozinha em `recharge`.
const CROSS := {
	"moment": 0.42, "chain": 0.7, "total": 0.95, "reach": 6.0, "arc": 70.0,
	"damage": 120.0, "posture": 60.0, "push": 8.0, "stop": 0.14, "heavy": true,
	"shake": 0.8, "recharge": 30.0,
}
## Quantos fogos gregos o primeiro achado dá. Cada outro achado aumenta um.
const FIRST_FIRES := 2
