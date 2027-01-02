class_name MaidGhoul
extends GhoulVariation
## Criada: duas facas e pés leves. Salta para o lado quando Matteo arma um golpe, mas precisa de fôlego
## para saltar de novo; balas ela não evita. De longe, atravessa a sala num corte.

## Pausa entre dois saltos de esquiva.
@export var dodge_rest := 2.6

var _dodge_wait := 0.0
var _hop_side := Vector3.ZERO
var _seen := false


func _attacks() -> Dictionary:
	return CriadaMoves.ATTACKS


func _clips() -> Dictionary:
	return CriadaMoves.CLIPS


func _process_chase(delta: float) -> void:
	super(delta)
	_dodge_wait -= delta
	var swinging := is_instance_valid(target) and target.state == Player.State.ATTACK
	# Decide uma vez por golpe de Matteo.
	if swinging and not _seen and state == State.CHASE and ai_enabled and _dodge_wait <= 0.0:
		var toward := flat_to(target.global_position)
		if toward.length() < 3.4 and rad_to_deg(target.facing().angle_to(-toward)) < 60.0:
			_dodge_wait = dodge_rest
			_hop_side = (toward.normalized().cross(Vector3.UP) * _circle_side - toward.normalized() * 0.7).normalized()
			_enter(State.HOP, "hop")
			Sfx.play(self, "esquiva")
	_seen = swinging


func _process_hop(delta: float) -> void:
	if _hop_side == Vector3.ZERO:
		super(delta)
		return
	_move_body(_hop_side * (9.5 if state_time < 0.3 else 0.0), 110.0, delta)
	turn_to(flat_to(target.global_position), 14.0, delta)
	if state_time >= HOP_TIME:
		_hop_side = Vector3.ZERO
		_wait = 0.0
		_enter(State.CHASE)


## No começo do salto a lâmina passa no vazio; a bala, não.
func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if _hop_side != Vector3.ZERO and state_time < 0.3 and not attack.get("shot", false):
		return HitResult.EVADED
	return super(attacker, attack)


func _enter(next: State, clip := "") -> void:
	if next != State.HOP:
		_hop_side = Vector3.ZERO
	super(next, clip)


func _choose(distance: float, delta: float) -> String:
	if distance < 2.0:
		return "flurry"
	if distance > 3.4 and distance < 7.0 and randf() < 2.0 * delta:
		return "dash"
	return ""
