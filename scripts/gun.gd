class_name Gun
extends RefCounted
## Uma arma à distância de Matteo, de fogo ou a besta: munição e recarga em estágios. Cada estágio concluído fica salvo,
## mesmo que Matteo interrompa a recarga ou troque de arma.

enum Result { NONE, HIT, MISS, DONE }

## Tempos em segundos. sweep = quanto o estágio leva sem apertar nada; zone = largura da faixa de
## acerto, em fração do estágio; jam = quanto um erro trava; fire = quando o tiro sai;
## falloff = [alcance com dano cheio, fração do dano no alcance máximo].
## Opcionais: long = usa as duas mãos; bolt = dispara virote, sem pólvora;
## kills = mata na hora quem Ghoul.dies_to_bolt() deixar; os outros levam o dano.
const TABLE := {
	"flintlock": {
		"name": "Flintlock", "capacity": 1, "stages": ["Pólvora", "Bala", "Vareta", "Cão"],
		"sweep": 1.5, "zone": 0.17, "jam": 0.7, "scene": preload("res://scenes/weapons/flintlock.tscn"),
		"fire": 0.16, "chain": 0.42, "total": 0.6, "range": 14.0, "spread": 0.0, "falloff": [14.0, 1.0],
		"damage": 45.0, "posture": 30.0, "stop": 0.08, "shake": 0.45, "push": 6.0, "recoil": 3.0,
		"sound": "tiro_flintlock", "heavy": true,
	},
	"bacamarte": {
		"name": "Bacamarte", "capacity": 1, "stages": ["Pólvora", "Chumbo", "Vareta", "Cão"],
		"sweep": 1.7, "zone": 0.15, "jam": 0.8, "scene": preload("res://scenes/weapons/bacamarte.tscn"),
		"fire": 0.24, "chain": 0.6, "total": 0.85, "range": 6.0, "spread": 22.0, "falloff": [2.2, 0.15],
		"damage": 95.0, "posture": 60.0, "stop": 0.14, "shake": 0.9, "push": 11.0, "recoil": 7.0,
		"sound": "tiro_bacamarte", "heavy": true,
	},
	"revolver": {
		"name": "Revólver", "capacity": 6, "stages": ["Abrir", "Ejetar", "Carregar", "Fechar"],
		"sweep": 1.8, "zone": 0.13, "jam": 0.8, "scene": preload("res://scenes/weapons/revolver.tscn"),
		"fire": 0.12, "chain": 0.34, "total": 0.5, "range": 14.0, "spread": 0.0, "falloff": [14.0, 1.0],
		"damage": 32.0, "posture": 15.0, "stop": 0.05, "shake": 0.3, "push": 3.0, "recoil": 1.5,
		"sound": "tiro_revolver", "heavy": false,
	},
	# O tiro mais forte das armas de fogo, lento para mirar e para recarregar.
	"mosquete": {
		"name": "Mosquete", "capacity": 1, "stages": ["Pólvora", "Bala", "Vareta", "Cão"],
		"sweep": 2.3, "zone": 0.12, "jam": 1.0, "scene": preload("res://scenes/weapons/mosquete.tscn"), "long": true,
		"fire": 0.36, "chain": 0.75, "total": 1.0, "range": 20.0, "spread": 0.0, "falloff": [20.0, 1.0],
		"damage": 150.0, "posture": 70.0, "stop": 0.15, "shake": 0.8, "push": 10.0, "recoil": 6.0,
		"sound": "tiro_mosquete", "heavy": true,
	},
	# Um virote mata qualquer ghoul; o preço são dois estágios muito longos. O dano é o que os chefes levam.
	"besta": {
		"name": "Besta", "capacity": 1, "stages": ["Corda", "Virote"],
		"sweep": 9.0, "zone": 0.05, "jam": 1.5, "scene": preload("res://scenes/weapons/besta.tscn"), "long": true,
		"bolt": true, "kills": true,
		"fire": 0.3, "chain": 0.6, "total": 0.8, "range": 18.0, "spread": 0.0, "falloff": [18.0, 1.0],
		"damage": 240.0, "posture": 60.0, "stop": 0.16, "shake": 0.35, "push": 7.0, "recoil": 1.0,
		"sound": "tiro_besta", "heavy": true,
	},
}
## Onde a faixa de acerto pode começar, em fração do estágio.
const ZONE_START := Vector2(0.35, 0.6)

var id := ""
var data := {}
var ammo := 0
## Estágios já concluídos. Com a recarga pela metade, a arma está aberta e não atira.
var stage := 0
var running := false
## Posição do marcador, de 0 a 1.
var progress := 0.0
var zone_start := 0.0
var missed := false
var jam_time := 0.0


func _init(gun_id: String) -> void:
	id = gun_id
	data = TABLE[gun_id]
	refill()


func refill() -> void:
	ammo = data.capacity
	stage = 0
	running = false


func can_fire() -> bool:
	return ammo > 0 and stage == 0


func can_reload() -> bool:
	return ammo < data.capacity


func stage_name() -> String:
	return data.stages[stage]


func begin_stage() -> void:
	running = true
	progress = 0.0
	missed = false
	jam_time = 0.0
	zone_start = randf_range(ZONE_START.x, ZONE_START.y)


## Interrompe o estágio em andamento; os anteriores continuam valendo.
func abort() -> void:
	running = false


## O jogador tenta acertar a faixa. Só há uma tentativa por estágio.
func press() -> Result:
	if not running or missed:
		return Result.NONE
	if progress >= zone_start and progress <= zone_start + data.zone:
		_finish_stage()
		return Result.HIT
	missed = true
	jam_time = data.jam
	return Result.MISS


func advance(delta: float) -> Result:
	if not running:
		return Result.NONE
	if jam_time > 0.0:
		jam_time -= delta
		return Result.NONE
	progress += delta / data.sweep
	if progress < 1.0:
		return Result.NONE
	_finish_stage()
	return Result.DONE


func _finish_stage() -> void:
	running = false
	stage += 1
	if stage == data.stages.size():
		stage = 0
		ammo = data.capacity


## O golpe que um alvo a esta distância recebe.
func hit_at(distance: float) -> Dictionary:
	var near: float = data.falloff[0]
	var fade := clampf((distance - near) / maxf(data.range - near, 0.01), 0.0, 1.0)
	var scale := lerpf(1.0, data.falloff[1], fade)
	var hit := data.duplicate()
	for key: String in ["damage", "posture", "push"]:
		hit[key] = data[key] * scale
	hit.shot = true
	hit.heavy = data.heavy and scale > 0.5
	return hit
