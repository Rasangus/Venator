class_name ButlerGhoul
extends GhoulVariation
## Mordomo: anda atrás da bandeja de prata. De frente, ela para golpes leves e tiros e ele revida logo.
## Golpe pesado derruba a guarda; aparar, dar a volta e atirar enquanto ele está vermelho também passam.

## Meia abertura da guarda, em graus.
@export var guard_arc := 75.0
## Parte do stun de um golpe bloqueado que ainda vai para a postura.
@export var guard_posture := 0.6
## Tempo sem guarda depois de ela ser derrubada.
@export var open_time := 1.8

const GUARD := {
	"arm_l": Vector3(44, 0, -14), "elbow_l": Vector3(84, -78, 0), "arm_r": Vector3(-14, 0, 14), "elbow_r": Vector3(44, 0, 0),
	"torso": Vector3(-10, -14, 0), "head": Vector3(8, 12, 0),
}

var _open := 0.0


func _attacks() -> Dictionary:
	return MordomoMoves.ATTACKS


func _clips() -> Dictionary:
	return MordomoMoves.CLIPS


func _physics_process(delta: float) -> void:
	_open -= delta
	model.carry = GUARD if ai_enabled and _open <= 0.0 else {}
	super(delta)


func is_guarding() -> bool:
	return ai_enabled and state == State.CHASE and _open <= 0.0


func _choose(distance: float, delta: float) -> String:
	if distance < 2.1:
		return "stab" if randf() < 0.6 else "backhand"
	if distance > 2.6 and distance < 5.0 and randf() < 1.6 * delta:
		return "charge"
	return ""


func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	var toward := flat_to(attacker.global_position)
	var faced := rad_to_deg(facing().angle_to(toward)) < guard_arc
	# O virote da besta de Matteo atravessa a bandeja; fogo grego e água benta se espalham em volta dela.
	if not is_guarding() or not faced or attack.get("bolt", false) or attack.get("splash", false):
		return super(attacker, attack)
	if attack.heavy and not attack.get("shot", false):
		# A bandeja voa para o lado e o golpe entra inteiro, com stun certo.
		_open = open_time
		_stun = stun_limit
		Sfx.play(self, "aparar")
		return super(attacker, attack)
	posture += attack.posture * guard_posture
	_posture_wait = 2.5
	freeze(attack.stop)
	push(-toward.normalized() * attack.push * 0.4)
	Sfx.play(self, "aparar", -3.0)
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.2 + facing() * 0.5, Fx.SPARK, 14, 5.0, facing() + Vector3.UP)
	if posture >= max_posture:
		_break()
	else:
		_wait = minf(_wait, 0.12)
	return HitResult.HIT
