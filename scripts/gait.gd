class_name Gait
extends RefCounted
## Andar e correr a partir dos movimentos prontos, no ritmo da velocidade real.
## Mistura andar e correr pela velocidade e vira as pernas para onde o corpo vai.
## Distâncias em comprimentos de perna; x+ direita, z- frente.

const WALK: MotionClip = preload("res://art/animations/andar.tres")
const RUN: MotionClip = preload("res://art/animations/correr.tres")
const RUN_BACK: MotionClip = preload("res://art/animations/correr_atras.tres")
## Velocidades, em pernas por segundo, entre as quais o andar vira corrida.
const RUN_FROM := 2.9
const RUN_TO := 3.5
const LONGEST_STRIDE := 1.4

## 0 a 1; o pé esquerdo pisa no 0 e o direito no 0,5.
var phase := 0.0
## 0 parado, 1 andando.
var weight := 0.0
## Para onde as pernas apontam em relação ao corpo, em radianos.
var yaw := 0.0
var duty := 0.5

var _run := 0.0
var _back := 0.0
var _backward := false
var _stride := 1.0


## `motion` em metros por segundo no referencial do corpo.
func advance(delta: float, motion: Vector3, leg: float) -> void:
	var speed := Vector2(motion.x, motion.z).length() / leg
	var moving := speed > 0.35
	if moving:
		var heading := atan2(-motion.x, -motion.z)
		if weight == 0.0:
			# Parte com o pé que está atrás: um sai do chão e o outro já vai pisar.
			phase = duty if motion.x >= 0.0 else duty + 0.5
			_backward = absf(heading) > 1.8
			yaw = wrapf(heading + PI, -PI, PI) if _backward else heading
		_backward = absf(heading) > (1.45 if _backward else 1.9)
		if _backward:
			heading = wrapf(heading + PI, -PI, PI)
		yaw = lerpf(yaw, heading, 1.0 - exp(-12.0 * delta))
		var hurry := smoothstep(RUN_FROM, RUN_TO, speed)
		_run = hurry if weight == 0.0 else move_toward(_run, hurry, delta * 5.0)
	weight = move_toward(weight, 1.0 if moving else 0.0, delta * (9.0 if moving else 6.0))
	_back = move_toward(_back, 1.0 if _backward else 0.0, delta * 7.0)

	var natural := lerpf(WALK.speed, RUN.speed, _run)
	var length := lerpf(WALK.length, RUN.length, _run)
	duty = lerpf(WALK.duty, RUN.duty, _run)
	# Mais depressa, passos mais longos e também mais frequentes.
	_stride = clampf(sqrt(maxf(speed, 0.2) / natural), 0.45, LONGEST_STRIDE)
	# Andar para trás é o andar ao contrário; correr para trás tem movimento próprio.
	phase = fposmod(phase + delta * speed / (natural * _stride * length), 1.0)
	RUN.seek(phase)
	RUN_BACK.seek(phase)
	WALK.seek(phase if not _backward else 1.0 + duty - phase)


func is_backward() -> bool:
	return _backward


func in_contact(side: int) -> bool:
	return fposmod(phase + side * 0.5, 1.0) < duty


func turn(bone: int) -> Quaternion:
	return WALK.turn(bone).slerp(RUN.turn(bone).slerp(RUN_BACK.turn(bone), _back), _run)


## Quanto o osso se afasta da própria média no ciclo: serve para somar o balanço a outra postura.
func swing(bone: int) -> Quaternion:
	var walk := WALK.turn(bone) * WALK.mean(bone).inverse()
	var run := RUN.turn(bone) * RUN.mean(bone).inverse()
	return walk.slerp(run.slerp(RUN_BACK.turn(bone) * RUN_BACK.mean(bone).inverse(), _back), _run)


func hip() -> Vector3:
	var at := WALK.hip().lerp(RUN.hip().lerp(RUN_BACK.hip(), _back), _run)
	return Vector3(at.x, at.y, 0.0)


## Tornozelo em relação ao lugar dele na pose em pé.
func foot(side: int) -> Vector3:
	var at := WALK.foot(side).lerp(RUN.foot(side).lerp(RUN_BACK.foot(side), _back), _run)
	return Vector3(at.x, at.y, 0.0) + Basis(Vector3.UP, yaw) * Vector3(0, 0, at.z * _stride)


func foot_turn(side: int) -> Quaternion:
	return Quaternion(Vector3.UP, yaw * 0.7) * WALK.foot_turn(side).slerp(
		RUN.foot_turn(side).slerp(RUN_BACK.foot_turn(side), _back), _run)


func pole(side: int) -> Vector3:
	return Quaternion(Vector3.UP, yaw * 0.8) * WALK.pole(side).lerp(RUN.pole(side).lerp(RUN_BACK.pole(side), _back), _run)
