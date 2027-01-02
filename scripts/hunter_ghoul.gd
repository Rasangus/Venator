class_name HunterGhoul
extends GhoulVariation
## Ghoul caçador: de quatro, o mais rápido de todos e com pouca vida. Ronda de longe, morde e recua,
## e se ninguém o acerta por um tempo a carne se fecha.

@export_group("Regeneração")
## Vida por segundo.
@export var regen := 7.0
## Tempo sem apanhar até começar.
@export var regen_delay := 2.5

const BACK_OFF := Vector2(0.45, 1.0)

var _regen_wait := 0.0
var _mote := 0.0


func _attacks() -> Dictionary:
	return CacadorMoves.ATTACKS


func _clips() -> Dictionary:
	return CacadorMoves.CLIPS


func _physics_process(delta: float) -> void:
	super(delta)
	_regen_wait -= delta
	if _regen_wait > 0.0 or health >= max_health or not is_active():
		return
	health = minf(max_health, health + regen * delta)
	_mote -= delta
	if _mote <= 0.0:
		_mote = 0.3
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.6, Fx.HEAL, 4, 1.4, Vector3.UP, 0.08, 0.6, 60.0)


func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	_regen_wait = regen_delay
	return super(attacker, attack)


func _choose(distance: float, delta: float) -> String:
	if distance < 2.1:
		return "bite"
	if distance > 3.6 and distance < 6.5 and randf() < 2.2 * delta:
		return "pounce"
	return ""


## Depois de morder, salta para trás em vez de ficar ao alcance.
func _rest() -> void:
	if state == State.ATTACK and attack_name == "bite":
		_enter(State.HOP, "hop")
	else:
		super()


func _process_hop(delta: float) -> void:
	super(delta)
	if state == State.CHASE:
		_wait = randf_range(BACK_OFF.x, BACK_OFF.y)
